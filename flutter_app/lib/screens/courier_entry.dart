import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../l10n.dart';
import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import '../widgets/otp_slots.dart';
import 'auth_flow.dart';

/// ATLAS Courier entry flow (approved courier preview, 2026-12-31):
/// truck opening -> login/signup choice -> Libyan phone OTP ->
/// courier approval (documents + vehicle) -> explicit location
/// consent -> CourierTabs (مهامي / مساري / الرسائل / أرباحي).
///
/// Demo only: OTP 123456 is shown on screen, no real SMS/account.
/// TODO(codex): Supabase Auth phone OTP + courier approval state +
/// OS location permission; server verifies courier permission on
/// every task operation (one account, role permissions server-side).

/// Approved courier app icon, converted from the exact matched SVG
/// (assets/images/atlas-courier-app-icon.svg, copied byte-for-byte)
/// to a Flutter vector painter because the app has no SVG renderer
/// dependency. Same viewBox (100), shapes and colours — not redrawn
/// with a font or a substitute glyph.
class AtlasCourierIcon extends StatelessWidget {
  const AtlasCourierIcon({super.key, this.size = 104, this.shadow = false});
  final double size;

  /// Preview: shadow only on the scene brand (.scene-brand .bag),
  /// never on the splash icon, and no border ring anywhere.
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final radius = size * 32 / 118;
    return Semantics(
      image: true,
      label: tr('أيقونة تطبيق أطـــلـــس للمندوب'),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: shadow
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 24 * size / 44,
                    offset: Offset(0, 10 * size / 44),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: CustomPaint(
            size: Size.square(size),
            painter: const _CourierIconPainter(),
          ),
        ),
      ),
    );
  }
}

class _CourierIconPainter extends CustomPainter {
  const _CourierIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.scale(s);
    // <rect width="100" height="100" fill="#03668D"/>
    canvas.drawRect(const Rect.fromLTWH(0, 0, 100, 100),
        Paint()..color = const Color(0xFF03668D));
    // White van body path, verbatim coordinates from the SVG.
    final body = Path()
      ..moveTo(20, 28)
      ..lineTo(55.5, 28)
      ..arcToPoint(const Offset(60, 32.5), radius: const Radius.circular(4.5))
      ..lineTo(60, 34)
      ..lineTo(68.4, 34)
      ..cubicTo(71.2, 34, 73.1, 35.1, 74.7, 37.4)
      ..lineTo(84.5, 51.9)
      ..cubicTo(85.6, 52.8, 86.5, 54.6, 86.5, 56.6)
      ..lineTo(86.5, 61.8)
      ..arcToPoint(const Offset(81.8, 66.5), radius: const Radius.circular(4.7))
      ..lineTo(78.2, 66.5)
      ..arcToPoint(const Offset(59.2, 66.5),
          radius: const Radius.circular(9.5), clockwise: false)
      ..lineTo(40.4, 66.5)
      ..arcToPoint(const Offset(21.4, 66.5),
          radius: const Radius.circular(9.5), clockwise: false)
      ..lineTo(20, 66.5)
      ..arcToPoint(const Offset(14.5, 61), radius: const Radius.circular(5.5))
      ..lineTo(14.5, 33.5)
      ..arcToPoint(const Offset(20, 28), radius: const Radius.circular(5.5))
      ..close();
    canvas.drawPath(body, Paint()..color = Colors.white);
    // Window.
    final window = Path()
      ..moveTo(64, 39)
      ..lineTo(68.4, 39)
      ..quadraticBezierTo(69.8, 39, 70.6, 40.1)
      ..lineTo(75.7, 47.4)
      ..quadraticBezierTo(76.2, 48.2, 75.2, 48.2)
      ..lineTo(64, 48.2)
      ..quadraticBezierTo(63.2, 48.2, 63.2, 47.4)
      ..lineTo(63.2, 39.8)
      ..quadraticBezierTo(63.2, 39, 64, 39)
      ..close();
    canvas.drawPath(window, Paint()..color = const Color(0xFF03668D));
    // Sky route stripe.
    final stripe = Path()
      ..moveTo(24, 47.2)
      ..lineTo(34.5, 47.2)
      ..lineTo(43.2, 38.5)
      ..lineTo(53, 38.5)
      ..lineTo(53, 44)
      ..lineTo(45.4, 44)
      ..lineTo(36.7, 52.7)
      ..lineTo(24, 52.7)
      ..close();
    canvas.drawPath(stripe, Paint()..color = const Color(0xFF4EBEF0));
    // Wheels.
    final wheel = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(30.9, 66.6), 6.3, wheel);
    canvas.drawCircle(const Offset(68.7, 66.6), 6.3, wheel);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Preview entry background:
