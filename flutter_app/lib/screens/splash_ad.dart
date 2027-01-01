import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/panda_theme.dart';
import 'auth_flow.dart';

/// ATLAS customer opening (approved preview .splash, ~1.6s): the sky
/// shopping bag travels a drawn route to an arched door with a location
/// pin, the door opens with soft light, the bag settles into the app
/// icon and أطـــلـــس / ATLAS appears exactly where the choice screen keeps
/// it (top:84, no jump). Direction follows the language: RTL starts at
/// the right, LTR at the left; only the route line mirrors — the bag
/// and the approved icon never mirror. Tap skips. Reduced motion: no
/// journey, brand fades in and the choice follows at 350ms.
/// No ad, no progress bar, no tagline, no start gate.
class SplashAd extends StatefulWidget {
  const SplashAd({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<SplashAd> createState() => _SplashAdState();
}

class _SplashAdState extends State<SplashAd>
    with SingleTickerProviderStateMixin {
  /// Preview: 1.5s keyframes with 60ms delay, finish at 1600ms
  /// (350ms reduced-motion).
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1560),
  );
  Timer? _timer;
  bool _done = false;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reduced = MediaQuery.disableAnimationsOf(context);
      if (_reduced) {
        _c.value = 1;
        _timer = Timer(const Duration(milliseconds: 350), _finish);
      } else {
        _c.forward();
        _timer = Timer(const Duration(milliseconds: 1600), _finish);
      }
    });
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  /// Keyframe time: 60ms delay, then 1.5s of keyframes (0..1).
  double _t(double controllerValue) =>
      ((controllerValue * 1560 - 60) / 1500).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Preview --sx: RTL 1, LTR -1. Every travel offset flips with it.
    final sx = rtl ? 1.0 : -1.0;
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: AtlasEntryBackground(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              // Preview stage is authored on a ~390px phone; scale the
              // horizontal travel on narrower screens so nothing clips.
              final scale = (width / 390).clamp(0.82, 1.0);
              final cx = width / 2;
              return AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final t = _reduced ? 1.0 : _t(_c.value);
                  return Stack(
                    children: [
                      if (!_reduced) ...[
                        // Route stage: top 232, width min(330, 92%).
                        Positioned(
                          top: 232,
                          left: cx - math.min(330, width * 0.92) / 2,
                          width: math.min(330, width * 0.92),
                          height: 240,
                          child: CustomPaint(
                            painter: _RoutePainter(t: t, rtl: rtl),
                          ),
                        ),
                        // Ground shadow under the travelling bag.
                        _bagShadow(t, sx, scale, cx),
                        // Arched door + pin + pulse at the route's end.
                        _door(t, sx, scale, cx),
                        _pin(t, sx, scale, cx),
                        _pulse(t, sx, scale, cx),
                        // The bag itself (84px, top 340).
                        _bag(t, sx, scale, cx),
                      ],
                      // Final brand block: top 84, lands exactly where
                      // the choice screen keeps it.
                      Positioned(
                        top: 84,
                        left: 0,
                        right: 0,
                        child: _brandBlock(t),
                      ),
                      // Keep the stack full-height on short screens.
                      SizedBox(width: width, height: height),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _brandBlock(double t) {
    // otile: hidden until 86%, scale .9 -> 1.035 at 94% -> 1.
    // oword: hidden until 88%, rise 13px. olat: hidden until 91%, rise 7px.
    // Reduced motion: morphFade .18s for the whole block.
    final iconOpacity =
        _reduced ? 1.0 : _kf(t, const [(0, 0), (0.86, 0), (0.94, 1), (1, 1)]);
    final iconScale = _reduced
        ? 1.0
        : _kf(t, const [(0, 0.9), (0.86, 0.9), (0.94, 1.035), (1, 1)]);
    final wordOpacity =
        _reduced ? 1.0 : _kf(t, const [(0, 0), (0.88, 0), (1, 1)]);
    final wordY = _reduced ? 0.0 : _kf(t, const [(0, 13), (0.88, 13), (1, 0)]);
    final latOpacity =
        _reduced ? 1.0 : _kf(t, const [(0, 0), (0.91, 0), (1, 1)]);
    final latY = _reduced ? 0.0 : _kf(t, const [(0, 7), (0.91, 7), (1, 0)]);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Opacity(
          opacity: iconOpacity.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: iconScale,
            child: const AtlasBagIcon(size: 92),
          ),
        ),
        const SizedBox(height: 16),
        Opacity(
          opacity: wordOpacity.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, wordY),
            child: const AtlasWordmark(height: 62),
          ),
        ),
        Opacity(
          opacity: latOpacity.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, latY),
            child: const AtlasLatin(),
          ),
        ),
      ],
    );
  }

  Widget _bag(double t, double sx, double scale, double cx) {
    // obagTravel keyframes (x, y, rotateDeg, scaleX, scaleY, opacity).
    const stops = <(double, double, double, double, double, double, double)>[
      (0, 136, 42, -6, 0.88, 0.88, 0),
      (0.07, 124, 32, -3, 1, 1, 1),
      (0.16, 98, -18, -8, 1, 1, 1),
      (0.32, 40, -50, -2, 1, 1, 1),
      (0.48, -48, -38, 5, 1, 1, 1),
      (0.60, -108, 12, 3, 1, 1, 1),
      (0.65, -123, 36, 0, 1.04, 0.92, 1),
      (0.69, -123, 27, 0, 0.97, 1.04, 1),
      (0.73, -123, 33, 0, 1, 1, 1),
      (0.82, -68, -108, 4, 0.93, 0.93, 1),
      (0.92, 0, -252, 0, 0.81, 0.81, 1),
      (0.96, 0, -252, 0, 0.79, 0.79, 0.35),
      (1, 0, -252, 0, 0.78, 0.78, 0),
    ];
    final x = _kf(t, [for (final s in stops) (s.$1, s.$2)]) * sx * scale;
    final y = _kf(t, [for (final s in stops) (s.$1, s.$3)]);
    final rot = _kf(t, [for (final s in stops) (s.$1, s.$4)]) * sx;
    final scaleX = _kf(t, [for (final s in stops) (s.$1, s.$5)]);
    final scaleY = _kf(t, [for (final s in stops) (s.$1, s.$6)]);
    final opacity = _kf(t, [for (final s in stops) (s.$1, s.$7)]);
    return Positioned(
      left: cx - 42 + x,
      top: 340 + y,
      width: 84,
      height: 84,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: rot * math.pi / 180,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
            child: CustomPaint(painter: _BagPainter()),
          ),
        ),
      ),
    );
  }

  Widget _bagShadow(double t, double sx, double scale, double cx) {
    // oshadow keyframes (x, scale, opacity); 66x14 at top 430.
    const stops = <(double, double, double, double)>[
      (0, 136, 0.8, 0),
      (0.07, 124, 1, 0.85),
      (0.16, 98, 0.78, 0.5),
      (0.32, 40, 0.58, 0.32),
      (0.48, -48, 0.66, 0.4),
      (0.60, -108, 0.94, 0.75),
      (0.65, -123, 1, 0.9),
      (0.73, -123, 1, 0.9),
      (0.82, -68, 0.6, 0.3),
      (0.90, 0, 0.4, 0),
      (1, 0, 0.4, 0),
    ];
    final x = _kf(t, [for (final s in stops) (s.$1, s.$2)]) * sx * scale;
    final s = _kf(t, [for (final s in stops) (s.$1, s.$3)]);
    final opacity = _kf(t, [for (final s in stops) (s.$1, s.$4)]);
    return Positioned(
      left: cx - 33 + x,
      top: 430,
      width: 66,
      height: 14,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: s,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x80000000), Color(0x00000000)],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _door(double t, double sx, double scale, double cx) {
    // odoorIn: rise 12px in by 18%, hold to 78%, fade/lift out 90-100%.
    final opacity =
        _kf(t, const [(0, 0), (0.18, 1), (0.78, 1), (0.90, 0), (1, 0)]);
    final y =
        _kf(t, const [(0, 12), (0.18, 0), (0.78, 0), (0.90, -6), (1, -6)]);
    // olight .5s from 960ms; opanel .55s from 940ms (of the 1.5s run,
    // after the 60ms delay: t = (ms - 60) / 1500).
    final light = _seg(t, (960 - 60) / 1500, (960 - 60 + 500) / 1500) * 0.48;
    final panel = _seg(t, (940 - 60) / 1500, (940 - 60 + 550) / 1500);
    return Positioned(
      left: cx - 36 - 123 * sx * scale,
      top: 232 + 100 + y,
      width: 72,
      height: 116,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: CustomPaint(
          painter: _DoorPainter(light: light, panel: panel),
        ),
      ),
    );
  }

  Widget _pin(double t, double sx, double scale, double cx) {
    // opinDrop: drops in at 52-62%, small bounce, out 92-100%.
    final opacity = _kf(
        t, const [(0, 0), (0.52, 0), (0.62, 1), (0.82, 1), (0.92, 0), (1, 0)]);
    final y = _kf(t, const [
      (0, -20),
      (0.52, -20),
      (0.62, 3),
      (0.68, -3),
      (0.74, 0),
      (0.82, 0),
      (0.92, -8),
      (1, -8),
    ]);
    return Positioned(
      left: cx - 15 - 123 * sx * scale,
      top: 232 + 50 + y,
      width: 30,
      height: 44,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: CustomPaint(painter: _PinPainter()),
      ),
    );
  }

  Widget _pulse(double t, double sx, double scale, double cx) {
    // opulse .62s from 1000ms: scale .4 -> 1.55, opacity .55 -> 0.
    const start = (1000 - 60) / 1500;
    const end = (1000 - 60 + 620) / 1500;
    if (t < start || t > end) return const SizedBox.shrink();
    final p = _seg(t, start, end);
    return Positioned(
      left: cx - 39 - 123 * sx * scale,
      top: 232 + 196,
      width: 78,
      height: 22,
      child: Opacity(
        opacity: (0.55 * (1 - p)).clamp(0.0, 1.0),
        child: Transform.scale(
          scale: 0.4 + 1.15 * p,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: PandaColors.sky, width: 2),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }

  /// Segment progress with the preview --ease curve.
  double _seg(double t, double a, double b) =>
      AtlasMotion.ease.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  /// CSS keyframe interpolation: cubic-bezier(.45,.05,.25,1) between
  /// stops, exactly the bag/route timing function in the preview.
  double _kf(double t, List<(double, double)> stops) {
    if (t <= stops.first.$1) return stops.first.$2;
    if (t >= stops.last.$1) return stops.last.$2;
    for (var i = 0; i < stops.length - 1; i++) {
      final (a, va) = stops[i];
      final (b, vb) = stops[i + 1];
      if (t >= a && t <= b) {
        if (b == a) return vb;
        final p = const Cubic(0.45, 0.05, 0.25, 1).transform((t - a) / (b - a));
        return va + (vb - va) * p;
      }
    }
    return stops.last.$2;
  }
}

/// Route curve (preview .oroute, viewBox 330x240):
/// M40 206 C104 206 116 116 176 110 C228 105 248 176 288 206.
/// Ghost dotted line + drawn sky line + start dot + expanding ring.
/// Mirrored in RTL only (preview --flip), so travel runs right-to-left.
class _RoutePainter extends CustomPainter {
  const _RoutePainter({required this.t, required this.rtl});
  final double t;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 330;
    final sy = size.height / 240;
    canvas.save();
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.scale(sx, sy);
    final path = Path()
      ..moveTo(40, 206)
      ..cubicTo(104, 206, 116, 116, 176, 110)
      ..cubicTo(228, 105, 248, 176, 288, 206);

    // oghost / odot: in by 14%, hold to 76%, out by 90%.
    final ghostOpacity = _opacity(t);
    if (ghostOpacity > 0) {
      final ghostPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..color = PandaColors.sky.withValues(alpha: 0.24 * ghostOpacity);
      for (final metric in path.computeMetrics()) {
        var d = 0.0;
        while (d < metric.length) {
          final end = math.min(d + 0.6, metric.length);
          canvas.drawPath(metric.extractPath(d, end), ghostPaint);
          d = end + 3.6;
        }
      }
      canvas.drawCircle(
        const Offset(40, 206),
        5,
        Paint()..color = PandaColors.sky.withValues(alpha: ghostOpacity),
      );
    }

    // oring: r 5 -> 21, opacity .75 -> 0 by 26%.
    if (t < 0.26) {
      final p = AtlasMotion.ease.transform((t / 0.26).clamp(0.0, 1.0));
      canvas.drawCircle(
        const Offset(40, 206),
        5 + 16 * p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = PandaColors.sky.withValues(alpha: 0.75 * (1 - p)),
      );
    }

    // orouteDraw: dashoffset 100 -> 0 between 7% and 65%, fade 78-90%.
    final draw = const Cubic(0.45, 0.05, 0.25, 1)
        .transform(((t - 0.07) / (0.65 - 0.07)).clamp(0.0, 1.0));
    final lineOpacity =
        t < 0.78 ? 1.0 : (1 - ((t - 0.78) / 0.12).clamp(0.0, 1.0));
    if (draw > 0 && lineOpacity > 0) {
      final metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * draw),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..color = PandaColors.sky.withValues(alpha: lineOpacity),
      );
    }
    canvas.restore();
  }

  double _opacity(double t) {
    if (t < 0.14) {
      return AtlasMotion.ease.transform((t / 0.14).clamp(0.0, 1.0));
    }
    if (t < 0.76) return 1;
    if (t < 0.90) return 1 - ((t - 0.76) / 0.14).clamp(0.0, 1.0);
    return 0;
  }

  @override
  bool shouldRepaint(_RoutePainter old) => old.t != t || old.rtl != rtl;
}

