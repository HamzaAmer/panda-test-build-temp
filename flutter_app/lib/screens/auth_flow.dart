import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/motion.dart';

/// ATLAS entry flow (approved preview): choice -> login/signup OTP -> home.
/// No guest, no start-shopping gate. Demo only: code 123456, no real SMS.
/// TODO(codex): wire Supabase Auth phone OTP; server checks workspace
/// membership/permissions on every operation (Agent.md).
class AtlasWordmark extends StatelessWidget {
  const AtlasWordmark({super.key, this.size = 54, this.color = Colors.white});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Text('اطلس',
                style: TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: size,
                    height: 1.18,
                    fontWeight: FontWeight.w900,
                    color: color)),
            Positioned(
              top: -size * 0.30,
              right: size * 0.03,
              child: Text('ء',
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      height: 1,
                      fontSize: size * 0.46,
                      fontWeight: FontWeight.w900,
                      color: PandaColors.sky)),
            ),
          ],
        ),
        SizedBox(height: size * 0.06),
        Text('ATLAS',
            style: TextStyle(
                fontFamily: 'Thmanyah',
                height: 1,
                fontSize: size * 0.20,
                letterSpacing: 7,
                fontWeight: FontWeight.w700,
                color: PandaColors.sky)),
      ],
    );
  }
}

class AtlasBagIcon extends StatelessWidget {
  const AtlasBagIcon({super.key, this.size = 132});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.288),
        border:
            Border.all(color: PandaColors.sky.withValues(alpha: 0.4), width: 1),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 50,
              offset: const Offset(0, 24)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.288),
        child: Image.asset('assets/images/atlas-app-icon-bag.png',
            fit: BoxFit.cover),
      ),
    );
  }
}

/// Preview: linear-gradient(160deg, #0A6C8F, #0C0E12 72%).
const atlasEntryGradient = LinearGradient(
  begin: Alignment(-0.36, -1),
  end: Alignment(0.36, 1),
  colors: [PandaColors.deep, PandaColors.ink, PandaColors.ink],
  stops: [0, 0.72, 1],
);
const _gradient = atlasEntryGradient;

class AuthChoiceScreen extends StatelessWidget {
  const AuthChoiceScreen({super.key, required this.onDone});
  final VoidCallback onDone;