/// linear-gradient(180deg,#0E5A7A,#0A4258 42%,#07141C 78%,#0C0E12).
class _CourierEntryBackground extends StatelessWidget {
  const _CourierEntryBackground({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0E5A7A),
            Color(0xFF0A4258),
            Color(0xFF07141C),
            Color(0xFF0A0D11),
          ],
          stops: [0, 0.42, 0.78, 1],
        ),
      ),
      child: child,
    );
  }
}

class _CourierTag extends StatelessWidget {
  const _CourierTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: PandaColors.sky.withValues(alpha: 0.16),
        border: Border.all(color: PandaColors.sky.withValues(alpha: 0.45)),
        borderRadius: BorderRadius.circular(PandaRadius.pill),
      ),
      child: Text(
        tr('تطبيق المندوب'),
        style: const TextStyle(
          fontFamily: 'Thmanyah',
          fontSize: 13.5,
          height: 1.65,
          fontWeight: FontWeight.w700,
          color: Color(0xFFD9F2FF),
        ),
      ),
    );
  }
}

class _EntryButton extends StatelessWidget {
  const _EntryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.ghost = false,
  });
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool ghost;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      enabled: onPressed != null,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor:
              ghost ? Colors.white.withValues(alpha: 0.04) : PandaColors.sky,
          foregroundColor: ghost ? Colors.white : const Color(0xFF06222F),
          minimumSize: const Size.fromHeight(56),
          side: ghost
              ? BorderSide(
                  color: PandaColors.sky.withValues(alpha: 0.65), width: 1.5)
              : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PandaRadius.pill),
          ),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 21),
        label: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Thmanyah',
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed, this.dark = false});
  final VoidCallback onPressed;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tr('رجوع'),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: dark
                ? const Color(0xFF1A1F28)
                : Colors.white.withValues(alpha: 0.08),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
          ),
          // Directional: Arabic back points right, English left.
          child: Icon(backArrowIcon(), size: 20, color: Colors.white),
        ),
      ),
    );
  }
}

void _courierToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontFamily: 'Thmanyah', fontSize: 13.5, height: 1.6),
        ),
        backgroundColor: const Color(0xFF1C2531),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: BorderSide(color: PandaColors.sky.withValues(alpha: 0.5)),
        ),
        duration: const Duration(milliseconds: 4200),
      ),
    );
}

// ---------------------------------------------------------------------------
// Opening: the van drives the curved delivery route into the icon.
// 1.6s total, tap skips, reduced-motion shows the settled brand,
// RTL mirrors the whole stage so travel follows reading direction.
// ---------------------------------------------------------------------------