/// Arched door (preview .odoor, viewBox 72x116): sky outline, light
/// filling the arch as the inner panel slides away.
class _DoorPainter extends CustomPainter {
  const _DoorPainter({required this.light, required this.panel});
  final double light; // 0..0.48
  final double panel; // 0..1 slide progress

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 72, size.height / 116);
    final arch = Path()
      ..moveTo(8, 112)
      ..lineTo(8, 38)
      ..arcToPoint(const Offset(64, 38),
          radius: const Radius.circular(28), clockwise: true)
      ..lineTo(64, 112)
      ..close();
    canvas.drawPath(
      arch,
      Paint()..color = PandaColors.sky.withValues(alpha: 0.07),
    );
    canvas.save();
    canvas.clipPath(arch);
    if (light > 0) {
      canvas.drawPath(
        arch,
        Paint()..color = PandaColors.sky.withValues(alpha: light),
      );
    }
    // Inner panel slides -72% of its width and fades to .12.
    canvas.save();
    canvas.translate(-32 * panel, 0);
    final panelAlpha = 1 - 0.88 * panel;
    final inner = Path()
      ..moveTo(14, 112)
      ..lineTo(14, 40)
      ..arcToPoint(const Offset(58, 40),
          radius: const Radius.circular(22), clockwise: true)
      ..lineTo(58, 112)
      ..close();
    canvas.drawPath(
      inner,
      Paint()..color = PandaColors.deep.withValues(alpha: 0.5 * panelAlpha),
    );
    canvas.drawLine(
      const Offset(36, 18),
      const Offset(36, 112),
      Paint()
        ..strokeWidth = 2
        ..color = PandaColors.sky.withValues(alpha: 0.45 * panelAlpha),
    );
    canvas.drawCircle(
      const Offset(50, 76),
      3.2,
      Paint()..color = PandaColors.sky.withValues(alpha: panelAlpha),
    );
    canvas.restore();
    canvas.restore();
    canvas.drawPath(
      arch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = PandaColors.sky,
    );
    canvas.drawLine(
      const Offset(2, 112),
      const Offset(70, 112),
      Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = PandaColors.sky,
    );
  }

  @override
  bool shouldRepaint(_DoorPainter old) =>
      old.light != light || old.panel != panel;
}

