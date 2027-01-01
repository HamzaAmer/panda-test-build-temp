import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../l10n.dart';
import '../theme/panda_theme.dart';
import 'motion.dart';

/// Real Tripoli map (OpenStreetMap tiles) with store -> customer route.
/// Demo courier moves along the route; live position wiring is TODO(codex):
/// OSRM route + courier GPS only with consent + active delivery, stops
/// when courier closes app/offline (stale state, never fake movement).
class PandaMap extends StatefulWidget {
  const PandaMap(
      {super.key,
      this.height = 240,
      this.stale = false,
      this.moving = true,
      this.courierRoute = false});
  final double height;
  final bool stale;
  final bool moving;

  /// Courier مساري mode (approved preview scr-route): dark Tripoli
  /// map, sky dashed route, pickup/delivery tags, pulsing courier
  /// marker, no extra chips/buttons — attribution sits under the map.
  final bool courierRoute;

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

  // Preview route places: pickup Hay Al-Andalus -> delivery Bab Ben
  // Ghashir, the courier's current heading on مساري.
  static const _pickup = LatLng(32.87101, 13.12102);
  static const _drop = LatLng(32.86263, 13.20015);
  static const _courierRoutePts = <LatLng>[
    _pickup,
    LatLng(32.8745, 13.1420),
    LatLng(32.8720, 13.1600),
    LatLng(32.8670, 13.1800),
    _drop,
  ];
  bool _tilesFailed = false;

  List<LatLng> get _pts => widget.courierRoute ? _courierRoutePts : _route;
  final _controller = MapController();
  Timer? _timer;
  double _t = 0.35;
  bool _follow = true;

  LatLng get _courier {
    final pts = _pts;
    final scaled = _t * (pts.length - 1);
    final i = scaled.floor().clamp(0, pts.length - 2);
    final f = scaled - i;
    final a = pts[i];
    final b = pts[i + 1];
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
    if (widget.courierRoute) return _courierMap(context);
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

  /// Dark filter over OSM tiles (preview baseStyle dark): inverted
  /// luminance with a blue tint, attribution stays OpenStreetMap.
  static const _darkTiles = ColorFilter.matrix(<double>[
    -0.18, -0.61, -0.06, 0, 217, //
    -0.20, -0.68, -0.07, 0, 242, //
    -0.22, -0.75, -0.08, 0, 255, //
    0, 0, 0, 1, 0,
  ]);

  Widget _mapTag(String label, IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xC708141D),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: iconColor),
        const SizedBox(width: 5),
        Text(tr(label),
            style: const TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                height: 1.65,
                color: Colors.white)),
      ]),
    );
  }

  Widget _courierMap(BuildContext context) {
    const sky = PandaColors.sky;
    const good = Color(0xFF3DDC97);
    return SizedBox(
      height: widget.height,
      child: Stack(children: [
        if (_tilesFailed)
          Positioned.fill(
              child: Image.asset('assets/images/tripoli-route.png',
                  fit: BoxFit.cover))
        else
          FlutterMap(
            mapController: _controller,
            options: const MapOptions(
              initialCenter: LatLng(32.868, 13.160),
              initialZoom: 12.2,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.panda.platform',
                tileBuilder: (context, tileWidget, tile) =>
                    ColorFiltered(colorFilter: _darkTiles, child: tileWidget),
                errorTileCallback: (tile, error, stack) {
                  if (!_tilesFailed && mounted) {
                    setState(() => _tilesFailed = true);
                  }
                },
              ),
              PolylineLayer(polylines: [
                Polyline(
                    points: _courierRoutePts,
                    strokeWidth: 9,
                    color: sky.withValues(alpha: 0.28)),
                Polyline(
                  points: _courierRoutePts,
                  strokeWidth: 3.5,
                  color: sky,
                  pattern: StrokePattern.dashed(segments: const [7, 8]),
                ),
              ]),
              MarkerLayer(markers: [
                Marker(
                    point: _pickup,
                    width: 14,
                    height: 14,
                    child: Container(
                        decoration: BoxDecoration(
                            color: sky,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white, width: 3)))),
                Marker(
                    point: _drop,
                    width: 14,
                    height: 14,
                    child: Container(
                        decoration: BoxDecoration(
                            color: good,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white, width: 3)))),
                Marker(
                    point: _courier,
                    width: 20,
                    height: 20,
                    child: widget.stale || !widget.moving
                        ? Container(
                            decoration: BoxDecoration(
                                color: sky,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 3)))
                        : MarkerPulse(
                            color: sky,
                            child: Container(
                                decoration: BoxDecoration(
                                    color: sky,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 3))))),
              ]),
            ],
          ),
        Positioned(
          left: 18,
          bottom: 64,
          child: _mapTag('استلام', PhosphorIcons.storefront(), sky),
        ),
        Positioned(
          right: 14,
          top: 54,
          child: _mapTag('تسليم', PhosphorIcons.house(), good),
        ),
      ]),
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