class CourierOpeningScreen extends StatefulWidget {
  const CourierOpeningScreen({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<CourierOpeningScreen> createState() => _CourierOpeningScreenState();
}

class _CourierOpeningScreenState extends State<CourierOpeningScreen>
    with SingleTickerProviderStateMixin {
  // Preview scheduleSplash: 1620ms, then splash-out 290ms.
  static const _total = Duration(milliseconds: 1620);
  late final AnimationController _c =
      AnimationController(vsync: this, duration: _total);
  Timer? _timer;
  bool _started = false;
  bool _done = false;
  bool _out = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Reduced motion: settled brand, 650ms, straight to choice.
      _c.value = 1;
      _timer = Timer(const Duration(milliseconds: 650), _finish);
    } else {
      _c.forward();
      _timer = Timer(_total, () {
        if (!mounted || _done) return;
        setState(() => _out = true);
        _timer = Timer(const Duration(milliseconds: 290), _finish);
      });
    }
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    _timer?.cancel();
    widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  /// Timeline helper: progress of a segment starting at [startMs]
  /// lasting [durMs] within the 1620ms opening.
  double _seg(double t, int startMs, int durMs, Curve curve) {
    final raw = ((t * 1620 - startMs) / durMs).clamp(0.0, 1.0);
    return curve.transform(raw);
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Scaffold(
      body: _CourierEntryBackground(
        // Preview splash has no buttons and no tap-skip.
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final routeP = _seg(t, 90, 1020, AtlasMotion.ease);
              final vanP = _seg(t, 90, 1080, const Cubic(0.45, 0.02, 0.25, 1));
              final pinP = _seg(t, 980, 420, AtlasMotion.spring);
              final iconP = _seg(t, 1020, 550, AtlasMotion.spring);
              final logoP = _seg(t, 1120, 440, AtlasMotion.ease);
              final latinP = _seg(t, 1200, 400, AtlasMotion.ease);
              final tagP = _seg(t, 1280, 320, AtlasMotion.spring);
              final stageW =
                  math.min(340.0, MediaQuery.sizeOf(context).width * 0.86);
              return Center(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Route stage mirrors in RTL (preview scaleX(-1)).
                      Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.diagonal3Values(rtl ? -1 : 1, 1, 1),
                        child: AnimatedOpacity(
                          opacity: _out ? 0 : 1,
                          duration: const Duration(milliseconds: 290),
                          curve: AtlasMotion.ease,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 290),
                            curve: AtlasMotion.ease,
                            transform: Matrix4.translationValues(
                                0, _out ? (rtl ? 14 : -14) : 0, 0),
                            child: CustomPaint(
                              size: Size(stageW, stageW * 212 / 340),
                              painter: _RouteStagePainter(
                                  progress: routeP,
                                  vanProgress: vanP,
                                  pinP: pinP),
                            ),
                          ),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 290),
                        curve: AtlasMotion.ease,
                        transform: Matrix4.translationValues(
                            0, -30 + (_out ? -52 : 0), 0),
                        child: Opacity(
                          opacity: iconP.clamp(0.0, 1.0),
                          child: Transform.scale(
                            scale: (0.86 + 0.14 * iconP) * (_out ? .79 : 1),
                            child: const AtlasCourierIcon(size: 118),
                          ),
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: _out ? .25 : logoP.clamp(0.0, 1.0),
                        duration: const Duration(milliseconds: 290),
                        curve: AtlasMotion.ease,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 290),
                          curve: AtlasMotion.ease,
                          transform: Matrix4.translationValues(
                              0, 12 * (1 - logoP) + (_out ? -30 : 0), 0),
                          child: Transform.scale(
                            scale: _out ? .92 : 1,
                            // Preview .logo-ar: 64px/900, kashida.
                            child: const AtlasWordmark(height: 88),
                          ),
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: _out ? 0 : latinP.clamp(0.0, 1.0),
                        duration: const Duration(milliseconds: 290),
                        curve: AtlasMotion.ease,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 290),
                          curve: AtlasMotion.ease,
                          transform:
                              Matrix4.translationValues(0, _out ? -14 : 0, 0),
                          // Preview .logo-en: 17px, .55em tracking.
                          child: const AtlasLatin(
                              fontSize: 17, letterSpacing: 9.35),
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: _out ? 0 : tagP.clamp(0.0, 1.0),
                        duration: const Duration(milliseconds: 290),
                        curve: AtlasMotion.ease,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 290),
                          curve: AtlasMotion.ease,
                          transform:
                              Matrix4.translationValues(0, _out ? -14 : 0, 0),
                          child: Transform.scale(
                            scale: 0.82 + 0.18 * tagP,
                            child: const _CourierTag(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Curved route (preview path M18 182 C86 182 84 104 150 94
/// C214 84 224 34 302 34 in a 340x212 stage): dashed ghost, sky
/// draw-on, start dot, destination pin pop, van travelling the
/// curve with tangent rotation and spinning wheels.
class _RouteStagePainter extends CustomPainter {
  const _RouteStagePainter(
      {required this.progress, required this.vanProgress, this.pinP = 1});
  final double progress;
  final double vanProgress;
  final double pinP;

  Path _routePath() => Path()
    ..moveTo(18, 182)
    ..cubicTo(86, 182, 84, 104, 150, 94)
    ..cubicTo(214, 84, 224, 34, 302, 34);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 340, size.height / 212);
    final route = _routePath();
    final metric = route.computeMetrics().first;
    // Ghost dashes.
    final ghost = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    var d = 0.0;
    while (d < metric.length) {
      canvas.drawPath(
          metric.extractPath(d, math.min(d + 2, metric.length)), ghost);
      d += 11;
    }
    // Drawn route.
    final drawn = Paint()
      ..color = PandaColors.sky
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(metric.extractPath(0, metric.length * progress), drawn);
    // Start dot.
    canvas.drawCircle(
        const Offset(18, 182), 6.5, Paint()..color = Colors.white);
    canvas.drawCircle(
        const Offset(18, 182),
        6.5,
        Paint()
          ..color = PandaColors.sky
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5);
    // Destination pin pops at 980ms (preview pinPop).
    if (pinP > 0) {
      canvas.save();
      canvas.translate(304, 22);
      final scale = (0.5 + 0.62 * pinP) * (pinP >= 1 ? 0.89 : 1);
      canvas.scale(scale);
      canvas.translate(0, -14 * (1 - pinP));
      final pin = Path()
        ..moveTo(0, 17)
        ..cubicTo(-10, 7, -14, 1, -14, -6)
        ..arcToPoint(const Offset(14, -6), radius: const Radius.circular(14))
        ..cubicTo(14, 1, 10, 7, 0, 17)
        ..close();
      canvas.drawPath(pin, Paint()..color = PandaColors.sky);
      canvas.drawCircle(
          const Offset(0, -6), 5.4, Paint()..color = const Color(0xFF0A4258));
      canvas.restore();
    }
    // Van: preview vanDrive keyframes verbatim (translate/rotate/
    // scale/opacity), 1.08s from 90ms.
    if (vanProgress > 0 && vanProgress < 1) {
      const keys = <(double, double, double, double, double, double)>[
        // t, x, y, rotateDeg, scale, opacity
        (0, -16, 146, 0, .92, 0),
        (.1, 5, 139, -11, .95, 1),
        (.3, 48, 124, -34, 1, 1),
        (.52, 104, 72, -16, 1, 1),
        (.72, 172, 52, -26, .97, 1),
        (.9, 232, 12, -8, .9, 1),
        (1, 258, 4, 0, .72, 0),
      ];
      var a = keys.first, b = keys.last;
      for (var i = 0; i < keys.length - 1; i++) {
        if (vanProgress >= keys[i].$1 && vanProgress <= keys[i + 1].$1) {
          a = keys[i];
          b = keys[i + 1];
          break;
        }
      }
      final k = b.$1 == a.$1
          ? 0.0
          : ((vanProgress - a.$1) / (b.$1 - a.$1)).clamp(0.0, 1.0);
      double lerp(double x, double y) => x + (y - x) * k;
      canvas.save();
      canvas.translate(lerp(a.$2, b.$2), lerp(a.$3, b.$3));
      canvas.rotate(lerp(a.$4, b.$4) * math.pi / 180);
      canvas.scale(lerp(a.$5, b.$5));
      _paintVan(canvas, lerp(a.$6, b.$6).clamp(0.0, 1.0), vanProgress);
      canvas.restore();
    }
  }

  /// Preview route-van shapes (72x52 viewBox).
  void _paintVan(Canvas canvas, double alpha, double progress) {
    Color c(Color base) => base.withValues(alpha: alpha);
    final body = Path()
      ..moveTo(4, 38)
      ..lineTo(4, 12)
      ..arcToPoint(const Offset(10, 6), radius: const Radius.circular(6))
      ..lineTo(40, 6)
      ..arcToPoint(const Offset(46, 12), radius: const Radius.circular(6))
      ..lineTo(46, 16)
      ..lineTo(54.4, 16)
      ..cubicTo(56.2, 16, 57.9, 16.7, 58.3, 17.9)
      ..lineTo(66, 27)
      ..cubicTo(66.9, 28.1, 67.4, 29.5, 67.4, 30.8)
      ..lineTo(67.4, 38)
      ..arcToPoint(const Offset(64.4, 41), radius: const Radius.circular(3))
      ..lineTo(60.2, 41)
      ..arcToPoint(const Offset(41.8, 41),
          radius: const Radius.circular(9.5), clockwise: false)
      ..lineTo(25.2, 41)
      ..arcToPoint(const Offset(6.8, 41),
          radius: const Radius.circular(9.5), clockwise: false)
      ..lineTo(7, 41)
      ..arcToPoint(const Offset(4, 38), radius: const Radius.circular(3))
      ..close();
    canvas.drawPath(body, Paint()..color = c(Colors.white));
    final stripe = Path()
      ..moveTo(13, 27)
      ..lineTo(25, 27)
      ..lineTo(32, 19)
      ..lineTo(45, 19)
      ..lineTo(45, 25)
      ..lineTo(33, 25)
      ..lineTo(26, 33)
      ..lineTo(13, 33)
      ..close();
    canvas.drawPath(stripe, Paint()..color = c(PandaColors.sky));
    final window = Path()
      ..moveTo(50, 20)
      ..lineTo(54.6, 20)
      ..quadraticBezierTo(56.2, 20, 56.9, 21.1)
      ..lineTo(61.9, 27)
      ..lineTo(50, 27)
      ..close();
    canvas.drawPath(window, Paint()..color = c(PandaColors.deep));
    for (final cx in [16.0, 51.0]) {
      canvas.drawCircle(Offset(cx, 41), 6.4, Paint()..color = c(Colors.white));
      canvas.drawCircle(
          Offset(cx, 41), 2.6, Paint()..color = c(PandaColors.deep));
      // Wheel spoke rotates with travel.
      final a = progress * math.pi * 6;
      canvas.drawLine(
        Offset(cx, 41),
        Offset(cx + 5 * math.cos(a), 41 + 5 * math.sin(a)),
        Paint()
          ..color = c(PandaColors.deep)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RouteStagePainter old) =>
      old.progress != progress ||
      old.vanProgress != vanProgress ||
      old.pinP != pinP;
}

// ---------------------------------------------------------------------------
// Choice / phone / OTP
// ---------------------------------------------------------------------------

class CourierChoiceScreen extends StatelessWidget {
  const CourierChoiceScreen({
    super.key,
    required this.onLogin,
    required this.onSignup,
  });
  final VoidCallback onLogin;
  final VoidCallback onSignup;

  @override
  Widget build(BuildContext context) {
    final bottomSafe = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      body: _CourierEntryBackground(
        child: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(30, 64, 30, 40 + bottomSafe),
                child: Column(
                  children: [
                    const AtlasCourierIcon(size: 104),
                    const SizedBox(height: 20),
                    const AtlasWordmark(height: 62),
                    const AtlasLatin(),
                    const _CourierTag(),
                    const SizedBox(height: 6),
                    Text(
                      tr('أهــلاً بيــك في أطـــلـــس للتوصيــل'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 31,
                        height: 1.55,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr('سجّل دخولك أو أنشئ حساب مندوب برقم هاتفك الليبي — بلا كلمة سر، ورمز تأكيد يوصلك برسالة نصية.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 15.5,
                        height: 1.9,
                        color: Color(0xFFC9E6F5),
                      ),
                    ),
                    const Spacer(),
                    _EntryButton(
                      label: tr('تسجيل الدخول'),
                      icon: PhosphorIcons.userCircle(),
                      onPressed: onLogin,
                    ),
                    const SizedBox(height: 13),
                    _EntryButton(
                      label: tr('إنشاء حساب جديد'),
                      icon: PhosphorIcons.car(),
                      ghost: true,
                      onPressed: onSignup,
                    ),
                    const SizedBox(height: 22),
                    Text(
                      tr('حسابك واحد في أطـــلـــس — هنا تشتغل مندوب بس، والتسوّق من تطبيق الزبون بنفس الرقم.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 13.5,
                        height: 1.85,
                        color: Color(0xFF9FC6DA),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Normalizes a Libyan mobile in any written format: 0912345678,
/// 91 234 5678, +218 91 234 5678, 00218912345678, Arabic-Indic
/// digits. Returns the 9-digit national number or '' when invalid.
String normalizeLibyaPhone(String input) {
  var d = input
      .replaceAllMapped(
          RegExp(r'[٠-٩]'), (m) => '${m.group(0)!.codeUnitAt(0) - 0x660}')
      .replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('00218')) {
    d = d.substring(5);
  } else if (d.startsWith('218') && d.length > 9) {
    d = d.substring(3);
  }
  if (d.startsWith('0')) d = d.substring(1);
  return RegExp(r'^9\d{8}$').hasMatch(d) ? d : '';
}

String formatLibyaPhone(String national) => national.length == 9
    ? '${national.substring(0, 2)} ${national.substring(2, 5)} ${national.substring(5)}'
    : national;

class CourierPhoneScreen extends StatefulWidget {
  const CourierPhoneScreen({
    super.key,
    required this.signup,
    required this.onBack,
    required this.onSend,
  });
  final bool signup;
  final VoidCallback onBack;

  /// Normalized 9-digit national number.
  final ValueChanged<String> onSend;

  @override
  State<CourierPhoneScreen> createState() => _CourierPhoneScreenState();
}

class _CourierPhoneScreenState extends State<CourierPhoneScreen> {
  final _phone = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _send() {
    final national = normalizeLibyaPhone(_phone.text);
    if (national.isEmpty) {
      setState(() => _error = tr(
          'الرقم مش صحيح — اكتب رقماً ليبياً من 9 أرقام يبدأ بـ 9، بصيغة 091 أو ‎+218 91‎.'));
      return;
    }
    setState(() => _error = null);
    widget.onSend(national);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _CourierEntryBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(30, 24, 30, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _BackButton(onPressed: widget.onBack),
                    const Spacer(),
                    const AtlasCourierIcon(size: 52),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  widget.signup ? tr('حساب مندوب جديد') : tr('تسجيل الدخول'),
                  style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 31,
                    height: 1.55,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  tr('سجّل دخولك أو أنشئ حساب مندوب برقم هاتفك الليبي — بلا كلمة سر، ورمز تأكيد يوصلك برسالة نصية.'),
                  style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 15.5,
                    height: 1.9,
                    color: Color(0xFFC9E6F5),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  tr('رقم الهاتف الليبي'),
                  style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC9E6F5),
                  ),
                ),
                const SizedBox(height: 8),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      border: Border.all(
                          color: PandaColors.sky.withValues(alpha: 0.4),
                          width: 1.5),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Row(
                      children: [
                        const Text(
                          '+218',
                          style: TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: PandaColors.sky,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _phone,
                            keyboardType: TextInputType.phone,
                            autofillHints: const [
                              AutofillHints.telephoneNumber
                            ],
                            style: const TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                              color: Colors.white,
                            ),
                            decoration: const InputDecoration(
                              hintText: '091 234 5678',
                              hintStyle: TextStyle(
                                  color: Color(0xFF7FA6BC), letterSpacing: 1),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 12),
                            ),
                            onSubmitted: (_) => _send(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  tr('اكتبه بصيغة 091 أو 92 أو ‎+218‎ أو 00218 — نقبلوه كيف ما كتبته.'),
                  style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 13.5,
                    height: 1.7,
                    color: Color(0xFF9FC6DA),
                  ),
                ),
                SizedBox(
                  height: 34,
                  child: _error == null
                      ? null
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 13.5,
                              height: 1.7,
                              color: Color(0xFFFF9B9B),
                            ),
                          ),
                        ),
                ),
                _EntryButton(
                  label: tr('ابعث رمز التأكيد'),
                  icon: PhosphorIcons.paperPlaneTilt(),
                  onPressed: _send,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CourierOtpScreen extends StatefulWidget {
  const CourierOtpScreen({
    super.key,
    required this.phone,
    required this.onBack,
    required this.onDone,
  });

  /// Normalized 9-digit national number.
  final String phone;
  final VoidCallback onBack;
  final VoidCallback onDone;

  @override
  State<CourierOtpScreen> createState() => _CourierOtpScreenState();
}

class _CourierOtpScreenState extends State<CourierOtpScreen>
    with SingleTickerProviderStateMixin {
  static const _demoCode = '123456';
  late final _otpSlots = OtpSlots(6, onChanged: () {
    if (mounted) setState(() => _error = null);
  });
  List<TextEditingController> get _boxes => _otpSlots.controllers;
  List<FocusNode> get _focus => _otpSlots.focusNodes;
  late final AnimationController _shake = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 340));
  String? _error;
  bool _success = false;
  bool _verifying = false;

  @override
  void dispose() {
    _shake.dispose();
    _otpSlots.dispose();
    super.dispose();
  }

  String get _code => _boxes.map((c) => c.text).join();

  Future<void> _fillDemo() async {
    final reduced = MediaQuery.disableAnimationsOf(context);
    for (var i = 0; i < 6; i++) {
      if (!mounted) return;
      setState(() => _boxes[i].text = _demoCode[i]);
      if (!reduced) {
        await Future<void>.delayed(const Duration(milliseconds: 55));
      }
    }
    await Future<void>.delayed(Duration(milliseconds: reduced ? 60 : 150));
    _verify();
  }

  void _verify() {
    if (_verifying) return;
    if (_code != _demoCode) {
      setState(() => _error = tr('الرمز غلط — جرّب رمز التجربة اللي فوق.'));
      if (!MediaQuery.disableAnimationsOf(context)) {
        _shake.forward(from: 0);
      }
      return;
    }
    _verifying = true;
    setState(() {
      _error = null;
      _success = true;
    });
    final reduced = MediaQuery.disableAnimationsOf(context);
    Timer(Duration(milliseconds: reduced ? 0 : 340), () {
      if (mounted) widget.onDone();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _CourierEntryBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(30, 24, 30, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _BackButton(onPressed: widget.onBack),
                    const Spacer(),
                    const AtlasCourierIcon(size: 52),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  tr('رمز التأكيد'),
                  style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 31,
                    height: 1.55,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${tr('بعثنا رمز من 6 أرقام لرقمك')} '),
                      TextSpan(
                        text:
                            '\u200e+218 ${formatLibyaPhone(widget.phone)}\u200e',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ],
                  ),
                  style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 15.5,
                    height: 1.9,
                    color: Color(0xFFC9E6F5),
                  ),
                ),
                const SizedBox(height: 22),
                AnimatedBuilder(
                  animation: _shake,
                  builder: (context, child) {
                    final dx = _shake.isAnimating
                        ? math.sin(_shake.value * math.pi * 4) *
                            6 *
                            (1 - _shake.value)
                        : 0.0;
                    return Transform.translate(
                        offset: Offset(dx, 0), child: child);
                  },
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 6; i++) ...[
                          if (i > 0) const SizedBox(width: 9),
                          SizedBox(
                            width: 48,
                            height: 60,
                            child: TextField(
                              controller: _boxes[i],
                              focusNode: _focus[i],
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9٠-٩]')),
                              ],
                              style: const TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 25,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: _success
                                    ? const Color(0xFF3DDC97)
                                        .withValues(alpha: 0.16)
                                    : Colors.white.withValues(alpha: 0.07),
                                contentPadding: EdgeInsets.zero,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(
                                    color: _success
                                        ? const Color(0xFF3DDC97)
                                        : PandaColors.sky
                                            .withValues(alpha: 0.45),
                                    width: 1.5,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(
                                    color: _success
                                        ? const Color(0xFF3DDC97)
                                        : PandaColors.sky
                                            .withValues(alpha: 0.45),
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: const BorderSide(
                                      color: PandaColors.sky, width: 1.5),
                                ),
                              ),
                              onTap: () => _otpSlots.handleTap(i),
                              onChanged: (v) => _otpSlots.handleChanged(i, v),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // Demo code is explicit and clear (preview demobox).
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFC24B).withValues(alpha: 0.1),
                    border: Border.all(
                        color: const Color(0xFFFFC24B).withValues(alpha: 0.55)),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Text(
                        tr('رمز التأكيد'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 13.5,
                          color: Color(0xFFFFE9BC),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '123456',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 9,
                          color: Color(0xFFFFC24B),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 34,
                  child: _error == null
                      ? null
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 13.5,
                              height: 1.7,
                              color: Color(0xFFFF9B9B),
                            ),
                          ),
                        ),
                ),
                _EntryButton(
                  label: tr('عبّي رمز التجربة وادخل'),
                  icon: PhosphorIcons.sparkle(),
                  onPressed: _fillDemo,
                ),
                const SizedBox(height: 13),
                _EntryButton(
                  label: tr('تأكيد والدخول'),
                  icon: PhosphorIcons.check(),
                  ghost: true,
                  onPressed: _verify,
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () => _courierToast(
                        context, tr('تم، بعثنا رمز جديد لرقمك (تجربة).')),
                    child: Text(
                      tr('ما وصلكش؟ ابعث من جديد'),
                      style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFC9E6F5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Approval (documents + vehicle) and explicit location consent
// ---------------------------------------------------------------------------

class _DarkTopBar extends StatelessWidget {
  const _DarkTopBar({required this.title, this.onBack});
  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
      child: Row(
        children: [
          if (onBack != null) ...[
            _BackButton(onPressed: onBack!, dark: true),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 23,
                height: 1.55,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFFC24B).withValues(alpha: 0.14),
              border: Border.all(
                  color: const Color(0xFFFFC24B).withValues(alpha: 0.4)),
              borderRadius: BorderRadius.circular(PandaRadius.pill),
            ),
            child: Text(
              tr('تجربة'),
              style: const TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFFFFC24B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CourierApprovalScreen extends StatelessWidget {
  const CourierApprovalScreen({
    super.key,
    required this.onBack,
    required this.onDone,
  });
  final VoidCallback onBack;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final steps = <(IconData, String, String, bool, String)>[
      (
        PhosphorIcons.check(),
        tr('طلب الانضمام'),
        tr('وصلنا طلبك ورقمك تأكد.'),
        true,
        tr('طلب الانضمام وصل ورقم هاتفك تأكد برمز التأكيد.'),
      ),
      (
        PhosphorIcons.clock(),
        tr('الأوراق'),
        tr('بطاقة الهوية ورخصة القيادة قيد المراجعة.'),
        false,
        tr('الأوراق المطلوبة: بطاقة الهوية ورخصة القيادة — الإدارة تراجعها قبل أول مهمة.'),
      ),
      (
        PhosphorIcons.car(),
        tr('المركبة'),
        tr('بيانات المركبة وصورتها قيد المراجعة.'),
        false,
        tr('المركبة: بياناتها وصورتها ولوحتها قيد المراجعة عند إدارة أطـــلـــس.'),
      ),
    ];
    return Scaffold(
      backgroundColor: PandaColors.ink,
      body: SafeArea(
        child: Column(
          children: [
            _DarkTopBar(title: tr('اعتماد المندوب'), onBack: onBack),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('قبل ما توصلك أول مهمة، نراجعوا طلبك وأوراقك ومركبتك. ما فيش مهام قبل الاعتماد.'),
                      style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 14.5,
                        height: 1.8,
                        color: Color(0xFF9FB3C4),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 17),
                      decoration: BoxDecoration(
                        color: const Color(0xFF14181F),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.09)),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < steps.length; i++) ...[
                            if (i > 0)
                              Divider(
                                  height: 1,
                                  color: Colors.white.withValues(alpha: 0.09)),
                            InkWell(
                              onTap: () => _courierToast(context, steps[i].$5),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 13),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: (steps[i].$4
                                                ? const Color(0xFF3DDC97)
                                                : const Color(0xFFFFC24B))
                                            .withValues(alpha: 0.13),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        steps[i].$1,
                                        size: 20,
                                        color: steps[i].$4
                                            ? const Color(0xFF3DDC97)
                                            : const Color(0xFFFFC24B),
                                      ),
                                    ),
                                    const SizedBox(width: 13),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            steps[i].$2,
                                            style: const TextStyle(
                                              fontFamily: 'Thmanyah',
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                          Text(
                                            steps[i].$3,
                                            style: const TextStyle(
                                              fontFamily: 'Thmanyah',
                                              fontSize: 13,
                                              height: 1.75,
                                              color: Color(0xFF9FB3C4),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 11, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: (steps[i].$4
                                                ? const Color(0xFF3DDC97)
                                                : const Color(0xFFFFC24B))
                                            .withValues(alpha: 0.13),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        steps[i].$4
                                            ? tr('تم')
                                            : tr('قيد المراجعة'),
                                        style: TextStyle(
                                          fontFamily: 'Thmanyah',
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: steps[i].$4
                                              ? const Color(0xFF3DDC97)
                                              : const Color(0xFFFFC24B),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _EntryButton(
                      label: tr('اعتمدني تجريبياً وكمّل'),
                      icon: PhosphorIcons.sealCheck(),
                      onPressed: onDone,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      tr('في النسخة الحقيقية الاعتماد يجي من إدارة أطـــلـــس بعد مراجعة الأوراق، وتوصلك رسالة أول ما يتفعّل حسابك.'),
                      style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 13.5,
                        height: 1.8,
                        color: Color(0xFF9FB3C4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Explicit location consent before first availability. PRD rules:
/// scheduled grouped rounds; a customer's live map opens only while
/// heading to that customer and closes after their delivery.
class CourierConsentScreen extends StatelessWidget {
  const CourierConsentScreen({super.key, required this.onDone});

  /// true = consented, false = not now (enters unavailable/locked).
  final ValueChanged<bool> onDone;

  @override
  Widget build(BuildContext context) {
    final bullets = <String>[
      tr('المهمة جولة مجدولة مجمّعة: عدة وقفات ومتاجر وزبائن في مسار واحد، واليوم التالي هو الأساسي.'),
      tr('موقعك يتشغّل بس وانت متاح وعندك جولة نشطة قبلتها، وباش نرتّبوا وقفاتك ونحسبوا وصولك.'),
      tr('الخريطة الحية تنفتح لكل زبون بس وانت متوجه ليه هو، وتتسكر فوراً بعد تسليمه — ما يشوفش وقفات الزبائن الثانيين.'),
      tr('يوقف التتبع طول لما تسكّر التطبيق بالكامل، أو تطفي الإتاحة، أو تسحب موافقتك، أو تكمّل الجولة.'),
      tr('عنوان كل زبون يبان منطقة بس قبل الاستلام، والعنوان الكامل بعد ما تستلم طلبه، ويختفي بعد التسليم.'),
    ];
    return Scaffold(
      backgroundColor: PandaColors.ink,
      body: SafeArea(
        child: Column(
          children: [
            _DarkTopBar(title: tr('موافقة على مشاركة الموقع')),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('قبل ما تتفعّل وتوصلك الجولات، لازم توافق بصراحة على مشاركة موقعك. هذي حدودها بالضبط:'),
                      style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 14.5,
                        height: 1.8,
                        color: Color(0xFF9FB3C4),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 17),
                      decoration: BoxDecoration(
                        color: const Color(0xFF14181F),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.09)),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < bullets.length; i++) ...[
                            if (i > 0)
                              Divider(
                                  height: 1,
                                  color: Colors.white.withValues(alpha: 0.09)),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(PhosphorIcons.shieldCheck(),
                                      size: 19, color: PandaColors.sky),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(
                                      bullets[i],
                                      style: const TextStyle(
                                        fontFamily: 'Thmanyah',
                                        fontSize: 13.5,
                                        height: 1.8,
                                        color: Color(0xFFD7E6F0),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Important action: hold 1.8s (release cancels).
                    HoldToConfirmButton(
                      label: tr('أوافق وأفعّل موقعي'),
                      icon: PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
                      backgroundColor: PandaColors.sky,
                      foregroundColor: const Color(0xFF06222F),
                      fillColor:
                          const Color(0xFF06222F).withValues(alpha: 0.28),
                      holdDuration: const Duration(milliseconds: 1800),
                      height: 56,
                      onConfirmed: () => onDone(true),
                    ),
                    const SizedBox(height: 13),
                    _EntryButton(
                      label: tr('مش توا'),
                      icon: PhosphorIcons.x(),
                      ghost: true,
                      onPressed: () => onDone(false),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      tr('بلا موافقة ما نقدروش نفعّلوك ولا نبعثولك جولات — تقدر توافق في أي وقت من أرباحي.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 13.5,
                        height: 1.8,
                        color: Color(0xFF9FB3C4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
