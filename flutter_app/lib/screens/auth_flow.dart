import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../l10n.dart';
import '../theme/panda_theme.dart';
import '../widgets/otp_slots.dart';

/// ATLAS entry flow (approved preview, element-for-element):
/// splash bag opening -> login/signup choice -> phone OTP -> home.
/// No guest, no start-shopping gate. Every entry action is ONE TAP —
/// hold-to-confirm is only for important/dangerous actions elsewhere.
/// Demo only: code 123456, no real SMS, no real account.
/// TODO(codex): wire Supabase Auth phone OTP; server checks
/// membership/permissions on every operation (Agent.md).

/// Approved أطـــلـــس wordmark (preview assets/atlas-logo-reverse.svg,
/// rasterised to PNG at 4x — white letters, sky hamza; never redrawn
/// with a font, never mirrored). [height] is the preview CSS height:
/// 62 on splash/choice, 46 in the auth hero brand row.
class AtlasWordmark extends StatelessWidget {
  const AtlasWordmark({super.key, this.height = 46, this.color = Colors.white});
  final double height;
  final Color color;
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'أطـــلـــس',
        child: ExcludeSemantics(
          child: SizedBox(
            // Reserved width prevents end clipping / sideways jump.
            width: height * 3.7,
            height: height,
            child: Stack(clipBehavior: Clip.none, children: [
              PositionedDirectional(
                  start: 0,
                  top: height * .08,
                  child: Text('اطـــلـــس',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: height * .72,
                          height: 1.35,
                          fontWeight: FontWeight.w900,
                          color: color))),
              PositionedDirectional(
                  start: 1,
                  top: 0,
                  child: Text('ء',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: height * .34,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          color: color))),
            ]),
          ),
        ),
      );
}

/// Preview .lat: 12px w800, letter-spacing 7, sky, margin-top 5,
/// padding-inline-start 7 so the spaced letters sit optically centred.
class AtlasLatin extends StatelessWidget {
  const AtlasLatin({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsetsDirectional.only(top: 5, start: 7),
      child: Text(
        'ATLAS',
        textDirection: TextDirection.ltr,
        style: TextStyle(
          fontFamily: 'Thmanyah',
          fontSize: 12,
          height: 1.55,
          fontWeight: FontWeight.w800,
          letterSpacing: 7,
          color: PandaColors.sky,
        ),
      ),
    );
  }
}

