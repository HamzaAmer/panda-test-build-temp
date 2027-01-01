import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../l10n.dart';
import '../theme/panda_theme.dart';
import '../widgets/otp_slots.dart';
import 'courier_entry.dart'
    show AtlasCourierIcon, normalizeLibyaPhone, formatLibyaPhone;

/// PAGE 1 — courier entry/login, approved preview element-for-element
/// (Hamza approved 2027-01-01): one continuous night street, choice /
/// phone / OTP share the scene; three parallax layers (skyline, shops,
/// road) travel at three speeds, wheels roll exactly with distance,
/// typing advances the scooter, OTP slots are underlines 3–3, primary
/// button morphs label -> spinner -> check, then ride-away + sky veil
/// morph into مهامي (login) or approval (signup). No excess text.
/// TODO(codex): Supabase Auth phone OTP; any 6 digits pass in preview.
class CourierLoginPage extends StatefulWidget {
  const CourierLoginPage({
    super.key,
    required this.onLoginDone,
    required this.onSignupDone,
  });
  final VoidCallback onLoginDone;
  final VoidCallback onSignupDone;

  @override
  State<CourierLoginPage> createState() => _CourierLoginPageState();
}

enum _Stage { choice, phone, otp }

class _CourierLoginPageState extends State<CourierLoginPage>
    with TickerProviderStateMixin {
  _Stage _stage = _Stage.choice;
  bool _signup = false;
  bool _busy = false;
  bool _rev = false;
  bool _riding = false;
  String _phoneErr = '';
  String _otpErr = '';
  bool _otpError = false;
  bool _otpSuccess = false;
  int _phoneDigits = 0;
  int _otpDigits = 0;
  int _focusSlot = 0;

  final _phone = TextEditingController();
  late final _otpSlots =
      OtpSlots(6, onChanged: _otpChanged, onFocusChanged: (i) {
    if (mounted && _focusSlot != i) setState(() => _focusSlot = i);
  });
  List<TextEditingController> get _slots => _otpSlots.controllers;
  List<FocusNode> get _slotFocus => _otpSlots.focusNodes;
  final _phoneFocus = FocusNode();
  Timer? _autoTimer;
  late final AnimationController _away = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1260));
  late final AnimationController _shake = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 380));
  // Preview slotPulse: focused empty slot dot, 1.15s ease-in-out.
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1150))
    ..repeat(reverse: true);

  bool get _reduced => MediaQuery.disableAnimationsOf(context);
  bool get _rtl => Directionality.of(context) == TextDirection.rtl;
  double get _dir => _rtl ? 1 : -1;

  @override
  void dispose() {
    _autoTimer?.cancel();
    _away.dispose();
    _shake.dispose();
    _pulse.dispose();
    _phone.dispose();
    _phoneFocus.dispose();
    _otpSlots.dispose();
    super.dispose();
  }

  // Preview stage offsets (px in a 392-wide frame):
  // far, mid, road, wheelDeg, riderX, riderScale, riderY.
  (double, double, double, double, double, double, double) get _offsets {
    final base = switch (_stage) {
      _Stage.choice => (0.0, 0.0, 0.0, 0.0, 14.0, 1.0, 0.0),
      _Stage.phone => (9.0, 24.0, 52.0, -132.0, -16.0, .965, -4.0),
      _Stage.otp => (18.0, 48.0, 104.0, -264.0, -46.0, .93, -8.0),
    };
    final typeN = _stage == _Stage.phone
        ? _phoneDigits.toDouble()
        : _stage == _Stage.otp
            ? _otpDigits.toDouble()
            : 0.0;
    final px = _stage == _Stage.phone ? 2.1 : 3.0;
    final rot = _stage == _Stage.phone ? 9.5 : 14.0;
    final road = _stage == _Stage.phone ? 4.6 : 7.0;
    return (
      base.$1 * _dir,
      base.$2 * _dir,
      (base.$3 + typeN * road) * _dir,
      base.$4 - typeN * rot,
      (base.$5 - typeN * px) * _dir,
      base.$6,
      base.$7,
    );
  }

  bool _ridingBack = false;

  void _go(_Stage stage) {
    if (_busy) return;
    setState(() {
      _ridingBack = stage.index < _stage.index;
      _stage = stage;
      _riding = !_reduced;
    });
    Timer(const Duration(milliseconds: 940), () {
      if (mounted) setState(() => _riding = false);
    });
    Timer(Duration(milliseconds: _reduced ? 30 : 380), () {
      if (!mounted) return;
      if (stage == _Stage.phone) _phoneFocus.requestFocus();
      if (stage == _Stage.otp) {
        final i = _slots.indexWhere((c) => c.text.isEmpty);
        _slotFocus[i < 0 ? 5 : i].requestFocus();
      }
    });
  }

  void _revPulse() {
    if (_reduced) return;
    setState(() => _rev = true);
    Timer(const Duration(milliseconds: 460), () {
      if (mounted) setState(() => _rev = false);
    });
  }

  void _buzz() => HapticFeedback.mediumImpact();

  void _doShake() {
    if (!_reduced) _shake.forward(from: 0);
    _buzz();
  }

  Future<void> _morphRun(Future<void> Function() after) async {
    // busy 640ms -> done check 520ms (preview morphRun).
    await Future<void>.delayed(Duration(milliseconds: _reduced ? 60 : 640));
    if (!mounted) return;
    setState(() => _btnDone = true);
    await Future<void>.delayed(Duration(milliseconds: _reduced ? 60 : 520));
    if (mounted) await after();
  }

  bool _btnBusy = false;
  bool _btnDone = false;

  Future<void> _sendCode() async {
    if (_btnBusy) return;
    final d = normalizeLibyaPhone(_phone.text);
    if (d.isEmpty) {
      setState(() => _phoneErr = tr('اكتب رقمك الليبي كامل.'));
      _doShake();
      _phoneFocus.requestFocus();
      return;
    }
    setState(() {
      _phoneErr = '';
      _btnBusy = true;
      _btnDone = false;
    });
    await _morphRun(() async {
      for (final c in _slots) {
        c.clear();
      }
      setState(() {
        _otpDigits = 0;
        _otpError = false;
        _otpSuccess = false;
        _btnBusy = false;
        _btnDone = false;
      });
      _go(_Stage.otp);
    });
  }

  String get _code => _slots.map((c) => c.text).join();

  void _otpChanged() {
    setState(() {
      _otpDigits = _code.length;
      _otpErr = '';
      _otpError = false;
    });
    _autoTimer?.cancel();
    if (_code.length == 6 && !_busy) {
      _autoTimer = Timer(Duration(milliseconds: _reduced ? 40 : 300), () {
        if (mounted && _stage == _Stage.otp && _code.length == 6) {
          _verify();
        }
      });
    }
  }

  Future<void> _verify() async {
    if (_busy || _btnBusy) return;
    if (_code.length != 6) {
      setState(() {
        _otpErr = tr('اكتب الرمز كامل.');
        _otpError = true;
      });
      _doShake();
      final i = _slots.indexWhere((c) => c.text.isEmpty);
      _slotFocus[i < 0 ? 5 : i].requestFocus();
      return;
    }
    setState(() {
      _busy = true;
      _btnBusy = true;
      _btnDone = false;
      _otpErr = '';
    });
    await _morphRun(() async {
      setState(() => _otpSuccess = true);
      await Future<void>.delayed(Duration(milliseconds: _reduced ? 40 : 380));
      if (!mounted) return;
      if (_reduced) {
        _finish();
        return;
      }
      await _away.forward();
      if (mounted) _finish();
    });
  }

  void _finish() => _signup ? widget.onSignupDone() : widget.onLoginDone();

  void _resend() {
    if (_busy) return;
    _revPulse();
    for (final c in _slots) {
      c.clear();
    }
    setState(() {
      _otpDigits = 0;
      _otpError = false;
      _otpSuccess = false;
    });
    _slotFocus[0].requestFocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(tr('تم، بعثنا رمز جديد لرقمك.'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontFamily: 'Thmanyah', fontSize: 13.5, height: 1.65)),
        backgroundColor: const Color(0xFF1C2531),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
            side: BorderSide(color: PandaColors.sky.withValues(alpha: .5))),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Final preview cascade: min(400, max(348, 42%)); short screens
    // (max-height 720) min(404, max(368, 52%)).
    final sheetH = size.height <= 720
        ? math.min(404.0, math.max(368.0, size.height * .52))
        : math.min(400.0, math.max(348.0, size.height * .42));
    // Back: visible button + iPhone edge swipe from the reading-start
    // edge following the language (right in Arabic, left in English)
    // + system back — all step phone->choice / otp->phone.
    return PopScope(
      canPop: _stage == _Stage.choice,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backStage();
      },
      child: Stack(children: [
        Scaffold(
          backgroundColor: const Color(0xFF050E16),
          body: Stack(
            children: [
              // Parallax layers + wheels + rider travel together over
              // 920ms, preview cubic-bezier(.3,.9,.25,1).
              TweenAnimationBuilder<
                  (double, double, double, double, double, double, double)>(
                tween: _OffsetsTween(end: _offsets),
                duration: Duration(milliseconds: _reduced ? 0 : 920),
                curve: const Cubic(.3, .9, .25, 1),
                builder: (context, o, _) => Column(
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(end: _away.value),
                            duration: const Duration(milliseconds: 16),
                            builder: (_, __, ___) => const SizedBox.shrink(),
                          ),
                          AnimatedBuilder(
                            animation: Listenable.merge([_away, _pulse]),
                            builder: (context, _) {
                              final a =
                                  Curves.easeInCubic.transform(_away.value);
                              return CustomPaint(
                                painter: _StreetPainter(
                                  farX: o.$1 + 44 * _dir * a,
                                  midX: o.$2 + 148 * _dir * a,
                                  roadX: o.$3 + 330 * _dir * a,
                                  glow: _reduced ? .5 : _pulse.value,
                                ),
                              );
                            },
                          ),
                          // Brand row.
                          PositionedDirectional(
                            top: MediaQuery.viewPaddingOf(context).top + 20,
                            start: 20,
                            end: 20,
                            child: AnimatedOpacity(
                              opacity: _away.value > 0 ? 0 : 1,
                              duration: const Duration(milliseconds: 400),
                              child: Row(
                                children: [
                                  const AtlasCourierIcon(
                                      size: 44, shadow: true),
                                  const SizedBox(width: 12),
                                  const Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('أطـــلـــس',
                                          style: TextStyle(
                                              fontFamily: 'Thmanyah',
                                              fontSize: 24,
                                              height: 1.55,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white)),
                                      Text('ATLAS',
                                          textDirection: TextDirection.ltr,
                                          style: TextStyle(
                                              fontFamily: 'Thmanyah',
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 4.4,
                                              color: PandaColors.sky)),
                                    ],
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0x8C051824),
                                      border: Border.all(
                                          color: PandaColors.sky
                                              .withValues(alpha: .45)),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(tr('تطبيق المندوب'),
                                        style: const TextStyle(
                                            fontFamily: 'Thmanyah',
                                            fontSize: 12,
                                            height: 1.65,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFD9F2FF))),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Scooter.
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: size.height <= 720 ? 8 : 14,
                            child: Center(
                              child: AnimatedBuilder(
                                animation: _away,
                                builder: (context, child) {
                                  final t = _away.value;
                                  // rideAway2 keyframes.
                                  double dx, dy, sc, rot, op;
                                  if (t == 0) {
                                    dx = 0;
                                    dy = 0;
                                    sc = 1;
                                    rot = 0;
                                    op =
                                        1; // stage offset animated by container below
                                  } else if (t < .14) {
                                    final k = t / .14;
                                    dx = o.$5 + 11 * _dir * k;
                                    dy = -8 + 3 * k;
                                    sc = o.$6;
                                    rot = .8 * _dir * k;
                                    op = 1;
                                  } else if (t < .38) {
                                    final k = (t - .14) / .24;
                                    dx = o.$5 + (11 - 129 * k) * _dir;
                                    dy = -5 - 13 * k;
                                    sc = o.$6 * (1 - .2 * k);
                                    rot = (.8 - 1.4 * k) * _dir;
                                    op = 1;
                                  } else if (t < .72) {
                                    final k = (t - .38) / .34;
                                    dx = o.$5 + (-118 - 120 * k) * _dir;
                                    dy = -18 - 26 * k;
                                    sc = o.$6 * (.8 - .28 * k);
                                    rot = (-.6 - .6 * k) * _dir;
                                    op = 1 - .08 * k;
                                  } else {
                                    final k = (t - .72) / .28;
                                    dx = o.$5 + (-238 - 110 * k) * _dir;
                                    dy = -44 - 28 * k;
                                    sc = o.$6 * (.52 - .22 * k);
                                    rot = (-1.2 - .4 * k) * _dir;
                                    op = .92 * (1 - k);
                                  }
                                  return Opacity(
                                    opacity: op.clamp(0, 1),
                                    child: Transform.translate(
                                      offset: Offset(dx, dy),
                                      child: Transform.rotate(
                                        angle: rot * math.pi / 180,
                                        child: Transform.scale(
                                            scale: sc, child: child),
                                      ),
                                    ),
                                  );
                                },
                                child: Transform.translate(
                                  offset: Offset(_away.value > 0 ? 0 : o.$5,
                                      _away.value > 0 ? 0 : o.$7),
                                  child: Transform.scale(
                                    scale: _away.value > 0 ? 1 : o.$6,
                                    child: Transform(
                                      alignment: Alignment.center,
                                      transform: Matrix4.diagonal3Values(
                                          _rtl ? 1 : -1, 1, 1),
                                      child: CustomPaint(
                                        size: Size(
                                            math.min(
                                                size.height <= 720 ? 262 : 308,
                                                size.width * .86),
                                            math.min(
                                                    size.height <= 720
                                                        ? 262
                                                        : 308,
                                                    size.width * .86) *
                                                220 /
                                                340),
                                        painter: _ScooterPainter(
                                          wheelDeg: o.$4 -
                                              760 *
                                                  Curves.easeIn
                                                      .transform(_away.value),
                                          rev: _rev,
                                          riding: _riding || _away.value > 0,
                                          ridingBack: _ridingBack,
                                          glow: _reduced ? .5 : _pulse.value,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Sheet.
                    AnimatedBuilder(
                      animation: _away,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(
                            0,
                            sheetH *
                                1.12 *
                                Curves.easeIn.transform(_away.value)),
                        child: Opacity(
                            opacity: 1 - .75 * _away.value, child: child),
                      ),
                      child: Container(
                        height: sheetH,
                        margin: const EdgeInsets.only(top: 0),
                        transform: Matrix4.translationValues(0, -20, 0),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF10161F), Color(0xFF0A0D11)],
                            stops: [0, .325],
                          ),
                          border: Border(
                              top: BorderSide(
                                  color: PandaColors.sky.withValues(alpha: .35),
                                  width: 1)),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(32)),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x80000000),
                                blurRadius: 40,
                                offset: Offset(0, -16))
                          ],
                        ),
                        padding: EdgeInsets.fromLTRB(24, 16, 24,
                            24 + MediaQuery.viewPaddingOf(context).bottom),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < 3; i++) ...[
                                  if (i > 0) const SizedBox(width: 8),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 450),
                                    curve: AtlasMotion.spring,
                                    width: i == _stage.index ? 24 : 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: i < _stage.index
                                          ? const Color(0xFF3DDC97)
                                          : i == _stage.index
                                              ? PandaColors.sky
                                              : Colors.white
                                                  .withValues(alpha: .18),
                                      borderRadius: BorderRadius.circular(999),
                                      boxShadow: i == _stage.index
                                          ? [
                                              BoxShadow(
                                                  color: PandaColors.sky
                                                      .withValues(alpha: .45),
                                                  blurRadius: 14,
                                                  offset: const Offset(0, 4))
                                            ]
                                          : null,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 20),
                            Expanded(child: _panel()),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Sky veil morph.
              AnimatedBuilder(
                animation: _away,
                builder: (context, _) {
                  final p = ((_away.value - .49) / .49).clamp(0.0, 1.0);
                  if (p == 0) return const SizedBox.shrink();
                  return Positioned.fill(
                    child: IgnorePointer(
                      child: ClipPath(
                        clipper: _CircleClipper(
                            center: Offset(size.width * (_rtl ? .22 : .78),
                                size.height * .36),
                            radius: size.longestSide *
                                1.35 *
                                const Cubic(.5, 0, .75, .4).transform(p)),
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: Alignment(-.56, -.28),
                              radius: 1.2,
                              colors: [
                                Color(0xFF8FD8F8),
                                Color(0xFF3FA9DC),
                                Color(0xFF0A6C8F),
                                Color(0xFF06222F)
                              ],
                              stops: [0, .34, .62, 1],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        if (_stage != _Stage.choice)
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: 24,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: (_) => _edgeDrag = 0,
              onHorizontalDragUpdate: (d) => _edgeDrag += d.delta.dx,
              onHorizontalDragEnd: (d) {
                final v = d.primaryVelocity ?? 0;
                // Arabic: from the right edge leftwards; English:
                // from the left edge rightwards.
                final passed = _rtl
                    ? (_edgeDrag < -56 || v < -420)
                    : (_edgeDrag > 56 || v > 420);
                if (passed) _backStage();
              },
            ),
          ),
      ]),
    );
  }

  double _edgeDrag = 0;

  void _backStage() {
    if (_busy || _btnBusy) return;
    switch (_stage) {
      case _Stage.otp:
        _go(_Stage.phone);
      case _Stage.phone:
        _go(_Stage.choice);
      case _Stage.choice:
        break;
    }
  }

  Widget _panel() {
    final child = switch (_stage) {
      _Stage.choice => _choicePanel(),
      _Stage.phone => _phonePanel(),
      _Stage.otp => _otpPanel(),
    };
    return AnimatedSwitcher(
      duration: Duration(milliseconds: _reduced ? 160 : 420),
      reverseDuration: const Duration(milliseconds: 200),
      switchInCurve: const Cubic(.3, 1.2, .4, 1),
      transitionBuilder: (c, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position:
              Tween<Offset>(begin: const Offset(0, .045), end: Offset.zero)
                  .animate(a),
          child: c,
        ),
      ),
      child: KeyedSubtree(key: ValueKey(_stage), child: child),
    );
  }

  TextStyle get _h2 => TextStyle(
      fontFamily: 'Thmanyah',
      fontSize: MediaQuery.sizeOf(context).height <= 720 ? 25 : 28,
      height: 1.55,
      fontWeight: FontWeight.w900,
      color: Colors.white);

  Widget _choicePanel() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('أهــلاً بيــك في أطـــلـــس للتوصيــل'), style: _h2),
          const Spacer(),
          _skyButton(
            label: tr('تسجيل الدخول'),
            icon: PhosphorIcons.user(),
            onTap: () {
              _revPulse();
              setState(() => _signup = false);
              _go(_Stage.phone);
            },
          ),
          const SizedBox(height: 12),
          _ghostButton(
            label: tr('إنشاء حساب جديد'),
            icon: PhosphorIcons.car(),
            onTap: () {
              _revPulse();
              setState(() => _signup = true);
              _go(_Stage.phone);
            },
          ),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(tr('حسابك واحد في أطـــلـــس برقم هاتفك.'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 13,
                    height: 1.75,
                    color: Color(0xFF9DB4C6))),
          ),
        ],
      );

  Widget _head(String title, VoidCallback back) => Row(
        children: [
          InkWell(
            onTap: back,
            customBorder: const CircleBorder(),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF1A222E),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: .07)),
              ),
              child: Icon(backArrowIcon(), size: 20, color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: _h2)),
        ],
      );

  Widget _phonePanel() {
    final d = normalizeLibyaPhone(_phone.text);
    final valid = d.isNotEmpty;
    final digits = _phoneDigits;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(tr('رقم هاتفك'), () => _go(_Stage.choice)),
        const SizedBox(height: 40),
        AnimatedBuilder(
          animation: _shake,
          builder: (context, child) => Transform.translate(
            offset: Offset(
                math.sin(_shake.value * math.pi * 5) * 7 * (1 - _shake.value),
                0),
            child: child,
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Text('+218',
                        style: TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF9DB4C6))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _phone,
                        focusNode: _phoneFocus,
                        keyboardType: TextInputType.phone,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        textDirection: TextDirection.ltr,
                        // Preview clamp(26px, 8.4vw, 33px), .05em.
                        style: TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: (MediaQuery.sizeOf(context).width * .084)
                                .clamp(26.0, 33.0),
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.65,
                            color: Colors.white,
                            fontFeatures: const [FontFeature.tabularFigures()]),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: '91 234 5678',
                          hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: .2),
                              fontWeight: FontWeight.w900),
                        ),
                        onChanged: (v) {
                          // Preview onPhoneInput: reformat grouped
                          // digits, caret stays after the same digit.
                          final caret = _phone.selection.baseOffset < 0
                              ? v.length
                              : _phone.selection.baseOffset;
                          final before = v
                              .substring(0, caret.clamp(0, v.length))
                              .replaceAll(RegExp(r'\D'), '')
                              .length;
                          final n = normalizeLibyaPhone(v);
                          final raw = v.replaceAll(RegExp(r'\D'), '');
                          final fmt = n.isNotEmpty
                              ? formatLibyaPhone(n)
                              : formatLibyaPhone(raw.length > 9
                                  ? raw.substring(raw.length - 9)
                                  : raw);
                          if (v != fmt) {
                            var pos = 0, seen = 0;
                            while (pos < fmt.length && seen < before) {
                              if (RegExp(r'\d').hasMatch(fmt[pos])) seen++;
                              pos++;
                            }
                            _phone.value = TextEditingValue(
                                text: fmt,
                                selection:
                                    TextSelection.collapsed(offset: pos));
                          }
                          setState(() {
                            _phoneDigits = normalizeLibyaPhone(fmt).isNotEmpty
                                ? 9
                                : fmt.replaceAll(' ', '').length;
                            _phoneErr = '';
                          });
                        },
                        onSubmitted: (_) => _sendCode(),
                      ),
                    ),
                    AnimatedScale(
                      scale: valid ? 1 : .4,
                      duration: const Duration(milliseconds: 340),
                      curve: AtlasMotion.spring,
                      child: AnimatedOpacity(
                        opacity: valid ? 1 : 0,
                        duration: const Duration(milliseconds: 220),
                        // Arabic check direction: mirrored glyph.
                        child: atlasMirrorCheck(Icon(
                            PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                            size: 22,
                            color: const Color(0xFF3DDC97))),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Stack(
                  children: [
                    Container(
                        height: 2,
                        decoration: BoxDecoration(
                            color: _phoneErr.isNotEmpty
                                ? const Color(0x73FF6B6B)
                                : Colors.white.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(999))),
                    FractionallySizedBox(
                      widthFactor: (digits / 9).clamp(0, 1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 380),
                        height: 2,
                        decoration: BoxDecoration(
                            color: _phoneErr.isNotEmpty
                                ? const Color(0xFFFF6B6B)
                                : valid
                                    ? const Color(0xFF3DDC97)
                                    : PandaColors.sky,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: [
                              BoxShadow(
                                  color: PandaColors.sky.withValues(alpha: .65),
                                  blurRadius: 12)
                            ]),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        _err(_phoneErr),
        const Spacer(),
        _morphButton(label: tr('ابعث الرمز'), ready: valid, onTap: _sendCode),
      ],
    );
  }

  Widget _err(String e) => SizedBox(
        height: 18,
        child: Text(e,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 13.5,
                height: 1.65,
                color: Color(0xFFFF9B9B))),
      );

  Widget _otpPanel() {
    final phone = formatLibyaPhone(normalizeLibyaPhone(_phone.text));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(tr('رمز التأكيد'), () => _go(_Stage.phone)),
        const SizedBox(height: 2),
        RichText(
          text: TextSpan(
            style: const TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 15,
                height: 1.75,
                color: Color(0xFFC9E6F5)),
            children: [
              TextSpan(text: '${tr('وصل لرقمك')} '),
              TextSpan(
                  text: '+218 $phone',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AnimatedBuilder(
          animation: _shake,
          builder: (context, child) => Transform.translate(
            offset: Offset(
                math.sin(_shake.value * math.pi * 5) * 7 * (1 - _shake.value),
                0),
            child: child,
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: LayoutBuilder(builder: (context, box) {
              final slotW = math.min(52.0, (box.maxWidth - 50 - 18) / 6);
              return Stack(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 6; i++) ...[
                        if (i == 3)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 14),
                            child: Text('–',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0x47FFFFFF))),
                          ),
                        if (i > 0) const SizedBox(width: 10),
                        SizedBox(width: slotW, child: _slot(i)),
                      ],
                    ],
                  ),
                  // Travelling focus line.
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 360),
                    curve: const Cubic(.34, 1.3, .4, 1),
                    left: (box.maxWidth - (slotW * 6 + 50 + 18)) / 2 +
                        _focusSlot * (slotW + 10) +
                        (_focusSlot >= 3 ? 18 : 0),
                    bottom: 0,
                    width: slotW,
                    height: 3,
                    child: Container(
                      decoration: BoxDecoration(
                          color: PandaColors.sky,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                                color: PandaColors.sky.withValues(alpha: .55),
                                blurRadius: 16,
                                offset: const Offset(0, 4))
                          ]),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
        _err(_otpErr),
        const Spacer(),
        _morphButton(
            label: tr('تأكيد'), ready: _code.length == 6, onTap: _verify),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _resend,
          style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(38),
              foregroundColor: const Color(0xFFC9E6F5)),
          child: Text(tr('ابعث من جديد'),
              style: const TextStyle(
                  fontFamily: 'Thmanyah',
                  fontSize: 15,
                  height: 1.6,
                  fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }

  Widget _slot(int i) {
    final filled = _slots[i].text.isNotEmpty;
    final focused = _focusSlot == i && _stage == _Stage.otp;
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              TextField(
                controller: _slots[i],
                focusNode: _slotFocus[i],
                keyboardType: TextInputType.number,
                autofillHints:
                    i == 0 ? const [AutofillHints.oneTimeCode] : null,
                textAlign: TextAlign.center,
                showCursor: filled,
                cursorColor: PandaColors.sky,
                style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 31,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    fontFeatures: [FontFeature.tabularFigures()]),
                decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(bottom: 12)),
                onTap: () => _otpSlots.handleTap(i),
                onChanged: (v) => _otpSlots.handleChanged(i, v),
              ),
              if (focused && !filled)
                Positioned(
                  top: 56 * .36 - 3.5,
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, _) {
                        final k = _reduced ? .5 : _pulse.value;
                        return Opacity(
                          opacity: .45 + .55 * k,
                          child: Transform.scale(
                            scale: .72 + .46 * k,
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                  color: PandaColors.sky,
                                  shape: BoxShape.circle),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
        AnimatedContainer(
          duration: Duration(milliseconds: 280 + i * 45),
          height: 2,
          decoration: BoxDecoration(
            color: _otpSuccess
                ? const Color(0xFF3DDC97)
                : _otpError
                    ? const Color(0xFFFF6B6B)
                    : filled
                        ? PandaColors.sky.withValues(alpha: .6)
                        : Colors.white.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ],
    );
  }

  Widget _skyButton(
      {required String label,
      required IconData icon,
      required VoidCallback onTap}) {
    return FilledButton.icon(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: PandaColors.sky,
        foregroundColor: const Color(0xFF052231),
        minimumSize: const Size.fromHeight(54),
        elevation: 6,
        shadowColor: PandaColors.sky.withValues(alpha: .24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      icon: Icon(icon, size: 21),
      label: Text(label,
          style: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 16,
              height: 1.6,
              fontWeight: FontWeight.w700)),
    );
  }

  Widget _ghostButton(
      {required String label,
      required IconData icon,
      required VoidCallback onTap}) {
    return FilledButton.icon(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        side: BorderSide(
            color: PandaColors.sky.withValues(alpha: .55), width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      icon: Icon(icon, size: 21),
      label: Text(label,
          style: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 16,
              height: 1.6,
              fontWeight: FontWeight.w700)),
    );
  }

  Widget _morphButton(
      {required String label,
      required bool ready,
      required VoidCallback onTap}) {
    final morphing = _btnBusy || _btnDone;
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: const Cubic(.34, 1.25, .4, 1),
        width: morphing ? 58 : MediaQuery.sizeOf(context).width,
        height: 54,
        child: FilledButton(
          onPressed: morphing ? null : onTap,
          style: FilledButton.styleFrom(
            backgroundColor:
                _btnDone ? const Color(0xFF3DDC97) : PandaColors.sky,
            foregroundColor:
                _btnDone ? const Color(0xFF05301F) : const Color(0xFF052231),
            disabledBackgroundColor:
                _btnDone ? const Color(0xFF3DDC97) : PandaColors.sky,
            disabledForegroundColor: const Color(0xFF052231),
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999)),
          ),
          child: AnimatedOpacity(
            opacity: !ready && !morphing ? .42 : 1,
            duration: const Duration(milliseconds: 300),
            child: _btnDone
                ? const AtlasCheckIcon(
                    size: 26, color: Color(0xFF05301F), bold: true)
                : _btnBusy
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Color(0xFF052231),
                            backgroundColor: Color(0x38052231)))
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(label,
                              style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 16,
                                  height: 1.6,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(width: 8),
                          Icon(forwardCaretIcon(), size: 19),
                        ],
                      ),
          ),
        ),
      ),
    );
  }
}

