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
            Text('أطلس',
                style: TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: size,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    color: color)),
            Positioned(
              top: -size * 0.16,
              right: size * 0.08,
              child: Text('ء',
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: size * 0.42,
                      fontWeight: FontWeight.w900,
                      color: PandaColors.sky)),
            ),
          ],
        ),
        Text('A T L A S',
            style: TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: size * 0.24,
                letterSpacing: 4,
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
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: [
          BoxShadow(
              color: PandaColors.sky.withValues(alpha: 0.35),
              blurRadius: 36,
              offset: const Offset(0, 14)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Image.asset('assets/images/atlas-app-icon-bag.png',
            fit: BoxFit.cover),
      ),
    );
  }
}

const _gradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [PandaColors.deep, PandaColors.ink],
);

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
            padding: const EdgeInsets.all(24),
            child: StaggeredEntrance(
                index: 0,
                child: Column(children: [
                  const SizedBox(height: 28),
                  const Center(child: AtlasBagIcon(size: 104)),
                  const SizedBox(height: 18),
                  const Center(child: AtlasWordmark(size: 46)),
                  const SizedBox(height: 28),
                  const Text('أهلاً بيك في أطلس',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Thmanyah',
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  const Text(
                      'سجّل دخولك أو أنشئ حسابك برقم هاتفك الليبي — بلا كلمة سر، ورمز تأكيد يوصلك برسالة نصية.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Thmanyah',
                          color: Color(0xFFD7EEF9),
                          fontSize: 16,
                          height: 1.6)),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: PandaColors.sky,
                        foregroundColor: PandaColors.ink,
                        minimumSize: const Size.fromHeight(56)),
                    onPressed: () => _open(context, false),
                    icon: Icon(PhosphorIcons.userCircle()),
                    label: const Text('تسجيل الدخول',
                        style: TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 17,
                            fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: PandaColors.sky),
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(PandaRadius.pill))),
                    onPressed: () => _open(context, true),
                    icon: Icon(PhosphorIcons.userPlus()),
                    label: const Text('إنشاء حساب جديد',
                        style: TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 17,
                            fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                      'حساب واحد للتسوّق والمتجر والتوصيل — مساحاتك تظهر لك حسب صلاحيات حسابك.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Thmanyah',
                          color: Color(0xFFB9D9E8),
                          fontSize: 14,
                          height: 1.6)),
                ])),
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

  String get _digits => _phone.text.replaceAll(RegExp(r'\D'), '');

  String? _validate() {
    if (widget.signup && _name.text.trim().length < 2) {
      return 'اكتب اسمك باش نعرفوك بيه في حسابك.';
    }
    if (_digits.startsWith('0')) {
      return 'اكتب رقمك بلا صفر البداية — مثال: 91 234 5678.';
    }
    if (!RegExp(r'^9\d{8}$').hasMatch(_digits)) {
      return 'رقم الهاتف مش صحيح — اكتب 9 أرقام ليبية تبدأ بـ 9.';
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
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))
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
                          ? 'اكتب رقمك بلا صفر البداية — مثال: 91 234 5678. الرقم هو وسيلة دخولك.'
                          : 'اكتب رقمك بلا صفر البداية — مثال: 91 234 5678.',
                      style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 13,
                          color: PandaColors.mutedText)),
                  if (signup) ...[
                    const SizedBox(height: 12),
                    Row(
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
                                        decoration: TextDecoration.underline)),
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
                                        decoration: TextDecoration.underline)),
                              ),
                              const Text(
                                  '، ونفهم إن الكلام والدفع داخل التطبيق بس باش يقعد حقي محفوظ.',
                                  style: TextStyle(fontFamily: 'Thmanyah')),
                            ]),
                          ),
                        ]),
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
                              maxLength: 1,
                              style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900),
                              decoration:
                                  const InputDecoration(counterText: ''),
                              onChanged: (v) {
                                if (v.isNotEmpty && i < 5) {
                                  _otpFocus[i + 1].requestFocus();
                                } else if (v.isEmpty && i > 0) {
                                  _otpFocus[i - 1].requestFocus();
                                }
                              },
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                        signup
                            ? 'معاينة بس — ما فيش رسالة حقيقية ولا حساب يتنشأ فعلياً. رمز التجربة 123456'
                            : 'معاينة بس — ما فيش رسالة حقيقية. رمز التجربة 123456',
                        style: const TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 13,
                            color: PandaColors.mutedText)),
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
                      onPressed: _resendIn == 0 && !_busy ? _send : null,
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
