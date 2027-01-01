import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import 'motion.dart';

/// Real Tripoli map (OpenStreetMap tiles) with store -> customer route.
/// Demo courier moves along the route; live position wiring is TODO(codex):
/// OSRM route + courier GPS only with consent + active delivery, stops
/// when courier closes app/offline (stale state, never fake movement).
class PandaMap extends StatefulWidget {
  const PandaMap(
      {super.key, this.height = 240, this.stale = false, this.moving = true});
  final double height;
  final bool stale;
  final bool moving;

  @override
  State<PandaMap> createState() => _PandaMapState();
}

class _PandaMapState extends State<PandaMap> {
  static const _store = LatLng(32.8966, 13.1810); // Tripoli centre area
  static const _customer = LatLng(32.8620, 13.1160); // Hay Al-Andalus area
  static const _route = <LatLng>[
    _store,
    LatLng(32.8930, 13.1700),
    LatLng(32.8870, 13.1550),
    LatLng(32.8800, 13.1400),
    LatLng(32.8710, 13.1280),
    _customer,
  ];
  final _controller = MapController();
  Timer? _timer;
  double _t = 0.35;
  bool _follow = true;

  LatLng get _courier {
    final scaled = _t * (_route.length - 1);
    final i = scaled.floor().clamp(0, _route.length - 2);
    final f = scaled - i;
    final a = _route[i];
    final b = _route[i + 1];
    return LatLng(a.latitude + (b.latitude - a.latitude) * f,
        a.longitude + (b.longitude - a.longitude) * f);
  }

  @override
  void initState() {
    super.initState();
    // Smooth marker travel: small steps at ~10fps instead of 2s jumps.
    // Reduced-motion is checked per tick and falls back to coarse steps.
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || widget.stale || !widget.moving) return;
      final reduced = MediaQuery.disableAnimationsOf(context);
      setState(() => _t = (_t + (reduced ? 0.03 : 0.0015)).clamp(0, 1));
      if (_follow) _controller.move(_courier, _controller.camera.zoom);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eta = ((1 - _t) * 18).ceil();
    return ClipRRect(
      borderRadius: BorderRadius.circular(PandaRadius.card),
      child: SizedBox(
        height: widget.height,
        child: Stack(children: [
          FlutterMap(
            mapController: _controller,
            options: const MapOptions(
              initialCenter: LatLng(32.88, 13.15),
              initialZoom: 12.5,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.panda.platform',
              ),
              PolylineLayer(polylines: [
                Polyline(
                    points: _route, strokeWidth: 5, color: PandaColors.deep),
              ]),
              MarkerLayer(markers: [
                _pin(_store, PhosphorIcons.storefront(PhosphorIconsStyle.fill),
                    PandaColors.ink),
                _pin(_customer, PhosphorIcons.house(PhosphorIconsStyle.fill),
                    PandaColors.deep),
                _pin(
                    _courier,
                    PhosphorIcons.motorcycle(PhosphorIconsStyle.fill),
                    widget.stale ? PandaColors.mutedText : PandaColors.badgeRed,
                    pulse: !widget.stale && widget.moving),
              ]),
              const RichAttributionWidget(attributions: [
                TextSourceAttribution('© OpenStreetMap contributors'),
              ]),
            ],
          ),
          PositionedDirectional(
            top: 10,
            start: 10,
            child: StatusPillMorph(
              statusKey: widget.stale ? 'stale' : 'live-$eta',
              child: Chip(
                label: Text(widget.stale
                    ? 'توقف تحديث موقع المندوب'
                    : 'الوصول المتوقع $eta دقيقة'),
              ),
            ),
          ),
          PositionedDirectional(
            end: 10,
            bottom: 28,
            child: Column(children: [
              IconButton.filledTonal(
                tooltip: 'متابعة المندوب',
                onPressed: () => setState(() {
                  _follow = !_follow;
                  if (_follow) _controller.move(_courier, 13.5);
                }),
                icon: Icon(PhosphorIcons.crosshair()),
              ),
              IconButton.filledTonal(
                tooltip: 'إعادة التمركز',
                onPressed: () =>
                    _controller.move(const LatLng(32.88, 13.15), 12.5),
                icon: Icon(PhosphorIcons.mapPin()),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Marker _pin(LatLng point, IconData icon, Color color, {bool pulse = false}) {
    final pin = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
        boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black26)],
      ),
      child: Icon(icon, color: color, size: 22),
    );
    return Marker(
      point: point,
      width: 42,
      height: 42,
      child: pulse ? MarkerPulse(color: color, child: pin) : pin,
    );
  }
}