/// Component-wise tween for the parallax offsets record.
class _OffsetsTween
    extends Tween<(double, double, double, double, double, double, double)> {
  _OffsetsTween({super.end});
  @override
  (double, double, double, double, double, double, double) lerp(double t) {
    final a = begin!, b = end!;
    double m(double x, double y) => x + (y - x) * t;
    return (
      m(a.$1, b.$1),
      m(a.$2, b.$2),
      m(a.$3, b.$3),
      m(a.$4, b.$4),
      m(a.$5, b.$5),
      m(a.$6, b.$6),
      m(a.$7, b.$7)
    );
  }
}

class _CircleClipper extends CustomClipper<Path> {
  const _CircleClipper({required this.center, required this.radius});
  final Offset center;
  final double radius;
  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  @override
  bool shouldReclip(_CircleClipper old) =>
      old.radius != radius || old.center != center;
}

// ---------------------------------------------------------------------------
// Night street: skyline / shops / road, preview coordinates 400x460 slice.
// ---------------------------------------------------------------------------
class _StreetPainter extends CustomPainter {
  const _StreetPainter(
      {required this.farX,
      required this.midX,
      required this.roadX,
      this.glow = .5});
  final double farX, midX, roadX;

  /// 0..1 breathing phase: star twinkle + lamp glow (preview
  /// twinkle/lampGlow; frozen at .5 under reduced motion).
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.max(size.width / 400, size.height / 460);
    canvas.translate((size.width - 400 * s) / 2, size.height - 460 * s);
    canvas.scale(s);
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF04101B), Color(0xFF08304A), Color(0xFF0A4258)],
        stops: [0, .55, 1],
      ).createShader(const Rect.fromLTWH(0, 0, 400, 460));
    canvas.drawRect(const Rect.fromLTWH(-200, 0, 800, 460), sky);
    // Stars + moon + clouds.
    const stars = [
      [30, 36],
      [74, 20],
      [118, 48],
      [166, 26],
      [214, 42],
      [262, 18],
      [306, 46],
      [352, 28],
      [382, 60],
      [96, 72],
      [338, 80],
      [196, 68]
    ];
    for (var i = 0; i < stars.length; i++) {
      canvas.drawCircle(
          Offset(stars[i][0].toDouble(), stars[i][1].toDouble()),
          i % 3 == 0 ? 1.9 : 1.2,
          Paint()
            ..color = const Color(0xFFD9F2FF)
                .withValues(alpha: .2 + .6 * ((glow + i * .13) % 1)));
    }
    canvas.drawCircle(const Offset(338, 42), 15,
        Paint()..color = const Color(0xFFD9F2FF).withValues(alpha: .9));
    canvas.drawCircle(
        const Offset(347, 36), 12, Paint()..color = const Color(0xFF06263C));
    for (final c in [
      [88.0, 62.0, 44.0, 120.0, 54.0, 27.0, .10],
      [272.0, 92.0, 50.0, 308.0, 84.0, 28.0, .08]
    ]) {
      final paint = Paint()
        ..color = const Color(0xFFD9F2FF).withValues(alpha: c[6]);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(c[0], c[1]), width: c[2] * 2, height: 22),
          paint);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(c[3], c[4]), width: c[5] * 2, height: 18),
          paint);
    }
    _far(canvas, farX);
    _mid(canvas, midX);
    // Sidewalk + asphalt stay; markings travel.
    canvas.drawRect(const Rect.fromLTWH(-200, 392, 800, 16),
        Paint()..color = const Color(0xFF0C1C2A));
    canvas.drawRect(const Rect.fromLTWH(-200, 406, 800, 5),
        Paint()..color = const Color(0xFF17384E));
    canvas.drawRect(
        const Rect.fromLTWH(-200, 411, 800, 49),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A141D), Color(0xFF04080D)],
          ).createShader(const Rect.fromLTWH(0, 411, 400, 49)));
    canvas.save();
    canvas.translate(roadX, 0);
    // Sidewalk tiles travel with the road layer.
    for (var i = 0; i < 16; i++) {
      canvas.drawLine(
          Offset(-220 + i * 56, 394),
          Offset(-220 + i * 56, 408),
          Paint()
            ..color = Colors.white.withValues(alpha: .07)
            ..strokeWidth = 2);
    }
    for (var i = 0; i < 11; i++) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(-220 + i * 84, 436, 44, 6),
              const Radius.circular(3)),
          Paint()..color = const Color(0xFFD9F2FF).withValues(alpha: .3));
    }
    for (final x in [-96.0, 132.0, 360.0, 588.0]) {
      _lamp(canvas, x);
    }
    canvas.restore();
    // Vignette (preview .entry-scene::before) + bottom fade.
    canvas.drawRect(
        const Rect.fromLTWH(-200, 0, 800, 460),
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0, -.4),
            radius: 1.15,
            colors: [
              Colors.transparent,
              const Color(0xFF02080D).withValues(alpha: .5)
            ],
            stops: const [.55, 1],
          ).createShader(const Rect.fromLTWH(0, 0, 400, 460)));
    canvas.drawRect(
        const Rect.fromLTWH(-200, 396, 800, 64),
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xD9050E16)])
              .createShader(const Rect.fromLTWH(0, 396, 400, 64)));
  }

  void _lamp(Canvas canvas, double x) {
    final p = Paint()
      ..color = const Color(0xFF05131E)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x, 408), Offset(x, 272), p);
    canvas.drawPath(
        Path()
          ..moveTo(x, 272)
          ..quadraticBezierTo(x + 14, 262, x + 32, 266),
        p..strokeWidth = 5);
    canvas.drawCircle(
        Offset(x + 34, 270),
        26,
        Paint()
          ..color =
              const Color(0xFFFFC98A).withValues(alpha: .11 + .09 * glow));
    canvas.drawCircle(
        Offset(x + 34, 270), 7.5, Paint()..color = const Color(0xFFFFE3B8));
    canvas.drawCircle(
        Offset(x + 34, 270), 3.6, Paint()..color = const Color(0xFFFFC98A));
    canvas.drawOval(
        Rect.fromCenter(center: Offset(x + 34, 442), width: 60, height: 10),
        Paint()..color = const Color(0xFFFFC98A).withValues(alpha: .1));
  }

  void _far(Canvas canvas, double dx) {
    canvas.save();
    canvas.translate(dx, 0);
    final fill = Paint()..color = const Color(0xFF071A29);
    const buildings = [
      [-190, 196, 72],
      [-104, 158, 62],
      [-28, 212, 76],
      [62, 172, 58],
      [134, 222, 70],
      [218, 186, 56],
      [352, 168, 64],
      [430, 206, 72],
      [516, 178, 60]
    ];
    for (final b in buildings) {
      canvas.drawRect(
          Rect.fromLTWH(b[0].toDouble(), b[1].toDouble(), b[2].toDouble(),
              392 - b[1].toDouble()),
          fill);
    }
    // Minaret.
    canvas.drawRect(const Rect.fromLTWH(306, 196, 20, 196), fill);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(300, 188, 32, 10), const Radius.circular(3)),
        fill);
    canvas.drawPath(
        Path()
          ..moveTo(316, 128)
          ..lineTo(327, 188)
          ..lineTo(305, 188)
          ..close(),
        fill);
    canvas.drawCircle(const Offset(316, 122), 4, fill);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(311, 222, 10, 16), const Radius.circular(5)),
        Paint()..color = const Color(0xFFFFC98A).withValues(alpha: .8));
    // Lit windows.
    void wins(double x0, double y0, int cols, int rows) {
      for (var r = 0; r < rows; r++) {
        for (var c = 0; c < cols; c++) {
          final k = (r * 11 + c * 7 + x0.toInt()) % 9;
          if (k < 3) {
            canvas.drawRRect(
                RRect.fromRectAndRadius(
                    Rect.fromLTWH(x0 + c * 17, y0 + r * 27, 8, 11),
                    const Radius.circular(1.5)),
                Paint()
                  ..color = k == 0
                      ? const Color(0xFFFFC98A).withValues(alpha: .75)
                      : const Color(0xFF8FD8F8).withValues(alpha: .6));
          }
        }
      }
    }

    wins(-176, 216, 3, 6);
    wins(-90, 180, 3, 7);
    wins(-12, 232, 3, 5);
    wins(74, 192, 2, 7);
    wins(148, 242, 3, 5);
    wins(230, 206, 2, 6);
    wins(366, 188, 3, 7);
    wins(444, 226, 3, 5);
    wins(528, 198, 2, 6);
    canvas.restore();
  }

  void _mid(Canvas canvas, double dx) {
    canvas.save();
    canvas.translate(dx, 0);
    for (var i = 0; i < 6; i++) {
      _shop(canvas, -172 + i * 124.0, i);
    }
    _palm(canvas, 66, 128);
    _palm(canvas, 356, 142);
    canvas.restore();
  }

  void _palm(Canvas canvas, double x, double h) {
    final p = Paint()
      ..color = const Color(0xFF05131E)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7;
    canvas.drawPath(
        Path()
          ..moveTo(x, 392)
          ..cubicTo(x + 1, 346, x + 4, 392 - h + 44, x + 12, 392 - h),
        p);
    p.strokeWidth = 5;
    final top = Offset(x + 12, 392 - h);
    for (final e in [
      Offset(top.dx - 46, top.dy + 16),
      Offset(top.dx - 31, top.dy - 37),
      Offset(top.dx + 26, top.dy - 40),
      Offset(top.dx + 44, top.dy + 18),
      Offset(top.dx + 43, top.dy + 1),
    ]) {
      canvas.drawPath(
          Path()
            ..moveTo(top.dx, top.dy)
            ..quadraticBezierTo(
                (top.dx + e.dx) / 2, math.min(top.dy, e.dy) - 14, e.dx, e.dy),
          p);
    }
  }

  void _shop(Canvas canvas, double x, int kind) {
    const walls = [Color(0xFF0D2436), Color(0xFF102A3D), Color(0xFF0B1F30)];
    canvas.drawRect(
        Rect.fromLTWH(x, 238, 124, 154), Paint()..color = walls[kind % 3]);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 2, 230, 128, 10), const Radius.circular(4)),
        Paint()..color = const Color(0xFF081826));
    if (kind % 2 == 1) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 84, 214, 26, 17), const Radius.circular(3)),
          Paint()..color = const Color(0xFF081826));
      final vent = Paint()
        ..color = const Color(0xFF8FD8F8).withValues(alpha: .35)
        ..strokeWidth = 2;
      canvas.drawLine(Offset(x + 89, 219), Offset(x + 105, 219), vent);
      canvas.drawLine(Offset(x + 89, 224), Offset(x + 105, 224), vent);
    }
    // Sign band + icon.
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 14, 246, 96, 30), const Radius.circular(15)),
        Paint()..color = const Color(0xFF081826));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 14, 246, 96, 30), const Radius.circular(15)),
        Paint()
          ..color = PandaColors.sky.withValues(alpha: .5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4);
    final cx = x + 62;
    if (kind % 3 == 0) {
      canvas.drawPath(
          Path()
            ..moveTo(cx - 8, 254)
            ..lineTo(cx + 8, 254)
            ..lineTo(cx + 6, 268)
            ..lineTo(cx - 6, 268)
            ..close(),
          Paint()..color = PandaColors.sky);
      canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, 254), radius: 5),
          math.pi,
          math.pi,
          false,
          Paint()
            ..color = PandaColors.sky
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4);
    } else if (kind % 3 == 1) {
      canvas.drawPath(
          Path()
            ..moveTo(cx, 270)
            ..cubicTo(cx - 8, 262, cx - 9, 256, cx - 5, 252)
            ..arcToPoint(Offset(cx + 5, 252), radius: const Radius.circular(6))
            ..cubicTo(cx + 9, 256, cx + 8, 262, cx, 270),
          Paint()..color = PandaColors.sky);
      canvas.drawCircle(
          Offset(cx, 258), 2.7, Paint()..color = const Color(0xFF0B1D2B));
    } else {
      final p = Paint()
        ..color = PandaColors.sky
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(
          Path()
            ..moveTo(cx, 250)
            ..lineTo(cx + 9, 255)
            ..lineTo(cx + 9, 264)
            ..lineTo(cx, 269)
            ..lineTo(cx - 9, 264)
            ..lineTo(cx - 9, 255)
            ..close()
            ..moveTo(cx - 9, 255)
            ..lineTo(cx, 260)
            ..lineTo(cx + 9, 255)
            ..moveTo(cx, 260)
            ..lineTo(cx, 269),
          p);
    }
    // Striped awning.
    for (var k = 0; k < 6; k++) {
      final ax = x + 10 + k * 17.4;
      canvas.drawPath(
          Path()
            ..moveTo(ax, 284)
            ..lineTo(ax + 17.4, 284)
            ..lineTo(ax + 21.4, 304)
            ..lineTo(ax - 3, 304)
            ..close(),
          Paint()
            ..color =
                k % 2 == 1 ? const Color(0xFFDCEFF9) : const Color(0xFF2E8FBE));
    }
    canvas.drawLine(
        Offset(x + 7, 304),
        Offset(x + 117, 304),
        Paint()
          ..color = const Color(0xFF04141E).withValues(alpha: .6)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round);
    // Warm arched window.
    final win = Path()
      ..moveTo(x + 16, 392)
      ..lineTo(x + 16, 340)
      ..arcToPoint(Offset(x + 70, 340), radius: const Radius.circular(27))
      ..lineTo(x + 70, 392)
      ..close();
    canvas.drawPath(
        win,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x9EFFD9A0), Color(0x4DB96A2B)],
          ).createShader(Rect.fromLTWH(x + 16, 313, 54, 79)));
    canvas.drawPath(
        win,
        Paint()
          ..color = const Color(0xFFD9F2FF).withValues(alpha: .4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    final mull = Paint()
      ..color = const Color(0xFF081826).withValues(alpha: .55)
      ..strokeWidth = 2.4;
    canvas.drawLine(Offset(x + 43, 316), Offset(x + 43, 392), mull);
    canvas.drawLine(Offset(x + 17, 354), Offset(x + 69, 354), mull);
    canvas.drawRect(Rect.fromLTWH(x + 22, 366, 42, 6),
        Paint()..color = const Color(0xFF081826).withValues(alpha: .5));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 27, 348, 11, 18), const Radius.circular(2)),
        Paint()..color = const Color(0xFF081826).withValues(alpha: .45));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 48, 342, 12, 24), const Radius.circular(2)),
        Paint()..color = const Color(0xFF081826).withValues(alpha: .4));
    // Arched door.
    final door = Path()
      ..moveTo(x + 84, 392)
      ..lineTo(x + 84, 334)
      ..arcToPoint(Offset(x + 114, 334), radius: const Radius.circular(15))
      ..lineTo(x + 114, 392)
      ..close();
    canvas.drawPath(door, Paint()..color = const Color(0xFF07141F));
    final doorInner = Path()
      ..moveTo(x + 89, 392)
      ..lineTo(x + 89, 340)
      ..arcToPoint(Offset(x + 109, 340), radius: const Radius.circular(10))
      ..lineTo(x + 109, 392)
      ..close();
    canvas.drawPath(doorInner,
        Paint()..color = const Color(0xFF8FD8F8).withValues(alpha: .16));
    canvas.drawCircle(
        Offset(x + 106, 362), 2.4, Paint()..color = PandaColors.sky);
  }

  @override
  bool shouldRepaint(_StreetPainter old) =>
      old.farX != farX ||
      old.midX != midX ||
      old.roadX != roadX ||
      old.glow != glow;
}