/// Location pin (preview .opin, viewBox 36x44): sky teardrop, ink hole.
class _PinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 36, size.height / 44);
    final pin = Path()
      ..moveTo(18, 42)
      ..cubicTo(18, 42, 4, 28, 4, 17)
      ..arcToPoint(const Offset(32, 17),
          radius: const Radius.circular(14), clockwise: true)
      ..cubicTo(32, 28, 18, 42, 18, 42)
      ..close();
    // drop-shadow(0 8px 14px rgba(0,0,0,.35))
    canvas.save();
    canvas.translate(0, 8);
    canvas.drawPath(
      pin,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.restore();
    canvas.drawPath(pin, Paint()..color = PandaColors.sky);
    canvas.drawCircle(
        const Offset(18, 17), 5.5, Paint()..color = PandaColors.ink);
  }

  @override
  bool shouldRepaint(_PinPainter old) => false;
}

/// The travelling bag (preview .obag svg, viewBox 96x96): same sky bag
/// + black route stripe as the approved icon. Never mirrored.
class _BagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 96, size.height / 96);
    // drop-shadow(0 14px 18px rgba(0,0,0,.45)) approximated under body.
    final body = Path()
      ..moveTo(19, 40)
      ..lineTo(77, 40)
      ..lineTo(83.5, 83)
      ..arcToPoint(const Offset(74.5, 93.5),
          radius: const Radius.circular(9), clockwise: true)
      ..lineTo(21.5, 93.5)
      ..arcToPoint(const Offset(12.5, 83),
          radius: const Radius.circular(9), clockwise: true)
      ..close();
    canvas.save();
    canvas.translate(0, 14);
    canvas.drawPath(
      body,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.restore();
    // Handle: M31 44 V35 a17 17 0 0 1 34 0 V44, stroke sky 11.
    final handle = Path()
      ..moveTo(31, 44)
      ..lineTo(31, 35)
      ..arcToPoint(const Offset(65, 35),
          radius: const Radius.circular(17), clockwise: true)
      ..lineTo(65, 44);
    canvas.drawPath(
      handle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
        ..color = PandaColors.sky,
    );
    canvas.drawPath(body, Paint()..color = PandaColors.sky);
    // Route stripe: M27 75 H43 L57 61 H70, stroke ink 9.
    final stripe = Path()
      ..moveTo(27, 75)
      ..lineTo(43, 75)
      ..lineTo(57, 61)
      ..lineTo(70, 61);
    canvas.drawPath(
      stripe,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = PandaColors.ink,
    );
  }

  @override
  bool shouldRepaint(_BagPainter old) => false;
}