/// Approved shopping-bag app icon. Preview: 92px, radius 27,
/// shadow 0 20 44 rgba(0,0,0,.45), ring 0 0 0 1px rgba(99,198,241,.4).
/// Radius/shadow scale with [size] (60px r18 in the auth hero).
class AtlasBagIcon extends StatelessWidget {
  const AtlasBagIcon({super.key, this.size = 92});
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = size * 27 / 92;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border:
            Border.all(color: PandaColors.sky.withValues(alpha: 0.4), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 44 * size / 92,
            offset: Offset(0, 20 * size / 92),
          ),
        ],
        image: const DecorationImage(
          image: AssetImage('assets/images/atlas-app-icon-bag.png'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

/// Preview splash/welcome background:
/// radial-gradient(130% 62% at 50% -6%, rgba(99,198,241,.26), transparent 56%),
/// linear-gradient(165deg, #0A6C8F 0%, #07384C 46%, #0C0E12 80%).
class AtlasEntryBackground extends StatelessWidget {
  const AtlasEntryBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-0.27, -1),
              end: Alignment(0.27, 1),
              colors: [PandaColors.deep, Color(0xFF07384C), PandaColors.ink],
              stops: [0, 0.46, 0.80],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -1.12),
              radius: 1.05,
              colors: [Color(0x4263C6F1), Color(0x0063C6F1)],
              stops: [0, 0.56],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Rise-in exactly as preview .welcome.in (riseIn .45s ease, staggered
/// delays 40/110/190/260ms). Reduced motion: short fade only.
class _RiseIn extends StatefulWidget {
  const _RiseIn({required this.delayMs, required this.child});
  final int delayMs;
  final Widget child;

  @override
  State<_RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<_RiseIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
      return;
    }
    _timer = Timer(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _c, curve: AtlasMotion.ease);
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) => Opacity(
        opacity: curved.value,
        // riseIn: translateY(12px) -> none.
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - curved.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Login/signup choice (preview .welcome). The brand block sits at
/// top:84 exactly where the splash leaves it — no jump between them.
class AuthChoiceScreen extends StatelessWidget {
  const AuthChoiceScreen({super.key, required this.onDone});
  final VoidCallback onDone;

  void _open(BuildContext context, bool signup) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) =>
          AuthScreen(signup: signup, entryFlow: true, onDone: onDone),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final bottomSafe = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      body: AtlasEntryBackground(
        child: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                // Preview .welcome rebalanced after removing entry texts:
                // actions margin-top:auto.
                padding: EdgeInsets.fromLTRB(26, 104, 26, 48 + bottomSafe),
                child: Column(
                  children: [
                    const AtlasBagIcon(size: 92),
                    const SizedBox(height: 16),
                    const AtlasWordmark(height: 46),
                    const AtlasLatin(),
                    const SizedBox(height: 24),
                    _RiseIn(
                      delayMs: 40,
                      child: Text(
                        tr('أهلاً بيـك فـي أطـــلـــس'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          color: Colors.white,
                          fontSize: 28,
                          height: 1.55,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const Spacer(),
                    _RiseIn(
                      delayMs: 190,
                      child: Column(
                        children: [
                          // .wlogin: sky bg, ink text, shadow sky .3.
                          DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(PandaRadius.pill),
                              boxShadow: [
                                BoxShadow(
                                  color: PandaColors.sky.withValues(alpha: 0.3),
                                  blurRadius: 34,
                                  offset: const Offset(0, 16),
                                ),
                              ],
                            ),
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: PandaColors.sky,
                                foregroundColor: PandaColors.ink,
                                minimumSize: const Size.fromHeight(56),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(PandaRadius.pill),
                                ),
                              ),
                              onPressed: () => _open(context, false),
                              icon: Icon(PhosphorIcons.userCircle(), size: 21),
                              label: Text(
                                tr('تسجيل الدخول'),
                                style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 11),
                          // .wsignup: white bg, ink text.
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: PandaColors.ink,
                              minimumSize: const Size.fromHeight(56),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(PandaRadius.pill),
                              ),
                            ),
                            onPressed: () => _open(context, true),
                            icon: Icon(PhosphorIcons.userPlus(), size: 21),
                            label: Text(
                              tr('إنشاء حساب جديد'),
                              style: const TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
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

/// Phone-OTP login/signup, courier style: minimal copy, large grouped
/// phone, 3-3 underline OTP (animated focus, paste, auto-verify,
/// error shake), one morphing send/confirm button.
/// [entryFlow] is true when pushed from the choice screen: success
/// pops back to the root and calls [onDone] to enter home. From the
/// account screen [onDone] itself pops this route (existing contract).
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.signup,
    required this.onDone,
    this.entryFlow = false,
  });
  final bool signup;
  final VoidCallback onDone;
  final bool entryFlow;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  static const _demoCode = '123456';
  static const _maxAttempts = 3;
  static const _resendSeconds = 60;
  static const _ttl = Duration(minutes: 5);

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  late final _otpSlots = OtpSlots(6, onChanged: _otpEdited);
  List<TextEditingController> get _otp => _otpSlots.controllers;
  List<FocusNode> get _otpFocus => _otpSlots.focusNodes;
  final _otpPanelKey = GlobalKey();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
  );

  bool _terms = false;
  bool _sent = false;
  bool _busySend = false;
  bool _busyConfirm = false;
  bool _locked = false;
  bool _expired = false;
  int _attempts = 0;
  int _resendIn = 0;
  String _sentPhone = '';
  String? _error; // .auth-err (form-level)
  String? _otpState; // .otp-state (panel-level)
  bool _otpStateIsError = false;
  bool _otpBoxesError = false;
  Timer? _timer;
  DateTime? _expiresAt;

  bool get _busy => _busySend || _busyConfirm;
  bool _autoVerifyQueued = false;

  @override
  void initState() {
    super.initState();
    void refresh() {
      if (mounted) setState(() {});
    }

    _nameFocus.addListener(refresh);
    _phoneFocus.addListener(refresh);
    for (var i = 0; i < 6; i++) {
      _otpFocus[i].addListener(refresh);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shake.dispose();
    _name.dispose();
    _phone.dispose();
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _otpSlots.dispose();
    super.dispose();
  }

  /// Preview normalizeLibyaPhone, verbatim logic: Arabic-Indic digits
  /// become Latin, everything non-digit drops, then 00218 / 218 / a
  /// leading 0 are stripped. Accepts 0912345678, 91 234 5678,
  /// +218 91 234 5678, 00218912345678. Returns '' when invalid.
  String get _normalizedPhone {
    var d = _phone.text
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

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 13,
              height: 1.7,
              color: Colors.white,
            ),
          ),
          backgroundColor: PandaColors.ink.withValues(alpha: 0.92),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(22, 0, 22, 104),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PandaRadius.md),
          ),
          duration: const Duration(milliseconds: 2600),
        ),
      );
  }

  void _setOtpState(String? message, {bool error = false}) {
    _otpState = message;
    _otpStateIsError = error;
  }

  /// Returns the normalized phone, or '' after showing the preview
  /// error and focusing the offending field.
  String _validate() {
    if (widget.signup && _name.text.trim().length < 2) {
      setState(() =>
          _error = isEnglish ? 'Enter your name first.' : 'اكتب اسمك أولاً.');
      _nameFocus.requestFocus();
      return '';
    }
    final phone = _normalizedPhone;
    if (phone.isEmpty) {
      setState(() => _error = isEnglish
          ? 'That number is not right — example: ‎91 234 5678‎.'
          : 'الرقم مش صحيح — مثال: ‎91 234 5678‎.');
      _phoneFocus.requestFocus();
      return '';
    }
    if (widget.signup && !_terms) {
      setState(() => _error = isEnglish
          ? 'You need to agree to the terms first.'
          : 'لازم توافق على الشروط أولاً.');
      return '';
    }
    setState(() => _error = null);
    return phone;
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _resendIn = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_resendIn > 0) _resendIn--;
        if (_resendIn == 0) _timer?.cancel();
      });
    });
  }

  Future<void> _send() async {
    if (_busy) return;
    final phone = _validate();
    if (phone.isEmpty) return;
    final reduced = MediaQuery.disableAnimationsOf(context);
    setState(() => _busySend = true);
    await Future<void>.delayed(Duration(milliseconds: reduced ? 150 : 900));
    if (!mounted) return;
    setState(() {
      _busySend = false;
      _sent = true;
      _attempts = 0;
      _locked = false;
      _expired = false;
      _sentPhone = phone;
      _expiresAt = DateTime.now().add(_ttl);
      _otpBoxesError = false;
      for (final c in _otp) {
        c.clear();
      }
      _setOtpState(null);
    });
    _startCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final panelContext = _otpPanelKey.currentContext;
      if (panelContext != null) {
        Scrollable.ensureVisible(
          panelContext,
          alignment: 0.35,
          duration: Duration(milliseconds: reduced ? 0 : 450),
          curve: AtlasMotion.ease,
        );
      }
      if (mounted) _otpFocus.first.requestFocus();
    });
  }

  void _expire() {
    _timer?.cancel();
    setState(() {
      _expired = true;
      _resendIn = 0;
      _setOtpState(
        isEnglish
            ? 'The code expired — request a new one.'
            : 'انتهت صلاحية الرمز — اطلب رمزاً جديداً.',
        error: true,
      );
    });
    _toast(tr('انتهت صلاحية رمز التأكيد — اطلب رمزاً جديداً.'));
  }

  Future<void> _confirm() async {
    if (_busy) return;
    if (!_sent) {
      setState(() =>
          _error = isEnglish ? 'Send the code first.' : 'ابعث الرمز أولاً.');
      return;
    }
    if (_locked) {
      setState(() => _setOtpState(
            isEnglish
                ? 'Too many wrong tries — resend a new code after the countdown.'
                : 'غلطت $_maxAttempts مرات — عاود الإرسال بعد العدّاد.',
            error: true,
          ));
      return;
    }
    final code = _otp.map((c) => c.text).join();
    if (code.length < 6) {
      setState(() => _setOtpState(
            tr('اكتب رمز التأكيد كامل — 6 أرقام.'),
            error: true,
          ));
      final empty = _otp.indexWhere((c) => c.text.isEmpty);
      if (empty >= 0) _otpFocus[empty].requestFocus();
      return;
    }
    final reduced = MediaQuery.disableAnimationsOf(context);
    setState(() => _busyConfirm = true);
    await Future<void>.delayed(Duration(milliseconds: reduced ? 150 : 800));
    if (!mounted) return;
    setState(() => _busyConfirm = false);
    if (_expired ||
        (_expiresAt != null && DateTime.now().isAfter(_expiresAt!))) {
      _expire();
      return;
    }
    if (code != _demoCode) {
      _attempts++;
      setState(() {
        _otpBoxesError = true;
        if (_attempts >= _maxAttempts) {
          _locked = true;
          _setOtpState(
            isEnglish
                ? 'Too many wrong tries — resend a new code after the countdown.'
                : 'غلطت $_maxAttempts مرات — عاود الإرسال بعد العدّاد.',
            error: true,
          );
        } else {
          _setOtpState(
            isEnglish
                ? 'Wrong code — ${_maxAttempts - _attempts} attempts left.'
                : 'الرمز مش صحيح — باقيلك ${_maxAttempts - _attempts} محاولات.',
            error: true,
          );
        }
      });
      if (!reduced) _shake.forward(from: 0);
      _toast(_locked
          ? tr('محاولات هلبا على نفس الرمز — اطلب رمزاً جديداً بعد العدّاد.')
          : tr('رمز التأكيد مش صحيح — عاود المحاولة.'));
      return;
    }
    // Success: demo code accepted — enter home (entry) / return (account).
    _timer?.cancel();
    setState(() {
      _otpBoxesError = false;
      _setOtpState(tr('تم التحقق من رقمك بنجاح.'));
    });
    final name = _name.text.trim();
    final message = widget.signup
        ? (isEnglish
            ? 'Welcome to ATLAS, $name — your account is ready, start shopping.'
            : 'أهلاً بيك في ATLAS يا $name — حسابك جاهز، ابدأ التسوّق.')
        : tr('أهلاً بيك في ATLAS.');
    final messenger = ScaffoldMessenger.of(context);
    if (widget.entryFlow) {
      // This route sits above the choice screen; pop to the root first,
      // then switch the stage to home — otherwise it stays on top.
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
    widget.onDone();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 13,
              height: 1.7,
              color: Colors.white,
            ),
          ),
          backgroundColor: PandaColors.ink.withValues(alpha: 0.92),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(22, 0, 22, 104),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PandaRadius.md),
          ),
          duration: const Duration(milliseconds: 2600),
        ),
      );
  }

  /// Slot editing itself (select/replace/delete-in-place, paste,
  /// autofill) lives in [OtpSlots]; this only clears the error state
  /// and lets auto-verify fire once the code is complete.
  void _otpEdited() {
    if (!mounted) return;
    setState(() {
      _otpBoxesError = false;
      _setOtpState(null);
    });
    _maybeAutoVerify();
  }

  /// Auto-verify the moment all six digits are in (typed, pasted or
  /// autofilled) — no extra tap. Attempts/lock/expiry stay in _confirm.
  void _maybeAutoVerify() {
    if (_autoVerifyQueued || _busy || _locked || !_sent) return;
    if (_otp.any((c) => c.text.isEmpty)) return;
    _autoVerifyQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoVerifyQueued = false;
      if (mounted && !_busy && !_locked) _confirm();
    });
  }

  /// Demo chip tap: fill 123456 and let auto-verify run.
  void _fillDemo() {
    for (var i = 0; i < 6; i++) {
      _otp[i].text = _demoCode[i];
    }
    _otpFocus[5].requestFocus();
    setState(() {
      _otpBoxesError = false;
      _setOtpState(null);
    });
    _maybeAutoVerify();
  }

  void _termsSheet({required bool terms}) {
    final items = terms
        ? [
            'الكلام والدفع داخل التطبيق بس — برا التطبيق ما نقدروش نحموك.',
            'كل متجر مسؤول على بضاعته وتغليفه من مخزونه هو، والمندوب يستلم منه ويوصّل ليك.',
            'حسابك للتسوّق وطلباتك وعناوينك ومفضلتك.',
            'رمز التأكيد ليك انت بس — دعم ATLAS ما يطلبه منك أبداً.',
          ]
        : [
            'رقم هاتفك وسيلة دخولك، وما يظهرش للمتاجر ولا المندوبين — التواصل داخل التطبيق بس.',
            'عنوانك للتوصيل بس، وما نتتبعوش حركتك.',
            'موقع المندوب بموافقته وبس أثناء توصيل جارٍ، ويوقف فوراً لو طلع من التطبيق.',
            'بياناتك ما تنباع ولا تنشارك للإعلانات.',
          ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: AtlasMotion.sheetStyle,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
            10, 0, 10, 10 + MediaQuery.viewPaddingOf(sheetContext).bottom),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: PandaColors.ink.withValues(alpha: 0.3),
                blurRadius: 60,
                offset: const Offset(0, 24),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: PandaColors.grey300,
                    borderRadius: BorderRadius.circular(PandaRadius.pill),
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(
                    PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
                    size: 24,
                    color: PandaColors.success,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    tr(terms ? 'شروط الاستخدام' : 'سياسة الخصوصية'),
                    style: const TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: PandaColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                tr(terms
                    ? 'باستخدامك ATLAS توافق على القواعد هذي:'
                    : 'بياناتك عندنا بأقل قدر ممكن:'),
                style: const TextStyle(
                  fontFamily: 'Thmanyah',
                  fontSize: 13.5,
                  height: 1.85,
                  color: PandaColors.grey700,
                ),
              ),
              const SizedBox(height: 8),
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                        size: 18,
                        color: PandaColors.deep,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          tr(item),
                          style: const TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 13,
                            height: 1.7,
                            color: PandaColors.grey700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: PandaColors.deep,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(PandaRadius.pill),
                  ),
                ),
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: Text(
                  tr('تمام، فهمت'),
                  style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final signup = widget.signup;
    // Courier style, minimal: dark entry background, one short title,
    // large grouped phone, 3-3 underline OTP, one morphing button.
    // No hero card, no steps, no explanatory paragraphs.
    return Scaffold(
      body: AtlasEntryBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
                30, 24, 30, 40 + MediaQuery.viewPaddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Material(
                      color: Colors.white.withValues(alpha: 0.08),
                      shape: CircleBorder(
                        side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.09)),
                      ),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(context).pop(),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            backArrowIcon(),
                            size: 20,
                            color: Colors.white,
                            semanticLabel: tr('رجوع'),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const AtlasWordmark(height: 35),
                    const SizedBox(width: 10),
                    const AtlasBagIcon(size: 52),
                  ],
                ),
                const SizedBox(height: 28),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: AtlasMotion.ease,
                  switchOutCurve: AtlasMotion.ease,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.18),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Align(
                    key: ValueKey(_sent),
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      _sent
                          ? tr('رمز التأكيد')
                          : signup
                              ? tr('إنشاء حساب جديد')
                              : tr('أهلاً بيك من جديد'),
                      style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 31,
                        height: 1.55,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _sent
                      ? (isEnglish
                          ? 'Sent to ‎+218 ${_grouped(_sentPhone)}‎'
                          : 'انبعث إلى ‎+218 ${_grouped(_sentPhone)}‎')
                      : (isEnglish
                          ? 'Your phone number only — no password.'
                          : 'برقم هاتفك بس — بلا كلمة سر.'),
                  style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 14.5,
                    height: 1.7,
                    color: Color(0xFFC9E6F5),
                  ),
                ),
                const SizedBox(height: 30),
                if (signup) ...[
                  _label(tr('الاسم')),
                  _nameField(),
                  const SizedBox(height: 22),
                ],
                _label(tr('رقم الهاتف')),
                _phoneField(),
                if (signup)
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: AtlasMotion.ease,
                    alignment: Alignment.topCenter,
                    child: _sent
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: _termsRow(),
                          ),
                  ),
                if (_error != null) _errorLine(_error!),
                AnimatedSize(
                  duration: const Duration(milliseconds: 340),
                  curve: AtlasMotion.ease,
                  alignment: Alignment.topCenter,
                  child: _sent
                      ? _otpSection(signup)
                      : const SizedBox(width: double.infinity),
                ),
                const SizedBox(height: 26),
                _morphButton(signup),
                if (_sent) _resendRow(),
                const SizedBox(height: 18),
                _switchRow(signup),
                if (!signup) ...[
                  const SizedBox(height: 8),
                  _loginTermsNote(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 912345678 -> 91 234 5678 (grouped display only).
  String _grouped(String national) => national.length == 9
      ? '${national.substring(0, 2)} ${national.substring(2, 5)} '
          '${national.substring(5)}'
      : national;

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Thmanyah',
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFFC9E6F5),
          ),
        ),
      );

  Widget _underline({required bool focused, bool error = false}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: AtlasMotion.ease,
      height: focused ? 3 : 2,
      decoration: BoxDecoration(
        color: error
            ? const Color(0xFFFF9B9B)
            : focused
                ? PandaColors.sky
                : Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(PandaRadius.pill),
      ),
    );
  }

  Widget _nameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          focusNode: _nameFocus,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          cursorColor: PandaColors.sky,
          style: const TextStyle(
            fontFamily: 'Thmanyah',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            hintText: tr('مثال: حمزة عامر'),
            hintStyle: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 20,
              color: Color(0xFF7FA6BC),
            ),
            filled: false,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
          onSubmitted: (_) => _phoneFocus.requestFocus(),
        ),
        _underline(focused: _nameFocus.hasFocus),
      ],
    );
  }

  Widget _phoneField() {
    // Large grouped number, courier style: +218 prefix, digits grouped
    // live (91 234 5678 / 091 234 5678 / +218 91 234 5678), underline.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                '+218',
                style: TextStyle(
                  fontFamily: 'Thmanyah',
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: PandaColors.sky,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _phone,
                  focusNode: _phoneFocus,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  cursorColor: PandaColors.sky,
                  inputFormatters: const [_PhoneGroupFormatter()],
                  style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: Colors.white,
                  ),
                  decoration: const InputDecoration(
                    hintText: '91 234 5678',
                    hintStyle: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: Color(0xFF7FA6BC),
                    ),
                    filled: false,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  onSubmitted: (_) =>
                      _sent ? _otpFocus.first.requestFocus() : _send(),
                ),
              ),
            ],
          ),
        ),
        _underline(focused: _phoneFocus.hasFocus),
      ],
    );
  }

  Widget _termsRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          label: tr('الموافقة على شروط الاستخدام وسياسة الخصوصية'),
          checked: _terms,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() => _terms = !_terms),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: _terms ? PandaColors.sky : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _terms
                      ? PandaColors.sky
                      : Colors.white.withValues(alpha: 0.45),
                  width: 2,
                ),
              ),
              child: _terms
                  ? const Icon(Icons.check, size: 17, color: Color(0xFF06222F))
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                onTap: () => setState(() => _terms = !_terms),
                child: Text(tr('أوافق على '), style: _termsTextStyle),
              ),
              _termsLink(tr('شروط الاستخدام'), terms: true),
              Text(tr(' و'), style: _termsTextStyle),
              _termsLink(tr('سياسة الخصوصية'), terms: false),
            ],
          ),
        ),
      ],
    );
  }

  static const _termsTextStyle = TextStyle(
    fontFamily: 'Thmanyah',
    fontSize: 13.5,
    height: 1.7,
    color: Color(0xFFC9E6F5),
  );

  Widget _termsLink(String label, {required bool terms}) {
    return GestureDetector(
      onTap: () => _termsSheet(terms: terms),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Thmanyah',
          fontSize: 13.5,
          height: 1.7,
          color: PandaColors.sky,
          fontWeight: FontWeight.w900,
          decoration: TextDecoration.underline,
          decorationColor: PandaColors.sky,
        ),
      ),
    );
  }

  Widget _errorLine(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child:
                Icon(Icons.error_outline, size: 18, color: Color(0xFFFF9B9B)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 13.5,
                height: 1.7,
                fontWeight: FontWeight.w700,
                color: Color(0xFFFF9B9B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _spinner(Color color) => SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: color,
          backgroundColor: color.withValues(alpha: 0.25),
        ),
      );

  /// One button, morphing: send -> (digits fill it) -> confirm.
  Widget _morphButton(bool signup) {
    final digits = _otp.where((c) => c.text.isNotEmpty).length;
    final complete = digits == 6;
    final busy = _busy;
    final filled = !_sent || complete || busy;
    final fg = filled ? const Color(0xFF06222F) : Colors.white;
    final label = _busySend
        ? tr('جاري إرسال الرمز...')
        : _busyConfirm
            ? tr('جاري التحقق...')
            : _sent
                ? (signup ? tr('تأكيد وإنشاء الحساب') : tr('تأكيد ودخول'))
                : tr('ابعث الرمز');
    final icon = busy
        ? _spinner(fg)
        : Icon(
            _sent ? PhosphorIcons.check() : PhosphorIcons.paperPlaneTilt(),
            size: 19,
            color: fg,
          );
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(PandaRadius.pill),
          onTap: (busy || (_sent && _locked))
              ? null
              : () => _sent ? _confirm() : _send(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 320),
            curve: AtlasMotion.ease,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              border: Border.all(
                color: PandaColors.sky.withValues(alpha: filled ? 0 : 0.65),
                width: 1.5,
              ),
              boxShadow: filled
                  ? [
                      BoxShadow(
                        color: PandaColors.sky.withValues(alpha: 0.3),
                        blurRadius: 34,
                        offset: const Offset(0, 16),
                      ),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Fill grows with entered digits (full before send).
                  AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 320),
                    curve: AtlasMotion.ease,
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: !_sent ? 1 : digits / 6,
                    child: const ColoredBox(color: PandaColors.sky),
                  ),
                  Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      switchInCurve: AtlasMotion.ease,
                      switchOutCurve: AtlasMotion.ease,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.35),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Row(
                        key: ValueKey(label),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          icon,
                          const SizedBox(width: 9),
                          Text(
                            label,
                            style: TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: fg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _otpSection(bool signup) {
    return Padding(
      key: _otpPanelKey,
      padding: const EdgeInsets.only(top: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Underline slots, grouped 3-3; shake on error.
          AnimatedBuilder(
            animation: _shake,
            builder: (context, child) {
              final t = _shake.value;
              final dx = _shake.isAnimating
                  ? math.sin(t * math.pi * 4) * 7 * (1 - t)
                  : 0.0;
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // 6 slots + 4 inner gaps + centre separator; shrink
                  // slots on narrow phones instead of overflowing.
                  const gap = 10.0;
                  const separator = 34.0;
                  final slot =
                      ((constraints.maxWidth - gap * 4 - separator) / 6)
                          .clamp(30.0, 46.0);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++) ...[
                        if (i > 0) const SizedBox(width: gap),
                        _otpSlot(i, slot),
                      ],
                      const SizedBox(
                        width: separator,
                        child: Text(
                          '–',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF7FA6BC),
                          ),
                        ),
                      ),
                      for (var i = 3; i < 6; i++) ...[
                        if (i > 3) const SizedBox(width: gap),
                        _otpSlot(i, slot),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 18),
          // Demo code, explicit (tap fills it and auto-verifies).
          Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              onTap: (_busy || _locked) ? null : _fillDemo,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC24B).withValues(alpha: 0.1),
                  border: Border.all(
                      color: const Color(0xFFFFC24B).withValues(alpha: 0.55)),
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                ),
                child: Text.rich(
                  TextSpan(
                    text: tr('رمز التأكيد: '),
                    children: const [
                      TextSpan(
                        text: '123456',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                          color: Color(0xFFFFC24B),
                        ),
                      ),
                    ],
                  ),
                  style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 13.5,
                    color: Color(0xFFFFE9BC),
                  ),
                ),
              ),
            ),
          ),
          if (_otpState != null)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                _otpState!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Thmanyah',
                  fontSize: 13.5,
                  height: 1.7,
                  fontWeight: FontWeight.w700,
                  color: _otpStateIsError
                      ? const Color(0xFFFF9B9B)
                      : const Color(0xFF3DDC97),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _otpSlot(int i, double width) {
    final focused = _otpFocus[i].hasFocus;
    final filledDigit = _otp[i].text.isNotEmpty;
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: focused ? 1.14 : 1,
            duration: const Duration(milliseconds: 200),
            curve: AtlasMotion.ease,
            child: TextField(
              controller: _otp[i],
              focusNode: _otpFocus[i],
              enabled: !_locked,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 6,
              autofillHints:
                  i == 0 ? const [AutofillHints.oneTimeCode] : const [],
              cursorColor: PandaColors.sky,
              style: const TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 30,
                height: 1.55,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
              decoration: const InputDecoration(
                counterText: '',
                filled: false,
                contentPadding: EdgeInsets.symmetric(vertical: 6),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
              ),
              onTap: () => _otpSlots.handleTap(i),
              onChanged: (v) => _otpSlots.handleChanged(i, v),
              onSubmitted: (_) => _confirm(),
            ),
          ),
          // Animated focus underline: expands + sky when focused,
          // red on error, soft white when filled.
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: AtlasMotion.ease,
            width: focused ? width : width - 8,
            height: focused ? 3.5 : 2.5,
            decoration: BoxDecoration(
              color: _otpBoxesError
                  ? const Color(0xFFFF9B9B)
                  : focused
                      ? PandaColors.sky
                      : filledDigit
                          ? Colors.white.withValues(alpha: 0.75)
                          : Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(PandaRadius.pill),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resendRow() {
    final canResend = !_busy && _resendIn == 0;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Center(
        child: TextButton(
          onPressed: canResend ? _send : null,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFFC9E6F5),
            disabledForegroundColor: const Color(0xFF7FA6BC),
            textStyle: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(
            _expired
                ? tr('اطلب رمزاً جديداً')
                : _resendIn > 0
                    ? (isEnglish
                        ? 'Resend in $_resendIn s'
                        : 'عاود الإرسال بعد $_resendIn ثانية')
                    : tr('عاود إرسال الرمز'),
          ),
        ),
      ),
    );
  }

  Widget _switchRow(bool signup) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          signup ? tr('عندك حساب من قبل؟ ') : tr('ما عندكش حساب؟ '),
          style: const TextStyle(
            fontFamily: 'Thmanyah',
            fontSize: 14,
            color: Color(0xFFC9E6F5),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => AuthScreen(
                signup: !signup,
                entryFlow: widget.entryFlow,
                onDone: widget.onDone,
              ),
            ),
          ),
          style: TextButton.styleFrom(
            foregroundColor: PandaColors.sky,
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            textStyle: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 14,
              fontWeight: FontWeight.w900,
              decoration: TextDecoration.underline,
              decorationColor: PandaColors.sky,
            ),
          ),
          child: Text(signup ? tr('تسجيل الدخول') : tr('إنشاء حساب جديد')),
        ),
      ],
    );
  }

  Widget _loginTermsNote() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(tr('بدخولك توافق على '), style: _noteStyle),
        _termsLink(tr('شروط الاستخدام'), terms: true),
        Text(tr(' و'), style: _noteStyle),
        _termsLink(tr('سياسة الخصوصية'), terms: false),
      ],
    );
  }

  static const _noteStyle = TextStyle(
    fontFamily: 'Thmanyah',
    fontSize: 12.5,
    height: 1.7,
    color: Color(0xFF9FC6DA),
  );
}