// ---------------------------------------------------------------------------
// Scooter + rider, preview coordinates 340x220, facing reading-forward
// (drawn facing left; mirrored in LTR by the parent transform).
// ---------------------------------------------------------------------------
class _ScooterPainter extends CustomPainter {
  const _ScooterPainter(
      {required this.wheelDeg,
      required this.rev,
      required this.riding,
      this.ridingBack = false,
      this.glow = .5});
  final double wheelDeg;
  final bool rev;
  final bool riding;
  final bool ridingBack;
  final double glow;

  Paint _fill(Color c) => Paint()..color = c;
  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _wheel(Canvas canvas, double cx) {
    canvas.drawCircle(Offset(cx, 178), 30, _fill(const Color(0xFF0A0F14)));
    canvas.drawCircle(Offset(cx, 178), 30, _stroke(const Color(0xFF22303E), 3));
    canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, 178), radius: 30),
        math.pi * 1.08,
        math.pi * .42,
        false,
        _stroke(Colors.white.withValues(alpha: .16), 3));
    canvas.drawCircle(
        Offset(cx, 178), 18.5, _stroke(const Color(0xFF3A4A58), 4));
    final a0 = wheelDeg * math.pi / 180;
    for (var i = 0; i < 5; i++) {
      final a = a0 + i * math.pi * 2 / 5;
      canvas.drawLine(
          Offset(cx, 178),
          Offset(cx + math.cos(a) * 16.5, 178 + math.sin(a) * 16.5),
          _stroke(const Color(0xFF9DB4C6), 3.4));
    }
    canvas.drawCircle(Offset(cx, 178), 5, _fill(PandaColors.sky));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 340, size.height / 220);
    if (rev || riding) {
      canvas.translate(0, rev ? 2.5 : 0);
      canvas.rotate((rev
              ? .7
              : ridingBack
                  ? -.85
                  : .55) *
          math.pi /
          180);
    }
    // Beam + shadows.
    canvas.drawPath(
        Path()
          ..moveTo(94, 99)
          ..lineTo(2, 122)
          ..lineTo(2, 168)
          ..lineTo(96, 125)
          ..close(),
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0x00FFF0CD), Color(0x8CFFF0CD)],
          ).createShader(const Rect.fromLTWH(2, 99, 94, 69)));
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(172, 207), width: 240, height: 16),
        _fill(Colors.black.withValues(alpha: .5)));
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(66, 205), width: 96, height: 10),
        _fill(const Color(0xFF8FD8F8).withValues(alpha: .16)));
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(290, 205), width: 52, height: 8),
        _fill(const Color(0xFFFF5A5A).withValues(alpha: .14)));
    if (riding) {
      for (final s in [
        [296.0, 40.0, 30.0],
        [304.0, 134.0, 26.0],
        [298.0, 160.0, 30.0]
      ]) {
        canvas.drawLine(Offset(s[0], s[1]), Offset(s[0] + s[2], s[1]),
            _stroke(const Color(0xFF8FD8F8).withValues(alpha: .65), 3));
      }
    }
    // Far limbs.
    canvas.drawPath(
        Path()
          ..moveTo(178, 72)
          ..lineTo(150, 98)
          ..lineTo(108, 88),
        _stroke(const Color(0xFF06283A), 13));
    canvas.drawPath(
        Path()
          ..moveTo(212, 110)
          ..lineTo(170, 134)
          ..lineTo(180, 166),
        _stroke(const Color(0xFF0B141D), 15));
    _wheel(canvas, 80);
    _wheel(canvas, 264);
    canvas.drawLine(const Offset(108, 88), const Offset(82, 176),
        _stroke(const Color(0xFF22303E), 7));
    canvas.drawLine(const Offset(196, 166), const Offset(262, 176),
        _stroke(const Color(0xFF16222E), 10));
    canvas.drawCircle(
        const Offset(202, 170), 13, _fill(const Color(0xFF1A2836)));
    canvas.drawCircle(
        const Offset(202, 170), 13, _stroke(const Color(0xFF2E4256), 2.5));
    canvas.drawArc(const Rect.fromLTWH(46, 140, 68, 56), math.pi * .95,
        math.pi * .85, false, _stroke(const Color(0xFF1E7FA8), 9));
    canvas.drawArc(const Rect.fromLTWH(230, 140, 68, 56), math.pi * .95,
        math.pi * .85, false, _stroke(const Color(0xFF0E5A7A), 9));
    // Exhaust pipe + muffler + tip.
    canvas.drawPath(
        Path()
          ..moveTo(208, 186)
          ..cubicTo(230, 191, 252, 191, 274, 185),
        _stroke(const Color(0xFF54687A), 8));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(246, 177, 40, 16), const Radius.circular(8)),
        _fill(const Color(0xFF2A3A4A)));
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(288, 185), width: 8, height: 12),
        _fill(const Color(0xFF0B141D)));
    if (rev || riding) {
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(Offset(296 + i * 4.0, 185 - i.toDouble()),
            4 + i * 1.5, _fill(const Color(0xFFD9F2FF).withValues(alpha: .3)));
      }
    }
    // Delivery box on rack.
    canvas.drawLine(const Offset(250, 120), const Offset(284, 146),
        _stroke(const Color(0xFF16222E), 6));
    canvas.drawLine(const Offset(282, 120), const Offset(276, 148),
        _stroke(const Color(0xFF16222E), 6));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(254, 54, 68, 64), const Radius.circular(10)),
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF8FD8F8), Color(0xFF3FA9DC)])
              .createShader(const Rect.fromLTWH(254, 54, 68, 64)));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(254, 54, 68, 14), const Radius.circular(7)),
        _fill(PandaColors.deep));
    canvas.drawRect(const Rect.fromLTWH(306, 68, 16, 50),
        _fill(const Color(0xFF04202E).withValues(alpha: .16)));
    canvas.drawRect(const Rect.fromLTWH(254, 104, 68, 6),
        _fill(const Color(0xFFEAF7FE).withValues(alpha: .85)));
    canvas.drawPath(
        Path()
          ..moveTo(268, 92)
          ..lineTo(282, 92)
          ..lineTo(290, 82)
          ..lineTo(306, 82),
        _stroke(const Color(0xFF06222F), 4.5));
    canvas.drawCircle(
        const Offset(268, 92), 3.6, _fill(const Color(0xFF06222F)));
    canvas.drawCircle(
        const Offset(306, 82), 3.6, _fill(const Color(0xFF06222F)));
    // Body.
    canvas.drawPath(
        Path()
          ..moveTo(176, 132)
          ..cubicTo(210, 118, 252, 118, 288, 132)
          ..cubicTo(300, 137, 302, 150, 294, 158)
          ..cubicTo(262, 168, 214, 168, 188, 160)
          ..cubicTo(172, 155, 166, 140, 176, 132)
          ..close(),
        Paint()
          ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF7BD0F5),
                Color(0xFF1E7FA8),
                Color(0xFF0A5A7A)
              ],
              stops: [
                0,
                .55,
                1
              ]).createShader(const Rect.fromLTWH(166, 118, 136, 50)));
    canvas.drawPath(
        Path()
          ..moveTo(192, 142)
          ..cubicTo(222, 134, 256, 134, 284, 142),
        _stroke(const Color(0xFFEAF7FE).withValues(alpha: .5), 3));
    canvas.drawLine(const Offset(264, 122), const Offset(284, 150),
        _stroke(const Color(0xFF101A24), 6));
    canvas.drawLine(const Offset(292, 122), const Offset(288, 152),
        _stroke(const Color(0xFF101A24), 6));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(248, 115, 76, 7), const Radius.circular(3.5)),
        _fill(const Color(0xFF101A24)));
    canvas.drawPath(
        Path()
          ..moveTo(112, 166)
          ..lineTo(196, 166)
          ..lineTo(206, 150)
          ..lineTo(150, 150)
          ..cubicTo(130, 152, 116, 158, 112, 166)
          ..close(),
        _fill(const Color(0xFF0A4A66)));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(126, 160, 62, 7), const Radius.circular(3.5)),
        _fill(const Color(0xFF0B141D)));
    canvas.drawPath(
        Path()
          ..moveTo(172, 118)
          ..cubicTo(196, 108, 232, 107, 254, 114)
          ..cubicTo(258, 121, 252, 127, 240, 128)
          ..lineTo(184, 128)
          ..cubicTo(172, 128, 166, 122, 172, 118)
          ..close(),
        _fill(const Color(0xFF0B141D)));
    canvas.drawPath(
        Path()
          ..moveTo(182, 119)
          ..cubicTo(202, 113, 228, 112, 246, 116),
        _stroke(const Color(0xFF8FD8F8).withValues(alpha: .4), 2.4));
    // Leg shield + headlight.
    canvas.drawPath(
        Path()
          ..moveTo(104, 84)
          ..cubicTo(92, 104, 88, 134, 94, 162)
          ..cubicTo(96, 172, 106, 176, 116, 172)
          ..cubicTo(126, 168, 128, 156, 126, 138)
          ..cubicTo(124, 116, 120, 96, 114, 84)
          ..cubicTo(111, 78, 107, 78, 104, 84)
          ..close(),
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF7BD0F5), Color(0xFF0A5A7A)])
              .createShader(const Rect.fromLTWH(88, 78, 40, 98)));
    canvas.drawPath(
        Path()
          ..moveTo(112, 92)
          ..cubicTo(118, 110, 121, 134, 120, 158),
        _stroke(const Color(0xFFEAF7FE).withValues(alpha: .55), 3));
    canvas.drawCircle(const Offset(94, 108), 17,
        _fill(const Color(0xFFFFE6AA).withValues(alpha: .24 + .11 * glow)));
    canvas.save();
    canvas.translate(96, 108);
    canvas.rotate(12 * math.pi / 180);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 14, height: 21),
        _fill(const Color(0xFFFFF3D6)));
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 14, height: 21),
        _stroke(PandaColors.deep, 2.5));
    canvas.restore();
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(292, 133, 10, 7), const Radius.circular(3)),
        _fill(const Color(0xFFFF5A5A)));
    // Handlebar + mirror.
    canvas.drawLine(const Offset(110, 86), const Offset(100, 72),
        _stroke(const Color(0xFF16222E), 7));
    canvas.drawLine(const Offset(84, 70), const Offset(118, 70),
        _stroke(const Color(0xFF16222E), 6));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(82, 65, 19, 9.5), const Radius.circular(4.75)),
        _fill(const Color(0xFF0B141D)));
    canvas.drawPath(
        Path()
          ..moveTo(112, 70)
          ..cubicTo(116, 58, 120, 50, 128, 44),
        _stroke(const Color(0xFF16222E), 4));
    canvas.save();
    canvas.translate(134, 42);
    canvas.rotate(-18 * math.pi / 180);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 22, height: 14),
        _fill(const Color(0xFFBFE9FB)));
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 22, height: 14),
        _stroke(const Color(0xFF16222E), 3));
    canvas.restore();
    // Rider leg / torso / arm.
    final leg = Path()
      ..moveTo(204, 110)
      ..lineTo(160, 130)
      ..lineTo(170, 164);
    canvas.drawPath(leg, _stroke(const Color(0xFF0A141F), 21));
    canvas.drawPath(leg, _stroke(const Color(0xFF2A3F54), 16));
    canvas.drawLine(const Offset(198, 104), const Offset(163, 123),
        _stroke(const Color(0xFF8FD8F8).withValues(alpha: .55), 4));
    canvas.drawPath(
        Path()
          ..moveTo(154, 164)
          ..lineTo(184, 164)
          ..quadraticBezierTo(196, 164, 196, 173)
          ..lineTo(154, 173)
          ..quadraticBezierTo(150, 164, 154, 164),
        _fill(const Color(0xFFEAF7FE)));
    canvas.drawLine(const Offset(152, 173), const Offset(196, 173),
        _stroke(PandaColors.sky, 3.4));
    canvas.drawPath(
        Path()
          ..moveTo(196, 116)
          ..cubicTo(186, 92, 176, 72, 162, 60)
          ..cubicTo(152, 52, 138, 56, 136, 68)
          ..cubicTo(134, 84, 146, 104, 160, 118)
          ..cubicTo(172, 128, 190, 128, 196, 116)
          ..close(),
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF17779E), Color(0xFF08344A)])
              .createShader(const Rect.fromLTWH(134, 52, 64, 76)));
    canvas.drawLine(const Offset(150, 84), const Offset(190, 100),
        _stroke(const Color(0xFFEAF7FE).withValues(alpha: .95), 4.5));
    final arm = Path()
      ..moveTo(156, 68)
      ..lineTo(132, 94)
      ..lineTo(94, 71);
    canvas.drawPath(arm, _stroke(const Color(0xFF06283A), 19));
    canvas.drawPath(arm, _stroke(const Color(0xFF2E8FBE), 14));
    canvas.drawLine(const Offset(140, 86), const Offset(104, 70),
        _stroke(const Color(0xFFEAF7FE).withValues(alpha: .7), 3.4));
    canvas.drawCircle(const Offset(92, 70), 8, _fill(const Color(0xFF0B141D)));
    // Full-face helmet.
    canvas.drawPath(
        Path()
          ..moveTo(138, 60)
          ..lineTo(162, 60)
          ..lineTo(166, 72)
          ..lineTo(136, 72)
          ..close(),
        _fill(const Color(0xFF08344A)));
    canvas.drawPath(
        Path()
          ..moveTo(122, 48)
          ..arcToPoint(const Offset(170, 42), radius: const Radius.circular(24))
          ..lineTo(172, 52)
          ..quadraticBezierTo(172, 61, 162, 61)
          ..lineTo(128, 61)
          ..quadraticBezierTo(119, 61, 122, 48)
          ..close(),
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF2E3D4D), Color(0xFF0D141C)])
              .createShader(const Rect.fromLTWH(119, 18, 53, 44)));
    canvas.drawArc(const Rect.fromLTWH(122, 18, 48, 48), math.pi * 1.05,
        math.pi * .75, false, _stroke(PandaColors.sky, 5));
    canvas.drawPath(
        Path()
          ..moveTo(122, 40)
          ..quadraticBezierTo(139, 33, 156, 38)
          ..lineTo(154, 52)
          ..quadraticBezierTo(139, 56, 123, 48)
          ..close(),
        Paint()
          ..shader = const LinearGradient(
                  colors: [Color(0xFFBFE9FB), Color(0xFF1B4A63)])
              .createShader(const Rect.fromLTWH(122, 33, 34, 23)));
    canvas.drawPath(
        Path()
          ..moveTo(122, 52)
          ..lineTo(152, 52)
          ..lineTo(150, 62)
          ..lineTo(126, 62)
          ..quadraticBezierTo(119, 62, 122, 52),
        _fill(const Color(0xFF16222E)));
    canvas.drawCircle(
        const Offset(132, 57), 1.8, _fill(const Color(0xFF3A4A58)));
    canvas.drawCircle(
        const Offset(140, 57), 1.8, _fill(const Color(0xFF3A4A58)));
  }

  @override
  bool shouldRepaint(_ScooterPainter old) =>
      old.wheelDeg != wheelDeg ||
      old.rev != rev ||
      old.riding != riding ||
      old.ridingBack != ridingBack ||
      old.glow != glow;
}