  void _open(BuildContext context, bool signup) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => AuthScreen(signup: signup, onDone: onDone)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: _gradient),
        child: SafeArea(
          child: Padding(
            // Preview .welcome: padding 84px 26px 34px, actions margin-top:auto.
            padding: const EdgeInsets.fromLTRB(26, 40, 26, 34),
            child: Column(children: [
              const StaggeredEntrance(
                  index: 0,
                  child: Column(children: [
                    AtlasBagIcon(size: 92),
                    SizedBox(height: 16),
                    AtlasWordmark(size: 46),
                  ])),
              const SizedBox(height: 26),
              const Text('أهلاً بيك في أطلس',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      color: Colors.white,
                      fontSize: 28,
                      height: 1.35,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 9),
              const Text(
                  'سجّل دخولك أو أنشئ حسابك برقم هاتفك الليبي — بلا كلمة سر، ورمز تأكيد يوصلك برسالة نصية.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      color: Color(0xFFD6E7F2),
                      fontSize: 14.5,
                      height: 1.85)),
              const Spacer(),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: PandaColors.sky,
                    foregroundColor: PandaColors.ink,
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(PandaRadius.pill))),
                onPressed: () => _open(context, false),
                icon: Icon(PhosphorIcons.userCircle(), size: 21),
                label: const Text('تسجيل الدخول',
                    style: TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 16,
                        fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 11),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: PandaColors.ink,
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(PandaRadius.pill))),
                onPressed: () => _open(context, true),
                icon: Icon(PhosphorIcons.userPlus(), size: 21),
                label: const Text('إنشاء حساب جديد',
                    style: TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 16,
                        fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 16),
              const Text(
                  'حساب واحد للتسوّق والمتجر والتوصيل — مساحاتك تظهر لك حسب صلاحيات حسابك.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      color: Color(0xFF93A7B8),
                      fontSize: 12,
                      height: 1.75)),
            ]),
          ),
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.signup, required this.onDone});
  final bool signup;
  final VoidCallback onDone;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _otp = List.generate(6, (_) => TextEditingController());
  final _otpFocus = List.generate(6, (_) => FocusNode());
  bool _terms = false;
  bool _sent = false;
  bool _busy = false;
  bool _expired = false;
  int _attempts = 0;
  int _resendIn = 0;
  String? _error;
  Timer? _timer;
  DateTime? _expiresAt;

  bool get _locked => _attempts >= 3;

  @override
  void dispose() {
    _timer?.cancel();
    _name.dispose();
    _phone.dispose();
    for (final c in _otp) {
      c.dispose();
    }
    for (final f in _otpFocus) {
      f.dispose();
    }
    super.dispose();
  }

  /// Accepts every reasonable Libyan format: 91 234 5678, 0912345678,
  /// +218 91 234 5678, 00218912345678, Arabic-Indic digits, spaces/dashes.
  String get _digits {
    var d = _phone.text
        .replaceAllMapped(
            RegExp(r'[٠-٩]'), (m) => '${m.group(0)!.codeUnitAt(0) - 0x660}')
        .replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('00218')) d = d.substring(5);
    if (d.startsWith('218') && d.length == 12) d = d.substring(3);
    if (d.startsWith('0')) d = d.substring(1);
    return d;
  }

  String? _validate() {
    if (widget.signup && _name.text.trim().length < 2) {
      return 'اكتب اسمك باش نعرفوك بيه في حسابك.';
    }
    if (!RegExp(r'^9\d{8}$').hasMatch(_digits)) {
      return 'رقم الهاتف مش صحيح — اكتبه بأي صيغة ليبية: 0912345678 أو ‎+218 91 234 5678‎.';
    }
    if (widget.signup && !_terms) {
      return 'وافق على شروط الاستخدام وسياسة الخصوصية قبل ما نبعثوا الرمز.';
    }
    return null;
  }

  void _startTimers() {
    _timer?.cancel();
    _resendIn = 60;
    _expired = false;
    _expiresAt = DateTime.now().add(const Duration(minutes: 5));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_resendIn > 0) _resendIn--;
        if (_expiresAt != null && DateTime.now().isAfter(_expiresAt!)) {
          _expired = true;
        }
      });
    });
  }

  Future<void> _send() async {
    final error = _validate();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _sent = true;
      _attempts = 0;
      for (final c in _otp) {
        c.clear();
      }
    });
    _startTimers();
    _otpFocus.first.requestFocus();
  }

  Future<void> _confirm() async {
    if (_locked) {
      setState(() =>
          _error = 'تقفل التأكيد بعد 3 محاولات غلط — عاود إرسال رمز جديد.');
      return;
    }
    if (_expired) {
      setState(
          () => _error = 'انتهت صلاحية الرمز — عاود إرساله وجرّب من جديد.');
      return;
    }
    final code = _otp.map((c) => c.text).join();
    if (code.length < 6) {
      setState(() => _error = 'اكتب رمز التأكيد كامل من 6 أرقام.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    if (code != '123456') {
      setState(() {
        _busy = false;
        _attempts++;
        _error = _locked
            ? 'تقفل التأكيد بعد 3 محاولات غلط — عاود إرسال رمز جديد.'
            : 'الرمز غلط — باقي لك ${3 - _attempts} محاولات.';
      });
      return;
    }
    _timer?.cancel();
    // Root cause of "never enters": AuthScreen is a pushed route above the
    // choice screen; switching the home stage underneath left it on top.
    Navigator.of(context).popUntil((route) => route.isFirst);
    widget.onDone();
  }

  void _termsSheet(String title, String body) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title,
              style: const TextStyle(
                  fontFamily: 'Thmanyah',
                  fontSize: 20,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Text(body,
              style: const TextStyle(
                  fontFamily: 'Thmanyah', fontSize: 15, height: 1.7)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final signup = widget.signup;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            decoration: const BoxDecoration(gradient: _gradient),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                child: Column(children: [
                  Row(children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon:
                          Icon(PhosphorIcons.arrowRight(), color: Colors.white),
                      tooltip: 'رجوع',
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: PandaColors.sky,
                          borderRadius:
                              BorderRadius.circular(PandaRadius.pill)),
                      child: Text(
                          signup
                              ? 'معاينة — تسجيل تجريبي'
                              : 'معاينة — دخول تجريبي',
                          style: const TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: PandaColors.ink)),
                    ),
                  ]),
                  const AtlasBagIcon(size: 76),
                  const SizedBox(height: 10),
                  const AtlasWordmark(size: 38),
                  const SizedBox(height: 14),
                  Text(signup ? 'إنشاء حساب جديد' : 'أهلاً بيك من جديد',
                      style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(
                      signup
                          ? 'حساب واحد يكفيك للتسوّق، ولو وليت عضو متجر أو مندوب معتمد تظهر لك مساحته في نفس الحساب — بلا حساب ثاني وبلا كلمة سر.'
                          : 'ادخل برقم هاتفك الليبي بس، بلا كلمة سر — نبعثولك رمز تأكيد من 6 أرقام برسالة نصية. حسابك واحد، ومساحاتك تظهر لك حسب صلاحياتك.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          color: Color(0xFFD7EEF9),
                          fontSize: 15,
                          height: 1.6)),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    _Step(
                        number: 1,
                        label: signup ? 'بياناتك' : 'رقم الهاتف',
                        on: !_sent),
                    const SizedBox(width: 10),
                    _Step(number: 2, label: 'رمز التأكيد', on: _sent),
                  ]),
                  const SizedBox(height: 18),
                  if (signup) ...[
                    const _Label('الاسم'),
                    TextField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      decoration:
                          const InputDecoration(hintText: 'مثال: حمزة عامر'),
                    ),
                    const SizedBox(height: 14),
                  ],
                  const _Label('رقم الهاتف الليبي'),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9+\- ٠-٩]'))
                      ],
                      decoration: const InputDecoration(
                        hintText: '91 234 5678',
                        prefixIcon: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('ليبيا',
                                  style: TextStyle(
                                      fontFamily: 'Thmanyah', fontSize: 11)),
                              Text('+218',
                                  style: TextStyle(
                                      fontFamily: 'Thmanyah',
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                      signup
                          ? 'اكتبه بأي صيغة: 0912345678 أو ‎+218 91 234 5678‎. الرقم هو وسيلة دخولك.'
                          : 'اكتبه بأي صيغة: 0912345678 أو ‎+218 91 234 5678‎.',
                      style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 13,
                          color: PandaColors.mutedText)),
                  if (signup) ...[
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => setState(() => _terms = !_terms),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                                value: _terms,
                                onChanged: (v) =>
                                    setState(() => _terms = v ?? false)),
                            Expanded(
                              child: Wrap(children: [
                                const Text('أوافق على ',
                                    style: TextStyle(fontFamily: 'Thmanyah')),
                                GestureDetector(
                                  onTap: () => _termsSheet('شروط الاستخدام',
                                      'الكلام والدفع داخل التطبيق بس باش يقعد حقك محفوظ. الطلب خارج المنصة ما تضمنه المنصة.'),
                                  child: const Text('شروط الاستخدام',
                                      style: TextStyle(
                                          fontFamily: 'Thmanyah',
                                          color: PandaColors.deep,
                                          fontWeight: FontWeight.w800,
                                          decoration:
                                              TextDecoration.underline)),
                                ),
                                const Text(' و',
                                    style: TextStyle(fontFamily: 'Thmanyah')),
                                GestureDetector(
                                  onTap: () => _termsSheet('سياسة الخصوصية',
                                      'بياناتك لحسابك وطلباتك بس، وموقع المندوب يتبع وقت التوصيل النشط وبموافقته ويوقف لما يسكّر التطبيق.'),
                                  child: const Text('سياسة الخصوصية',
                                      style: TextStyle(
                                          fontFamily: 'Thmanyah',
                                          color: PandaColors.deep,
                                          fontWeight: FontWeight.w800,
                                          decoration:
                                              TextDecoration.underline)),
                                ),
                                const Text(
                                    '، ونفهم إن الكلام والدفع داخل التطبيق بس باش يقعد حقي محفوظ.',
                                    style: TextStyle(fontFamily: 'Thmanyah')),
                              ]),
                            ),
                          ]),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: const Color(0xFFFDECEC),
                          borderRadius: BorderRadius.circular(PandaRadius.md)),
                      child: Row(children: [
                        Icon(
                            PhosphorIcons.warningCircle(
                                PhosphorIconsStyle.fill),
                            color: PandaColors.badgeRed),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(_error!,
                                style: const TextStyle(
                                    fontFamily: 'Thmanyah',
                                    color: PandaColors.badgeRed,
                                    fontWeight: FontWeight.w700))),
                      ]),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: PandaColors.sky,
                        foregroundColor: PandaColors.ink,
                        minimumSize: const Size.fromHeight(54)),
                    onPressed: _busy ? null : _send,
                    icon: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(PhosphorIcons.paperPlaneTilt()),
                    label: Text(_sent ? 'عاود إرسال الرمز' : 'ابعث رمز التأكيد',
                        style: const TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 16,
                            fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                      signup
                          ? 'الرمز 6 أرقام ويصلح 5 دقائق، ويوصلك برسالة نصية على رقمك. ما تشاركه مع حد.'
                          : 'الرمز 6 أرقام ويصلح 5 دقائق. ما تشاركه مع حد — دعم ATLAS ما يطلبه منك أبداً.',
                      style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 13,
                          color: PandaColors.mutedText)),
                  if (_sent) ...[
                    const SizedBox(height: 20),
                    Text('اكتب رمز التأكيد اللي وصلك على ‎+218 $_digits',
                        style: const TextStyle(
                            fontFamily: 'Thmanyah',
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(6, (i) {
                          return SizedBox(
                            width: 48,
                            child: TextField(
                              controller: _otp[i],
                              focusNode: _otpFocus[i],
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              maxLength: 6,
                              style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900),
                              decoration:
                                  const InputDecoration(counterText: ''),
                              onChanged: (v) {
                                final digits = v.replaceAll(RegExp(r'\D'), '');
                                if (digits.length > 1) {
                                  // Pasted full code: distribute and confirm.
                                  for (var j = 0; j < 6; j++) {
                                    _otp[j].text =
                                        j < digits.length ? digits[j] : '';
                                  }
                                  if (digits.length >= 6) _confirm();
                                  return;
                                }
                                if (digits.isNotEmpty && i < 5) {
                                  _otpFocus[i + 1].requestFocus();
                                } else if (digits.isEmpty && i > 0) {
                                  _otpFocus[i - 1].requestFocus();
                                }
                                if (_otp.every((c) => c.text.isNotEmpty)) {
                                  _confirm();
                                }
                              },
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: PandaColors.softBlue,
                          borderRadius:
                              BorderRadius.circular(PandaRadius.card)),
                      child: Column(children: [
                        const Text(
                            'نسخة تجربة — ما فيش رسالة حقيقية. رمز التجربة هو 123456',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: PandaColors.deep)),
                        const SizedBox(height: 10),
                        FilledButton(
                          style: FilledButton.styleFrom(
                              backgroundColor: PandaColors.deep,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(48)),
                          onPressed: _busy
                              ? null
                              : () {
                                  const demo = '123456';
                                  for (var j = 0; j < 6; j++) {
                                    _otp[j].text = demo[j];
                                  }
                                  _confirm();
                                },
                          child: Text(
                              signup
                                  ? 'عبّي رمز التجربة وأنشئ الحساب'
                                  : 'عبّي رمز التجربة وادخل',
                              style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontWeight: FontWeight.w900)),
                        ),
                      ]),
                    ),
                    if (_expired)
                      const Text('انتهت صلاحية الرمز — عاود إرساله.',
                          style: TextStyle(
                              fontFamily: 'Thmanyah',
                              color: PandaColors.badgeRed,
                              fontWeight: FontWeight.w700)),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54)),
                      onPressed: _busy || _locked ? null : _confirm,
                      icon: Icon(signup
                          ? PhosphorIcons.userPlus()
                          : PhosphorIcons.lockKey()),
                      label: Text(
                          signup ? 'تأكيد وإنشاء الحساب' : 'تأكيد ودخول',
                          style: const TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 16,
                              fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed:
                          (_resendIn == 0 || _locked || _expired) && !_busy
                              ? _send
                              : null,
                      child: Text(
                          _resendIn == 0
                              ? 'عاود إرسال الرمز'
                              : 'عاود إرسال الرمز بعد $_resendIn ثانية',
                          style: const TextStyle(fontFamily: 'Thmanyah')),
                    ),
                  ],
                  if (signup) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: PandaColors.softBlue,
                          borderRadius:
                              BorderRadius.circular(PandaRadius.card)),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                                PhosphorIcons.handbag(
                                    PhosphorIconsStyle.duotone),
                                color: PandaColors.deep,
                                size: 30),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('حسابك الجديد يبدأ في «مساحة التسوّق»',
                                        style: TextStyle(
                                            fontFamily: 'Thmanyah',
                                            fontWeight: FontWeight.w900)),
                                    SizedBox(height: 6),
                                    Text(
                                        'سلتك وعناوينك ومشترياتك الشخصية يقعدوا فيها. مساحة المتجر ومساحة مهام التوصيل ما يظهروش توا — يظهروا بعدين بس لو اعتمدوك كمندوب أو انضميت لمتجر بدعوة، ووقتها تبدّل بينهم من «حسابي».',
                                        style: TextStyle(
                                            fontFamily: 'Thmanyah',
                                            height: 1.6)),
                                  ]),
                            ),
                          ]),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(signup ? 'عندك حساب من قبل؟ ' : 'ما عندكش حساب؟ ',
                        style: const TextStyle(fontFamily: 'Thmanyah')),
                    TextButton(
                      onPressed: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                              builder: (_) => AuthScreen(
                                  signup: !signup, onDone: widget.onDone))),
                      child: Text(signup ? 'تسجيل الدخول' : 'إنشاء حساب جديد',
                          style: const TextStyle(
                              fontFamily: 'Thmanyah',
                              fontWeight: FontWeight.w900)),
                    ),
                  ]),
                  if (!signup)
                    const Text(
                        'بدخولك توافق على شروط الاستخدام وسياسة الخصوصية: الكلام والدفع داخل التطبيق بس، وبكذا حقك مضمون.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 13,
                            color: PandaColors.mutedText,
                            height: 1.6)),
                ]),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.label, required this.on});
  final int number;
  final String label;
  final bool on;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
            color: on ? PandaColors.deep : PandaColors.softBlue,
            borderRadius: BorderRadius.circular(PandaRadius.pill)),
        child: Text('$number  $label',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontFamily: 'Thmanyah',
                fontWeight: FontWeight.w800,
                color: on ? Colors.white : PandaColors.mutedText)),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: const TextStyle(
              fontFamily: 'Thmanyah', fontWeight: FontWeight.w800)),
    );
  }
}