/// Groups a Libyan number live while typing, without rejecting any
/// accepted format: 91 234 5678, 091 234 5678, +218 91 234 5678,
/// 00218 91 234 5678. Arabic-Indic digits become Latin. Normalization
/// for validation stays in [_AuthScreenState._normalizedPhone].
class _PhoneGroupFormatter extends TextInputFormatter {
  const _PhoneGroupFormatter();

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final raw = newValue.text
        .replaceAllMapped(
            RegExp(r'[٠-٩]'), (m) => '${m.group(0)!.codeUnitAt(0) - 0x660}')
        .replaceAll(RegExp(r'[^\d+]'), '');
    var prefix = '';
    var rest = raw;
    if (raw.startsWith('+218')) {
      prefix = '+218 ';
      rest = raw.substring(4);
    } else if (raw.startsWith('00218') && raw.length > 5) {
      prefix = '00218 ';
      rest = raw.substring(5);
    } else if (raw.startsWith('+')) {
      prefix = '+';
      rest = raw.substring(1);
    }
    rest = rest.replaceAll('+', '');
    // Group the national part 2-3-4, or 3-3-4 with the leading 0.
    final first = rest.startsWith('0') ? 3 : 2;
    final parts = <String>[];
    var i = 0;
    for (final size in [first, 3, 4]) {
      if (i >= rest.length) break;
      final end = math.min(i + size, rest.length);
      parts.add(rest.substring(i, end));
      i = end;
    }
    if (i < rest.length) parts.add(rest.substring(i));
    final text = '$prefix${parts.join(' ')}'.trimRight();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
