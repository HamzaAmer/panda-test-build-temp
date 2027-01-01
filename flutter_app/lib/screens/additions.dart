import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../l10n.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../widgets/otp_slots.dart';
import '../data/demo_data.dart';
import '../widgets/panda_map.dart';
import 'final_pages.dart';
import 'gaps.dart';
import 'orders_screen.dart';
import 'courier_entry.dart' show AtlasCourierIcon;

/// Preview additions approved by Hamza 2026-12-30, matching the web
/// preview as closely as feasible in demo UI. Everything here is demo
/// data labelled as preview; real wiring is TODO(codex) for ChatGPT.
/// Model: NO platform warehouses — stores own stock/prep/packaging,
/// courier picks up from the store directly to the customer.

Widget _stars(int value, {double size = 18}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
              size: size,
              color: i < value ? PandaColors.amber : PandaColors.border),
      ],
    );

// ---------------------------------------------------------------------------
// Store ratings + comments (customer rates store, writes comment)
// ---------------------------------------------------------------------------

class StoreRatingsSection extends StatefulWidget {
  const StoreRatingsSection({super.key, required this.storeName});
  final String storeName;
  @override
  State<StoreRatingsSection> createState() => _StoreRatingsSectionState();
}

class _StoreRatingsSectionState extends State<StoreRatingsSection> {
  final _reviews = <(String, int, String, String?)>[
    (
      'أحمد من طرابلس',
      5,
      'تعامل راقي والتغليف ممتاز، وصلني في وقته.',
      'شكراً لثقتك، نورتنا.'
    ),
    ('سارة', 4, 'المنتج مطابق للوصف، الرد تأخر شوية بس تمام.', null),
  ];
  String _filter = tr('الكل');
  final _helpful = <String>{};
  final _rateTags = <String>{};
  bool _ratePhoto = false;
  final _reported = <String>{};

  @override
  Widget build(BuildContext context) {
    // TODO(codex): ratings table, one per completed order x target
    // (store separate from product/delivery), store reply, abusive
    // moderation, helpful/report, photo, distribution from real data.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'تقييمات الزبائن للمتجر'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text('4.8', style: priceStyle(size: 34)),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _stars(5),
                        const Text('612 تقييم'),
                      ],
                    ),
                  ]),
                  const SizedBox(height: 12),
                  for (final (label, frac) in [
                    ('5 نجوم', 0.82),
                    ('4 نجوم', 0.12),
                    ('3 نجوم', 0.04),
                    ('نجمتين', 0.01),
                    ('نجمة', 0.01),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(children: [
                        SizedBox(width: 64, child: Text(label)),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: frac,
                            color: PandaColors.amber,
                            backgroundColor: PandaColors.softBlue,
                          ),
                        ),
                      ]),
                    ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, children: [
                    for (final t in [
                      'التعامل 4.9',
                      'سرعة الرد 4.7',
                      'التغليف 4.8',
                      'مطابقة الوصف 4.8'
                    ])
                      Chip(label: Text(t)),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, children: [
                    for (final f in [tr('الكل'), 'الأحدث', 'الأعلى', 'مع صور'])
                      ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  PandaTapButton(
                    label: tr('قيّم المتجر'),
                    icon: PhosphorIcons.star(PhosphorIconsStyle.fill),
                    onPressed: () => _rateSheet(context),
                  ),
                ],
              ),
            ),
          ),
        ),
        for (final (name, stars, comment, reply) in _reviews)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Card(
              child: ListTile(
                leading: Icon(
                    PhosphorIcons.userCircle(PhosphorIconsStyle.duotone),
                    size: 36,
                    color: PandaColors.deep),
                title: Row(children: [
                  Expanded(child: Text(name)),
                  _stars(stars, size: 14),
                ]),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(comment),
                    if (reply != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('رد المتجر: $reply',
                            style: const TextStyle(
                                color: PandaColors.deep,
                                fontWeight: FontWeight.w600)),
                      ),
                    Row(children: [
                      TextButton.icon(
                        onPressed: () => setState(() => _helpful.add(name)),
                        icon: Icon(PhosphorIcons.thumbsUp(), size: 16),
                        label: Text(
                            _helpful.contains(name) ? 'شكراً لرأيك' : 'مفيد'),
                      ),
                      TextButton.icon(
                        onPressed: () => setState(() => _reported.add(name)),
                        icon: Icon(PhosphorIcons.flag(), size: 16),
                        label: Text(
                            _reported.contains(name) ? 'وصل بلاغك' : 'بلاغ'),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _rateSheet(BuildContext context) {
    var stars = 5;
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: AtlasMotion.sheetStyle,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => Padding(
          padding: const EdgeInsets.all(12),
          child: GlassSurface(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('قيّم ${widget.storeName}',
                    style: Theme.of(sheet).textTheme.titleLarge),
                const Text(
                    'تقييم المتجر منفصل عن المنتج والتوصيل، مرة وحدة لكل طلب مكتمل وتقدر تعدّله.'),
                const SizedBox(height: 12),
                Row(children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      onPressed: () => setSheet(() => stars = i),
                      icon: Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                          size: 34,
                          color: i <= stars
                              ? PandaColors.amber
                              : PandaColors.border),
                    ),
                ]),
                StatefulBuilder(builder: (context, setTags) {
                  return Wrap(spacing: 8, children: [
                    for (final t in ['تعامل راقي', 'تغليف ممتاز', 'رد سريع'])
                      FilterChip(
                          label: Text(t),
                          selected: _rateTags.contains(t),
                          onSelected: (v) => setTags(() =>
                              v ? _rateTags.add(t) : _rateTags.remove(t))),
                  ]);
                }),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'اكتب تعليقك على المتجر',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await attachPhotoSheet(sheet, 'صورة للتقييم');
                    if (ok) setSheet(() => _ratePhoto = true);
                  },
                  icon: Icon(PhosphorIcons.camera()),
                  label: Text(_ratePhoto ? 'الصورة مرفقة' : 'صورة اختيارية'),
                ),
                const SizedBox(height: 12),
                PandaTapButton(
                  label: tr('انشر التقييم'),
                  // TODO(codex): insert rating, update aggregate live.
                  onPressed: () {
                    setState(() => _reviews.insert(0, (
                          'أنت',
                          stars,
                          controller.text.isEmpty
                              ? 'تجربة ممتازة.'
                              : controller.text,
                          null
                        )));
                    Navigator.of(sheet).pop();
                  },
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
// Customer tracking: real-map placeholder + courier contact after pickup
// ---------------------------------------------------------------------------

class CustomerTrackingSection extends StatelessWidget {
  const CustomerTrackingSection({super.key});
  @override
  Widget build(BuildContext context) =>
      const SizedBox(height: 640, child: TrackingBody());
}

// ---------------------------------------------------------------------------
// Gaps: OTP, address pin, notifications, support, search filters, privacy
// ---------------------------------------------------------------------------

class OtpLoginScreen extends StatefulWidget {
  const OtpLoginScreen({super.key});
  @override
  State<OtpLoginScreen> createState() => _OtpLoginScreenState();
}

class _OtpLoginScreenState extends State<OtpLoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _sent = false;
  String? _error;
  @override
  Widget build(BuildContext context) {
    // TODO(codex): Supabase Auth phone OTP, rate limit, secure session.
    return Scaffold(
      appBar: AppBar(title: Text(tr('تسجيل الدخول'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('أهلاً بيك في ATLAS',
            style: Theme.of(context).textTheme.headlineSmall),
        const Text('دخولك برقم هاتفك ورمز تأكيد يوصلك برسالة.'),
        SizedBox(height: 20),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
              labelText: 'رقم الهاتف',
              hintText: '09xxxxxxxx',
              errorText: _error,
              border: OutlineInputBorder()),
        ),
        SizedBox(height: 14),
        PandaTapButton(
          label: _sent ? 'عاود إرسال الرمز' : 'ابعت رمز التأكيد',
          onPressed: () {
            if (_phone.text.trim().length < 9) {
              setState(() => _error = 'اكتب رقم هاتف ليبي صحيح');
              return;
            }
            setState(() {
              _sent = true;
              _error = null;
            });
          },
        ),
        if (_sent) ...[
          SizedBox(height: 16),
          Text('انبعت الرمز لرقمك.'),
          SizedBox(height: 12),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
                labelText: 'رمز التأكيد', border: OutlineInputBorder()),
          ),
          PandaTapButton(
            label: 'تأكيد الدخول',
            onPressed: () {
              if (_code.text.trim().length < 4) {
                setState(() => _error = 'اكتب رمز التأكيد كامل');
                return;
              }
              Navigator.of(context).pop();
            },
          ),
        ],
      ]),
    );
  }
}

/// Delegates to the final preview-exact page (v-address-pin).
class AddressPinScreen extends StatelessWidget {
  AddressPinScreen({super.key});
  @override
  Widget build(BuildContext context) => AtlasAddressPinScreen();
}

/// Delegates to the final preview-exact page (v-notifications).
class NotificationsScreen extends StatelessWidget {
  NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => AtlasNotificationsScreen();
}

/// Delegates to the final preview-exact page (v-support).
class SupportScreen extends StatelessWidget {
  SupportScreen({super.key, this.roleLabel});
  final String? roleLabel;
  @override
  Widget build(BuildContext context) =>
      AtlasSupportScreen(roleLabel: roleLabel);
}

/// Delegates to the final preview-exact page (v-privacy).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) => const AtlasPrivacyScreen();
}

// ---------------------------------------------------------------------------
// Checkout extras + cancel/return (cart/orders)
// ---------------------------------------------------------------------------

class CheckoutExtrasSection extends StatefulWidget {
  const CheckoutExtrasSection({super.key});
  @override
  State<CheckoutExtrasSection> createState() => _CheckoutExtrasSectionState();
}

class _CheckoutExtrasSectionState extends State<CheckoutExtrasSection> {
  @override
  Widget build(BuildContext context) {
    // TODO(codex): Libya payment provider in writing + legal review
    // before real payment; failed payment retry without duplicate
    // order (idempotency); fee/time from settings, no invented policy.
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(PhosphorIcons.mapPin(), color: PandaColors.deep),
              title: const Text('التوصيل إلى: حي الأندلس، طرابلس'),
              subtitle: const Text('دبوس العنوان محفوظ'),
              trailing: TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AddressPinScreen())),
                child: const Text('غيّر'),
              ),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(tr('رسوم التوصيل')), Text('تظهر قبل التأكيد')],
            ),
            const SizedBox(height: 6),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text('وقت التوصيل المتوقع'), Text('اليوم')],
            ),
            const SizedBox(height: 6),
            const Text('الدفع: إلكتروني أو كاش عند الاستلام'),
          ],
        ),
      ),
    );
  }
}

class CancelReturnSection extends StatefulWidget {
  const CancelReturnSection({super.key});
  @override
  State<CancelReturnSection> createState() => _CancelReturnSectionState();
}

class _CancelReturnSectionState extends State<CancelReturnSection> {
  String? _done;
  Future<void> _form(String kind) async {
    String? reason;
    final note = TextEditingController();
    await demoSheet(
      context,
      StatefulBuilder(builder: (sheet, setSheet) {
        return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sheetTitle(sheet, kind, 'القواعد والمهل تظهر قبل التأكيد'),
              choiceChips([
                'غيّرت رأيي',
                'طلبت بالغلط',
                'المنتج ما يناسبنيش',
                'سبب ثاني'
              ], reason, (v) => setSheet(() => reason = v)),
              const SizedBox(height: 12),
              demoField(note, 'ملاحظة (اختيارية)', maxLines: 2),
              HoldToConfirmButton(
                label: 'أكد $kind — اضغط مطولاً',
                icon: PhosphorIcons.arrowCounterClockwise(),
                onConfirmed: reason == null
                    ? null
                    : () {
                        setState(() => _done = kind);
                        Navigator.of(sheet).pop();
                      },
              ),
              SizedBox(
                  width: double.infinity,
                  child: TextButton(
                      onPressed: () => Navigator.of(sheet).pop(),
                      child: Text(tr('إلغاء')))),
            ]);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    // TODO(codex): cancel/return/refund rules by order state, deadlines
    // are Salah/Hamza settings — no invented numbers here.
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الإلغاء والإرجاع والاسترجاع',
                style: Theme.of(context).textTheme.titleMedium),
            const Text(
                'قبل تجهيز المتجر تقدر تلغي، وبعد الاستلام تفتح طلب إرجاع.'),
            const SizedBox(height: 12),
            if (_done != null)
              Chip(label: Text('انبعت طلبك: $_done'))
            else
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _form(tr('إلغاء الطلب')),
                    child: Text(tr('إلغاء الطلب')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _form('طلب إرجاع'),
                    child: const Text('طلب إرجاع'),
                  ),
                ),
              ]),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Role surfaces (courier / admin approval / store CRUD) — preview quality
// per Desing.md. Custom cards only: NO ListTile with a wide trailing
// button squeezing the text. Text gets the full card width; every Hold
// button sits full width below the text it confirms. RTL directional
// padding/positioning throughout, bottom scroll padding on every list.
// AdminApprovalSection / StoreCrudSection assume the parent scroll view
// already provides the 16 side padding (RolesScreen does).
// ---------------------------------------------------------------------------

Widget _rSectionTitle(String title, {String? chip}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(2, 20, 2, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: PandaColors.ink,
            ),
          ),
        ),
        if (chip != null) _rBadge(chip),
      ],
    ),
  );
}

Widget _rBadge(String label, {bool dark = false, Color? color}) {
  final fg = color ?? (dark ? PandaColors.sky : PandaColors.deep);
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color:
          dark ? PandaColors.sky.withValues(alpha: 0.14) : PandaColors.softBlue,
      borderRadius: BorderRadius.circular(PandaRadius.pill),
      border: Border.all(
        color:
            dark ? PandaColors.sky.withValues(alpha: 0.45) : PandaColors.border,
      ),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: fg),
    ),
  );
}

Widget _rSurface({
  required Widget child,
  EdgeInsets padding = const EdgeInsets.all(16),
}) {
  return Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: PandaColors.surface,
      borderRadius: BorderRadius.circular(PandaRadius.card),
      boxShadow: [
        BoxShadow(
          color: PandaColors.ink.withValues(alpha: 0.06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: child,
  );
}

Widget _rIconTile(IconData icon, {Color? color, Color? background}) {
  return Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: background ?? PandaColors.softBlue,
      borderRadius: BorderRadius.circular(PandaRadius.md),
    ),
    child: Icon(icon, size: 26, color: color ?? PandaColors.deep),
  );
}

// ---------------------------------------------------------------------------
// Courier workspace only: مهامي / مساري / الرسائل / أرباحي
// Element-for-element match with the approved web preview courier views
// (v-courier / v-courier-route / v-courier-msgs / v-courier-thread /
// v-courier-earnings + fail/consent/logout/delete sheets), plus the
// Agent.md workspace rule: leaving مساري during an active trip pauses
// location updates and shows «الرجوع للتوصيل» until he returns.
// Courier NEVER sees customer screens. No platform warehouses: the store
// prepares from its own stock, the courier picks up directly, returns go
// back to the same store. Customer contact unlocks only after the order
// is confirmed + paid + picked up. Hold 1.8s: accept task, pickup proof,
// delivery proof, failed delivery, return proof, location consent/revoke,
// withdraw, logout; delete account 3.0s. Everything else one tap.
// TODO(codex): courier RLS + assignment, custody photo/code verification,
// earnings/payout, OS location permission + background policy, realtime
// position only with consent + active delivery, stops on app close /
// offline / shift end / leaving the delivery screen (customer then sees
// stopped + last update), in-app call/message transport with blocking.
// ---------------------------------------------------------------------------

class CourierTabs extends StatefulWidget {
  const CourierTabs({super.key, this.onLogout, this.onDeleteAccount});

  /// PAGE 5 account exits: logout hold 1.8s / delete hold 3.0s return
  /// the courier app to its entry (preview resetToEntry).
  final VoidCallback? onLogout;
  final VoidCallback? onDeleteAccount;
  @override
  State<CourierTabs> createState() => _CourierTabsState();
}

class _CourierTabsState extends State<CourierTabs> {
  int _tab = 0;
  // Preview initial state: approved courier rides home offline and
  // not yet consented; consent -> available -> connecting -> online.
  bool _available = false;
  bool _consented = false;
  bool _online = false;
  bool _connecting = false;
  bool _barHidden = false;
  double _lastTasksScroll = 0;
  Timer? _statusTimer;
  Timer? _declineTimer;

  /// Agent.md: leaving مساري during an active trip pauses location.
  bool _paused = false;

  /// active | failed | delivered | returned
  String _delivery = 'active';
  String? _thread; // customer | store
  DateTime _lastUpdate = DateTime.now();

  final _threadInput = TextEditingController();
  final _threadFocus = FocusNode();
  final _threadScroll = ScrollController();

  final _threadMsgs = <String, List<(String, bool)>>{
    'customer': [
      ('سلام، أنا المندوب واستلمت طلبك من المتجر.', true),
      ('تمام، نستنى فيك عند العمارة. الباب الرئيسي مفتوح.', false),
      ('تمام، قربت نوصل. خلي رمز التسليم جاهز عندك.', true),
    ],
    'store': [
      ('سلام، الطرد جاهز عند الكاشير ورمز الاستلام مع الموظف.', false),
      ('تمام، أنا في الطريق للمتجر.', true),
    ],
    'support': [
      ('أهلاً بيك في دعم أطـــلـــس، كيف نقدروا نعاونوك؟', false),
    ],
  };

  @override
  void initState() {
    super.initState();
    _threadFocus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _threadInput.dispose();
    _threadFocus.dispose();
    _threadScroll.dispose();
    _stopSlots.dispose();
    _statusTimer?.cancel();
    _declineTimer?.cancel();
    super.dispose();
  }

  bool get _activeTask => _delivery == 'active' || _delivery == 'failed';

  String get _lastUpdateLabel {
    final h12 = _lastUpdate.hour % 12 == 0 ? 12 : _lastUpdate.hour % 12;
    final m = _lastUpdate.minute.toString().padLeft(2, '0');
    final ap = _lastUpdate.hour < 12 ? 'ص' : 'م';
    return '$h12:$m $ap';
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg,
            style: const TextStyle(
                fontFamily: 'Thmanyah', fontSize: 14, height: 1.65)),
        backgroundColor: const Color(0xFF1A222E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: PandaColors.sky.withValues(alpha: 0.45)),
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ));
  }

  void _goTab(int i) {
    setState(() {
      _barHidden = false;
      _lastTasksScroll = 0;
      _overlay = null;
      if (_tab == 1 && i != 1 && _activeTask) {
        // Leaving مساري mid-trip: location pauses (Agent.md), the
        // return-to-delivery banner appears on the other tabs.
        _paused = true;
        _lastUpdate = DateTime.now();
      }
      if (i == 1) _paused = false;
      _tab = i;
      if (i == 3) _earnCountKey++;
      if (i != 2) {
        _thread = null;
      }
    });
    if (_paused && i != 1) {
      _toast('طلعت من شاشة التوصيل — توقف تحديث موقعك مؤقتاً، والزبون يشوف '
          'حالة التوقف وآخر تحديث. اضغط «الرجوع للتوصيل» باش يكمل.');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Language segment (PAGE 5 account) flips the whole layout
    // RTL/LTR and every tr() string + directional arrow mirrors.
    return ValueListenableBuilder<String>(
      valueListenable: atlasLanguage,
      builder: (_, lang, __) => Directionality(
        textDirection: lang == 'en' ? TextDirection.ltr : TextDirection.rtl,
        child: Column(
          children: [
            Expanded(
              child: _overlay == 'stop'
                  ? _stopPage()
                  : _overlay == 'returning'
                      ? _returningPage()
                      : _overlay == 'done'
                          ? _donePage()
                          : _overlay == 'account'
                              ? _accountPage()
                              : IndexedStack(
                                  index: _tab,
                                  children: [
                                    _tasks(),
                                    _route(),
                                    _messages(),
                                    _earnings()
                                  ],
                                ),
            ),
            if ((_overlay == null || _overlay == 'account') &&
                (_roundActive || _failedIdx != null))
              _backToRoundBtn(),
            if (_paused && _activeTask && _tab != 1 && _overlay == null)
              _returnBanner(),
            if (!(_tab == 2 && _thread != null && _overlay == null))
              _courierBar(),
          ],
        ),
      ),
    );
  }

  /// زر الرجوع للتوصيل + paused-location note (Agent.md workspace spec).
  Widget _returnBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: PandaColors.ink,
          borderRadius: BorderRadius.circular(PandaRadius.lg),
          boxShadow: [
            BoxShadow(
              color: PandaColors.sky.withValues(alpha: 0.30),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
                    size: 24, color: PandaColors.sky),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('توقف تحديث موقعك مؤقتاً',
                          style: TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(
                        'طلعت من شاشة التوصيل وعندك رحلة نشطة، فوقف تحديث '
                        'موقعك. الزبون يشوف حالة التوقف وآخر تحديث '
                        '$_lastUpdateLabel، بلا حركة وهمية.',
                        style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.65,
                            color: Color(0xFFB9CBD8)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            PandaTapButton(
              label: 'الرجوع للتوصيل',
              icon: PhosphorIcons.navigationArrow(PhosphorIconsStyle.fill),
              backgroundColor: PandaColors.sky,
              foregroundColor: PandaColors.ink,
              onPressed: () => _goTab(1),
            ),
          ],
        ),
      ),
    );
  }

  /// GNav expanding pill (preview final): floating glass, active tab
  /// icon+label in sky pill, others icon-only, amber messages badge,
  /// no tap frame; hides on scroll down, returns on scroll up.
  Widget _courierBar() {
    final tabs = <(String, IconData)>[
      (tr('مهامي'), PhosphorIcons.listChecks()),
      (tr('مساري'), PhosphorIcons.mapPin()),
      (tr('الرسائل'), PhosphorIcons.chatCircle()),
      (tr('أرباحي'), PhosphorIcons.wallet()),
    ];
    final active = _overlay == 'account' ? 0 : _tab;
    return AnimatedSize(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: _barHidden
          ? const SizedBox(width: double.infinity, height: 0)
          : Container(
              color: PandaColors.ink,
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xE00F141B),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.11)),
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 40,
                          offset: const Offset(0, 16)),
                    ],
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    for (var i = 0; i < tabs.length; i++)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _goTab(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 340),
                          curve: Curves.easeOutCubic,
                          height: 48,
                          constraints: const BoxConstraints(minWidth: 52),
                          padding: EdgeInsets.symmetric(
                              horizontal: active == i ? 17 : 13),
                          decoration: BoxDecoration(
                              color: active == i
                                  ? PandaColors.sky
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(99),
                              boxShadow: active == i
                                  ? [
                                      BoxShadow(
                                          color: PandaColors.sky
                                              .withValues(alpha: 0.30),
                                          blurRadius: 22,
                                          offset: const Offset(0, 8))
                                    ]
                                  : null),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Stack(clipBehavior: Clip.none, children: [
                              Icon(tabs[i].$2,
                                  size: 23,
                                  color: active == i
                                      ? const Color(0xFF052231)
                                      : const Color(0xFFA8BCCB)),
                              if (i == 2)
                                PositionedDirectional(
                                  top: -8,
                                  end: -11,
                                  child: Container(
                                    constraints: const BoxConstraints(
                                        minWidth: 18, minHeight: 18),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    decoration: BoxDecoration(
                                        color: const Color(0xFFFFC24B),
                                        borderRadius: BorderRadius.circular(99),
                                        border: Border.all(
                                            color: const Color(0xFF0F141B),
                                            width: 2)),
                                    alignment: Alignment.center,
                                    child: const Text('2',
                                        style: TextStyle(
                                            fontFamily: 'Thmanyah',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            height: 1.2,
                                            color: Color(0xFF3A2A00))),
                                  ),
                                ),
                            ]),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 340),
                              curve: Curves.easeOutCubic,
                              child: active == i
                                  ? Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                          start: 7),
                                      child: Text(tabs[i].$1,
                                          style: const TextStyle(
                                              fontFamily: 'Thmanyah',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              height: 1.65,
                                              color: Color(0xFF052231))),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ]),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
    );
  }

  // --- shared preview primitives (sizes/colors from preview CSS) ---------

  // --- مهامي (PAGE 2, approved preview scr-tasks) -------------------------
  // Map-first header + sheet: greeting/status, availability morph card,
  // today earnings + week bars + 4 metrics, grouped scheduled round
  // (wage/distance/time before accept, stops in order, cash separate),
  // return task. No excess/internal text. أطـــلـــس stretched everywhere.

  bool _returnAccepted = false;
  bool _roundAccepted = false;
  bool _roundDeclined = false;

  // --- PAGE 3: route + stop execution (approved preview scr-route /
  // scr-stop / scr-returning / scr-done). One grouped round, stops in
  // order: pickup photo+code, delivery cash 584 / prepaid, customer
  // code verify (courier never sees the code), contact only after
  // pickup, failed -> return to same store, live heading pill.
  String? _overlay; // stop | returning | done | account
  int _stopIdx = 0;
  bool _stopPhoto = false;
  bool _cashGot = false;
  int _cashTotal = 0;
  int? _failedIdx;
  int _failReason = 1;
  String _stopErr = '';
  bool _roundDone = false;
  bool _stopCodeOk = false;
  bool _stopBusy = false;
  int _codeShake = 0;
  int _cashShake = 0;
  int? _cashRecordedIdx;
  late final _stopSlots = OtpSlots(4, onChanged: () {
    if (mounted) {
      setState(() {
        _stopErr = '';
        _stopCodeOk = false;
      });
    }
  }, onFocusChanged: (_) {
    if (mounted) setState(() {});
  });
  List<TextEditingController> get _stopCodeC => _stopSlots.controllers;
  List<FocusNode> get _stopCodeF => _stopSlots.focusNodes;

  static const _roundStops = <(bool, String, String, String, String?)>[
    (
      true,
      'متجر النور للإلكترونيات',
      'استلام السماعات + طرد باب بن غشير',
      '5:05',
      null
    ),
    (true, 'دار الأناقة', 'استلام حقيبة الجلد + طرد عين زارة', '5:20', null),
    (
      false,
      'زبون — باب بن غشير',
      'قرب جزيرة الدوران، عمارة 4',
      '5:45',
      'مدفوع إلكترونياً'
    ),
    (
      false,
      'زبون — حي الأندلس · طلب مجمع',
      'سماعات + حقيبة — حي الأندلس',
      '6:15',
      'تحصيل كاش · 584 د.ل'
    ),
    (
      false,
      'زبون — عين زارة',
      'طريق الشوك، عمارة النور',
      '6:45',
      'مدفوع إلكترونياً'
    ),
  ];
  bool get _roundActive => _roundAccepted && !_roundDone;
  String get _stopCode => _stopCodeC.map((c) => c.text).join();

  Widget _payPill(String label, IconData icon, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: fg.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (label == 'مدفوع إلكترونياً')
            AtlasCheckIcon(size: 13, color: fg)
          else
            Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(tr(label),
              style: TextStyle(
                  fontFamily: 'Thmanyah',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  height: 1.65,
                  color: fg)),
        ]),
      );

  /// Round numbers ticket row (preview .round-nums): wage first in
  /// green, distance/time beside it, perforated divider above.
  Widget _roundNums() {
    Widget cell(String value, String label, {bool wage = false}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
              borderRadius: BorderRadius.circular(16)),
          child: Column(children: [
            Text(value,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: wage ? 21 : 17,
                    fontWeight: FontWeight.w900,
                    height: 1.5,
                    color: wage ? const Color(0xFF3DDC97) : Colors.white)),
            Text(tr(label),
                style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 11,
                    height: 1.65,
                    color: Color(0xFFA8BCCB))),
          ]),
        );
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 6),
      padding: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
          border:
              Border(top: BorderSide(color: Color(0x5963C6F1), width: 1.5))),
      child: Row(children: [
        Expanded(
            flex: 5, child: cell('+35 ${tr('د.ل')}', 'أجر الجولة', wage: true)),
        const SizedBox(width: 8),
        Expanded(flex: 4, child: cell('11.8 ${tr('كم')}', 'مسافة الجولة')),
        const SizedBox(width: 8),
        Expanded(flex: 4, child: cell('95 ${tr('دقيقة')}', 'وقت الجولة')),
      ]),
    );
  }

  Widget _tasks() {
    const panel = Color(0xFF131922);
    const line = Color(0x12FFFFFF);
    const muted = Color(0xFFA8BCCB);
    const good = Color(0xFF3DDC97);
    const warnC = Color(0xFFFFC24B);
    final reduced = MediaQuery.disableAnimationsOf(context);
    TextStyle h(double s, [Color c = Colors.white]) => TextStyle(
        fontFamily: 'Thmanyah',
        fontSize: s,
        fontWeight: FontWeight.w900,
        height: 1.5,
        color: c);
    TextStyle m(double s) => TextStyle(
        fontFamily: 'Thmanyah', fontSize: s, height: 1.7, color: muted);
    Widget card(Widget child, {Color? bg, Color? bd, Gradient? grad}) =>
        AnimatedContainer(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              color: grad == null ? (bg ?? panel) : null,
              gradient: grad,
              border: Border.all(color: bd ?? line),
              borderRadius: BorderRadius.circular(24)),
          child: child,
        );
    Widget pill(String t, IconData? ic, Color fg, Color bg) => Container(
          constraints: const BoxConstraints(minHeight: 28),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration:
              BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (ic != null) ...[
              Icon(ic, size: 14, color: fg),
              const SizedBox(width: 6)
            ],
            Text(tr(t),
                style: TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.65,
                    color: fg)),
          ]),
        );
    Widget mapTag(String t, IconData ic, Color icColor) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
              color: const Color(0xC708141D),
              border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
              borderRadius: BorderRadius.circular(99)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(ic, size: 14, color: icColor),
            const SizedBox(width: 5),
            Text(tr(t),
                style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    height: 1.65,
                    color: Colors.white)),
          ]),
        );
    final status = _connecting
        ? ('جارٍ الاتصال…', warnC)
        : _online
            ? ('متصل الآن', good)
            : ('غير متصل', Colors.white);
    return Container(
      color: PandaColors.ink,
      child: Column(children: [
        // Map-first header (302) overlapped by the sheet (-34).
        SizedBox(
          height: 268,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 302,
              child: Stack(fit: StackFit.expand, children: [
                Image.asset('assets/images/tripoli-route.png',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0.16, -0.16),
                    errorBuilder: (_, __, ___) =>
                        const ColoredBox(color: Color(0xFF0A2E42))),
                const DecoratedBox(
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                      Color(0xB304121C),
                      Colors.transparent,
                      Colors.transparent,
                      Color(0xEB0A0D11)
                    ],
                            stops: [
                      0,
                      0.36,
                      0.62,
                      1
                    ]))),
                const CustomPaint(painter: _TasksRoutePainter()),
                LayoutBuilder(builder: (_, box) {
                  return Stack(children: [
                    Positioned(
                        left: box.maxWidth * 0.09,
                        top: 302 * 0.61,
                        child: mapTag('استلام', PhosphorIcons.storefront(),
                            PandaColors.sky)),
                    Positioned(
                        right: box.maxWidth * 0.06,
                        top: 302 * 0.25,
                        child: mapTag('تسليم', PhosphorIcons.house(), good)),
                    Positioned(
                      left: box.maxWidth * 0.37,
                      top: 302 * 0.45,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: reduced ? 0 : 1),
                        duration: const Duration(milliseconds: 2600),
                        curve: Curves.easeInOut,
                        builder: (_, v, child) => Transform.translate(
                            offset:
                                Offset(0, -4 * math.sin(v * math.pi * 2).abs()),
                            child: child),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: PandaColors.sky, width: 3),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    blurRadius: 28,
                                    offset: const Offset(0, 12))
                              ]),
                          child: Icon(PhosphorIcons.truck(),
                              size: 30, color: PandaColors.deep),
                        ),
                      ),
                    ),
                  ]);
                }),
                PositionedDirectional(
                    top: 18,
                    start: 18,
                    end: 18,
                    child: Row(children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.35)),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.45),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10))
                            ]),
                        child: const ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                            child: AtlasCourierIcon(size: 48)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(tr('سلام، أحمد'),
                                style: h(23).copyWith(shadows: [
                                  Shadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.6),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2))
                                ])),
                            Text(tr('مندوب معتمد — طرابلس'),
                                style: const TextStyle(
                                    fontFamily: 'Thmanyah',
                                    fontSize: 12.5,
                                    height: 1.75,
                                    color: Color(0xFFD9F2FF))),
                          ])),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _overlay = 'account'),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                              color: const Color(0x9908141D),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.26))),
                          child: Icon(PhosphorIcons.user(),
                              size: 21, color: Colors.white),
                        ),
                      ),
                    ])),
                PositionedDirectional(
                  bottom: 46,
                  start: 18,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 34),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                        color: const Color(0xC708141D),
                        border: Border.all(
                            color: _connecting
                                ? warnC.withValues(alpha: 0.55)
                                : _online
                                    ? good.withValues(alpha: 0.55)
                                    : Colors.white.withValues(alpha: 0.26)),
                        borderRadius: BorderRadius.circular(99)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                              color: status.$2, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 140),
                        child: Text(tr(status.$1),
                            key: ValueKey(status.$1),
                            style: TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                height: 1.65,
                                color: status.$2)),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
          ]),
        ),
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
                color: PandaColors.ink,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                      color: Color(0x80000000),
                      blurRadius: 40,
                      offset: Offset(0, -16))
                ]),
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n is ScrollUpdateNotification) {
                  final y = n.metrics.pixels;
                  final dy = y - _lastTasksScroll;
                  if (dy.abs() >= 6) {
                    _lastTasksScroll = y;
                    final nearBottom = y + n.metrics.viewportDimension >=
                        n.metrics.maxScrollExtent +
                            n.metrics.viewportDimension -
                            28;
                    final hide = !(y < 48 || nearBottom || dy < 0) && y > 96;
                    if (hide != _barHidden) {
                      setState(() => _barHidden = hide);
                    }
                  }
                }
                return false;
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 104),
                children: [
                  Center(
                      child: Container(
                          width: 44,
                          height: 5,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.24),
                              borderRadius: BorderRadius.circular(99)))),
                  // Availability morph card.
                  card(
                      Row(children: [
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(tr('متاح للشغل'),
                                  style: h(17).copyWith(
                                      fontWeight: FontWeight.w700,
                                      height: 1.6)),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 150),
                                child: Text(
                                    tr(_available
                                        ? 'متاح — المهام توصلك هنا'
                                        : 'مش متاح — ما توصلكش مهام'),
                                    key: ValueKey(_available),
                                    style: m(13)),
                              ),
                            ])),
                        Semantics(
                          button: true,
                          toggled: _available,
                          label: tr('متاح للشغل'),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _toggleAvail,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              width: 64,
                              height: 38,
                              decoration: BoxDecoration(
                                  color: _connecting
                                      ? warnC
                                      : _available
                                          ? good
                                          : const Color(0xFF26303D),
                                  borderRadius: BorderRadius.circular(99),
                                  boxShadow: _available
                                      ? [
                                          BoxShadow(
                                              color:
                                                  good.withValues(alpha: 0.26),
                                              blurRadius: 20,
                                              offset: const Offset(0, 8))
                                        ]
                                      : null),
                              child: Stack(children: [
                                AnimatedPositionedDirectional(
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.easeOutCubic,
                                  top: 4,
                                  start: _available ? 30 : 4,
                                  child: Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.4),
                                                blurRadius: 12,
                                                offset: const Offset(0, 4))
                                          ])),
                                ),
                              ]),
                            ),
                          ),
                        ),
                      ]),
                      bd: _connecting
                          ? warnC.withValues(alpha: 0.45)
                          : _online
                              ? good.withValues(alpha: 0.45)
                              : line,
                      grad: _online
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [good.withValues(alpha: 0.10), panel],
                              stops: const [0, 0.62])
                          : null),
                  // Today earnings + week bars + metrics.
                  card(Column(children: [
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(tr('أرباح اليوم'), style: m(13)),
                                Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      CountUpText(
                                          value: 68 + (_roundDone ? 35 : 0),
                                          style: h(37)),
                                      const SizedBox(width: 6),
                                      Text(tr('د.ل'),
                                          style: const TextStyle(
                                              fontFamily: 'Thmanyah',
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              height: 1.65,
                                              color: PandaColors.sky)),
                                    ]),
                                Text.rich(
                                    TextSpan(children: [
                                      TextSpan(
                                          text:
                                              '${4 + (_roundDone ? 3 : 0)} ${tr('رحلات اليوم')} · ${tr('كاش محصّل')}: '),
                                      TextSpan(
                                          text: '$_cashTotal ${tr('د.ل')}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w900,
                                              color: warnC)),
                                    ]),
                                    style: m(13)),
                              ])),
                          Column(children: [
                            SizedBox(
                              height: 50,
                              child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    for (var i = 0; i < 7; i++) ...[
                                      if (i > 0) const SizedBox(width: 5),
                                      TweenAnimationBuilder<double>(
                                        tween: Tween(
                                            begin: reduced ? 1 : 0, end: 1),
                                        duration: Duration(
                                            milliseconds: 600 + i * 50),
                                        curve: Curves.easeOutBack,
                                        builder: (_, v, __) => Container(
                                            width: 9,
                                            height: 50 *
                                                [
                                                  38,
                                                  55,
                                                  46,
                                                  72,
                                                  62,
                                                  88,
                                                  100
                                                ][i] /
                                                100 *
                                                v.clamp(0, 1),
                                            decoration: BoxDecoration(
                                                gradient: i < 2
                                                    ? null
                                                    : const LinearGradient(
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                        colors: [
                                                            PandaColors.sky,
                                                            PandaColors.deep
                                                          ]),
                                                color: i < 2
                                                    ? PandaColors.sky
                                                        .withValues(alpha: 0.28)
                                                    : null,
                                                borderRadius:
                                                    BorderRadius.circular(99))),
                                      ),
                                    ],
                                  ]),
                            ),
                            const SizedBox(height: 5),
                            Text(tr('أرباح الأسبوع'),
                                style: m(11).copyWith(height: 1.65)),
                          ]),
                        ]),
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.only(top: 16),
                      decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: line))),
                      child: Row(children: [
                        for (var i = 0; i < 4; i++)
                          Expanded(
                              child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                                border: i == 0
                                    ? null
                                    : const BorderDirectional(
                                        start: BorderSide(color: line))),
                            child: Column(children: [
                              Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Icon(
                                      [
                                        PhosphorIcons.target(),
                                        PhosphorIcons.lightning(),
                                        PhosphorIcons.star(
                                            PhosphorIconsStyle.fill),
                                        PhosphorIcons.clock()
                                      ][i],
                                      size: i == 2 ? 18 : 19,
                                      color: i == 2 ? warnC : PandaColors.sky)),
                              Text(['96%', '98%', '4.9', '5.5'][i],
                                  textDirection: TextDirection.ltr,
                                  style: h(16.5)),
                              Text(
                                  tr([
                                    'نسبة القبول',
                                    'الالتزام بالوقت',
                                    'تقييمك',
                                    'ساعات الشغل'
                                  ][i]),
                                  textAlign: TextAlign.center,
                                  style: m(11).copyWith(height: 1.65)),
                            ]),
                          )),
                      ]),
                    ),
                  ])),
                  // Grouped scheduled round / states.
                  if (_roundDeclined)
                    card(
                        Column(children: [
                          Container(
                              width: 66,
                              height: 66,
                              margin: const EdgeInsets.only(bottom: 13),
                              decoration: BoxDecoration(
                                  color:
                                      PandaColors.sky.withValues(alpha: 0.13),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                      color: PandaColors.sky
                                          .withValues(alpha: 0.22))),
                              child: Icon(PhosphorIcons.calendar(),
                                  size: 30, color: PandaColors.sky)),
                          Text(tr('ما فيش مهمة توا'),
                              style: h(17).copyWith(
                                  fontWeight: FontWeight.w700, height: 1.6)),
                          Text(
                              tr('خليك متاح، وأول مهمة قريبة منك حتطلع هنا بأرباحها ومسافتها قبل ما تقبل.'),
                              textAlign: TextAlign.center,
                              style: m(13)),
                        ]),
                        bg: panel)
                  else if (_roundDone)
                    card(Column(children: [
                      Container(
                          width: 66,
                          height: 66,
                          margin: const EdgeInsets.only(bottom: 13),
                          decoration: BoxDecoration(
                              color: good.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                  color: good.withValues(alpha: 0.4))),
                          child: const AtlasCheckIcon(size: 30, color: good)),
                      Text(tr('تمت الرحلة'),
                          style: h(17).copyWith(
                              fontWeight: FontWeight.w700, height: 1.6)),
                      Text(
                          tr('يعطيك الصحة! أرباح الرحلة تزادت في أرباحي، وعنوان الزبون اختفى من عندك.'),
                          textAlign: TextAlign.center,
                          style: m(13)),
                    ]))
                  else if (_roundAccepted)
                    card(
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                    child: Text(tr('جولتك شغالة'),
                                        style: h(17).copyWith(
                                            fontWeight: FontWeight.w700,
                                            height: 1.6))),
                                pill('${_stopIdx + 1} / 5', null, good,
                                    good.withValues(alpha: 0.13)),
                              ]),
                              _segs(),
                              Text(tr('الوقفة الجاية'), style: m(13)),
                              Text(
                                  '${tr(_roundStops[_stopIdx.clamp(0, 4)].$2)} · ${_roundStops[_stopIdx.clamp(0, 4)].$4}',
                                  style: h(17).copyWith(
                                      fontWeight: FontWeight.w700,
                                      height: 1.6)),
                              Text(tr(_roundStops[_stopIdx.clamp(0, 4)].$3),
                                  style: m(13)),
                              _payBadge(_roundStops[_stopIdx.clamp(0, 4)]),
                              const SizedBox(height: 14),
                              FilledButton(
                                  onPressed: () => setState(() => _overlay =
                                      _failedIdx != null
                                          ? 'returning'
                                          : 'stop'),
                                  style: FilledButton.styleFrom(
                                      backgroundColor: PandaColors.sky,
                                      foregroundColor: const Color(0xFF052231),
                                      minimumSize: const Size.fromHeight(54),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(99))),
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(tr('كمّل الجولة'),
                                            style: const TextStyle(
                                                fontFamily: 'Thmanyah',
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                height: 1.6)),
                                        const SizedBox(width: 8),
                                        Icon(forwardCaretIcon(), size: 18),
                                      ])),
                            ]),
                        bd: PandaColors.sky.withValues(alpha: 0.38),
                        grad: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0x330A6C8F), panel],
                            stops: [0, 0.58]))
                  else
                    card(
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                pill(
                                    'جولة مجدولة',
                                    PhosphorIcons.calendar(),
                                    PandaColors.sky,
                                    PandaColors.sky.withValues(alpha: 0.13)),
                                const Spacer(),
                                pill('5 الوقفات بالترتيب', null, muted,
                                    Colors.white.withValues(alpha: 0.08)),
                              ]),
                              const SizedBox(height: 10),
                              Text(tr('غداً · 5:00 – 8:00 مساءً'),
                                  style: h(23).copyWith(height: 1.5)),
                              const SizedBox(height: 3),
                              Text(
                                  tr('استلام من متجرين وتوصيل لثلاثة زبائن، منهم طلب مجمع برسوم توصيل واحدة.'),
                                  style: m(13)),
                              _roundNums(),
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 14, 0, 10),
                                  child: Text(tr('الوقفات بالترتيب'),
                                      style: h(14, muted).copyWith(
                                          fontWeight: FontWeight.w700,
                                          height: 1.6))),
                              _stopsList(upcoming: true),
                              Container(
                                  margin:
                                      const EdgeInsets.fromLTRB(0, 6, 0, 14),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 15, vertical: 13),
                                  decoration: BoxDecoration(
                                      color: warnC.withValues(alpha: 0.09),
                                      border: Border.all(
                                          color: warnC.withValues(alpha: 0.35)),
                                      borderRadius: BorderRadius.circular(18)),
                                  child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                            padding:
                                                const EdgeInsets.only(top: 2),
                                            child: Icon(PhosphorIcons.money(),
                                                size: 19, color: warnC)),
                                        const SizedBox(width: 10),
                                        Expanded(
                                            child: Text(
                                                tr(
                                                    'أجر الجولة 35 د.ل في أرباحك، وكاش الطلب المجمع 584 د.ل تحصّله من الزبون ويتسجل بروحه.'),
                                                style: const TextStyle(
                                                    fontFamily: 'Thmanyah',
                                                    fontSize: 13,
                                                    height: 1.75,
                                                    color: Color(0xFFFFE9BC)))),
                                      ])),
                              if (!_consented)
                                Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 15, vertical: 14),
                                    decoration: BoxDecoration(
                                        color: warnC.withValues(alpha: 0.10),
                                        border: Border.all(
                                            color:
                                                warnC.withValues(alpha: 0.4)),
                                        borderRadius:
                                            BorderRadius.circular(18)),
                                    child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(PhosphorIcons.lock(),
                                              size: 20, color: warnC),
                                          const SizedBox(width: 11),
                                          Expanded(
                                              child: Text.rich(
                                                  TextSpan(children: [
                                                    TextSpan(
                                                        text:
                                                            '${tr('فعّل روحك الأول')}\n',
                                                        style: const TextStyle(
                                                            fontWeight:
                                                                FontWeight
                                                                    .w900)),
                                                    TextSpan(
                                                        text: tr(
                                                            'وافق على مشاركة الموقع وفعّل الإتاحة باش توصلك المهام.')),
                                                  ]),
                                                  style: const TextStyle(
                                                      fontFamily: 'Thmanyah',
                                                      fontSize: 13.5,
                                                      height: 1.75,
                                                      color:
                                                          Color(0xFFFFE9BC)))),
                                        ]))
                              else if (!_available)
                                Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Text(
                                        tr('فعّل «متاح للشغل» الأول باش تقبل الجولة.'),
                                        style: m(13))),
                              FilledButton(
                                  onPressed: () {
                                    if (!_consented) {
                                      _consentSheet();
                                    } else if (!_available) {
                                      _toast(tr(
                                          'فعّل «متاح للشغل» الأول باش تقبل الجولة.'));
                                    } else {
                                      _acceptRoundSheet();
                                    }
                                  },
                                  style: FilledButton.styleFrom(
                                      backgroundColor: PandaColors.sky,
                                      foregroundColor: const Color(0xFF052231),
                                      minimumSize: const Size.fromHeight(54),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(99))),
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const AtlasCheckIcon(
                                            size: 20, color: Color(0xFF052231)),
                                        const SizedBox(width: 8),
                                        Text(tr('اقبل الجولة'),
                                            style: const TextStyle(
                                                fontFamily: 'Thmanyah',
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                height: 1.6)),
                                      ])),
                              const SizedBox(height: 10),
                              OutlinedButton(
                                  onPressed: () {
                                    setState(() => _roundDeclined = true);
                                    _toast(tr(
                                        'تمام، رفضت المهمة — حتوصلك غيرها وانت متاح.'));
                                    _declineTimer?.cancel();
                                    _declineTimer =
                                        Timer(const Duration(seconds: 6), () {
                                      if (mounted && _roundDeclined) {
                                        setState(() => _roundDeclined = false);
                                      }
                                    });
                                  },
                                  style: OutlinedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1A222E),
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(color: line),
                                      minimumSize: const Size.fromHeight(54),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(99))),
                                  child: Text(tr('مش مناسبة، ارفض'),
                                      style: const TextStyle(
                                          fontFamily: 'Thmanyah',
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          height: 1.6))),
                            ]),
                        bd: PandaColors.sky.withValues(alpha: 0.38),
                        grad: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0x330A6C8F), panel],
                            stops: [0, 0.58])),
                  // Return task (separate from failed delivery).
                  CustomPaint(
                    foregroundPainter:
                        _DashedRRectPainter(warnC.withValues(alpha: 0.45), 24),
                    child: card(Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                        color: warnC.withValues(alpha: 0.13),
                                        borderRadius:
                                            BorderRadius.circular(16)),
                                    child: Icon(PhosphorIcons.arrowUUpLeft(),
                                        size: 24, color: warnC)),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(tr('مهمة استرجاع'),
                                          style: h(17).copyWith(
                                              fontWeight: FontWeight.w700,
                                              height: 1.6)),
                                      Text(
                                          tr('غداً 10:00 صباحاً — استلم مرتجعاً من زبون في حي الأندلس وسلّمه لمتجر النور.'),
                                          style: m(13)),
                                      const SizedBox(height: 6),
                                      _payPill('أجرها 12 د.ل',
                                          PhosphorIcons.money(), warnC),
                                    ])),
                              ]),
                          const SizedBox(height: 13),
                          OutlinedButton(
                              onPressed:
                                  _returnAccepted ? null : _returnTaskSheet,
                              style: OutlinedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1A222E),
                                  foregroundColor: Colors.white,
                                  disabledForegroundColor: muted,
                                  side: const BorderSide(color: line),
                                  minimumSize: const Size.fromHeight(50),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(99))),
                              child: Text(
                                  tr(_returnAccepted
                                      ? 'مقبول — يطلع لك في وقته'
                                      : 'اقبل الاسترجاع'),
                                  style: const TextStyle(
                                      fontFamily: 'Thmanyah',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      height: 1.6))),
                        ])),
                  ),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }

  // --- task actions --------------------------------------------------------

  void _goOnline() {
    _statusTimer?.cancel();
    setState(() {
      _connecting = true;
      _online = false;
    });
    final reduced = MediaQuery.disableAnimationsOf(context);
    _statusTimer = Timer(Duration(milliseconds: reduced ? 0 : 620), () {
      if (!mounted || !_available) return;
      setState(() {
        _connecting = false;
        _online = true;
        _lastUpdate = DateTime.now();
      });
    });
  }

  void _setOffline() {
    _statusTimer?.cancel();
    _connecting = false;
    _online = false;
  }

  void _toggleAvail() {
    if (!_consented) {
      _consentSheet();
      return;
    }
    setState(() {
      _available = !_available;
      _online = false;
      if (_available) _lastUpdate = DateTime.now();
    });
    if (_available) {
      _goOnline();
    } else {
      setState(_setOffline);
    }
    _toast(tr(_available
        ? 'تفعّلت — المهام القريبة حتوصلك هنا.'
        : 'طفيت الإتاحة — مشاركة موقعك وقفت.'));
  }

  void _acceptRoundSheet() {
    _eSheet(Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _eSheetHead('تأكيد قبول الجولة',
              'غداً 5:00 – 8:00 مساءً · استلامان وثلاثة تسليمات · الأجر 35 د.ل · تحصيل كاش 584 د.ل.'),
          const SizedBox(height: 16),
          _roundNums(),
          const SizedBox(height: 16),
          _eSkyBtn('تمام، اقبل الجولة', () {
            Navigator.of(context).pop();
            setState(() {
              _roundAccepted = true;
              _stopIdx = 0;
              _stopPhoto = false;
              _cashGot = false;
              _overlay = 'stop';
            });
            _toast(tr('قبلت الجولة — أول خطوة: استلم من متجر النور.'));
          }, check: true),
          const SizedBox(height: 10),
          _eDarkBtn('إلغاء', () => Navigator.of(context).pop()),
        ]));
  }

  void _returnTaskSheet() {
    _eSheet(Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _eSheetHead('استرجاع من الزبون',
              'تستلم الطرد من الزبون وتوصله لمتجر النور غداً 10:00 صباحاً.'),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                color: const Color(0xFF131922),
                border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
                borderRadius: BorderRadius.circular(24)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                      color: PandaColors.sky.withValues(alpha: 0.13),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: PandaColors.sky.withValues(alpha: 0.45),
                          width: 1.5)),
                  child: Icon(PhosphorIcons.arrowUUpLeft(),
                      size: 18, color: PandaColors.sky)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(tr('مهمة استرجاع'), style: _ph(15.5)),
                    Text(
                        tr('غداً 10:00 صباحاً — استلم مرتجعاً من زبون في حي الأندلس وسلّمه لمتجر النور.'),
                        style: _pm(12.5)),
                    const SizedBox(height: 6),
                    _payPill('أجرها 12 د.ل', PhosphorIcons.money(),
                        const Color(0xFFFFC24B)),
                  ])),
            ]),
          ),
          const SizedBox(height: 16),
          _eSkyBtn('تمام، اقبل الاسترجاع', () {
            Navigator.of(context).pop();
            setState(() => _returnAccepted = true);
            _toast(tr('قبلت الاسترجاع — حيطلع لك غداً 10:00 صباحاً.'));
          }, check: true),
          const SizedBox(height: 10),
          _eDarkBtn('إلغاء', () => Navigator.of(context).pop()),
        ]));
  }

  // --- PAGE 3: مساري + الوقفة (approved preview scr-route / scr-stop /
  // scr-returning / scr-done) -------------------------------------------
  // Dark surface, real Tripoli map, stops in order with done/current
  // states; stop execution one at a time: pickup photo + store code,
  // delivery cash 584 recorded separately / prepaid note, customer
  // code verified (never shown to courier), contact after pickup
  // only, failed delivery -> return to the same store, live heading
  // pill on delivery stops. Hold 1.8s: confirm delivery, confirm
  // return. Pickup confirm / cash / photo / accept: one tap.

  static const _pPanel = Color(0xFF131922);
  static const _pPanel2 = Color(0xFF1A222E);
  static const _pLine = Color(0x12FFFFFF);
  static const _pMuted = Color(0xFF9DB4C6);
  static const _pGood = Color(0xFF3DDC97);
  static const _pWarn = Color(0xFFFFC24B);
  static const _pBad = Color(0xFFFF6B6B);

  TextStyle _ph(double s,
          [Color c = Colors.white, FontWeight w = FontWeight.w900]) =>
      TextStyle(
          fontFamily: 'Thmanyah',
          fontSize: s,
          fontWeight: w,
          height: 1.55,
          color: c);
  TextStyle _pm(double s) => TextStyle(
      fontFamily: 'Thmanyah', fontSize: s, height: 1.65, color: _pMuted);

  Widget _pCard(Widget child) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: _pPanel,
            border: Border.all(color: _pLine),
            borderRadius: BorderRadius.circular(24)),
        child: child,
      );

  Widget _payBadge((bool, String, String, String, String?) st) {
    final (label, fg, icon) = st.$1
        ? ('استلام', PandaColors.sky, PhosphorIcons.package())
        : st.$5!.contains('كاش')
            ? (st.$5!, _pWarn, PhosphorIcons.money())
            : (st.$5!, _pGood, null);
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: fg.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon == null)
          AtlasCheckIcon(size: 13, color: fg)
        else
          Icon(icon, size: 13, color: fg),
        const SizedBox(width: 4),
        Text(tr(label),
            style: TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                height: 1.55,
                color: fg)),
      ]),
    );
  }

  /// Stops list (.rstop): rail icon + dashed line, title/area/pay, time.
  Widget _stopsList({bool upcoming = false}) {
    return Column(children: [
      for (var i = 0; i < _roundStops.length; i++)
        Builder(builder: (_) {
          final st = _roundStops[i];
          final active = _roundActive || _failedIdx != null;
          final done = _roundDone || (active && i < _stopIdx);
          final cur = active && i == _stopIdx;
          final next = upcoming && i == 0;
          final fg = st.$1 ? PandaColors.sky : _pGood;
          return StaggeredEntrance(
              index: i,
              child: Opacity(
                opacity: done ? 0.55 : 1,
                child: IntrinsicHeight(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: (done ? _pGood : fg)
                                  .withValues(alpha: done ? 0.2 : 0.13),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: fg.withValues(alpha: 0.45),
                                  width: 1.5),
                              boxShadow: cur
                                  ? [
                                      BoxShadow(
                                          color: PandaColors.sky
                                              .withValues(alpha: 0.18),
                                          spreadRadius: 5)
                                    ]
                                  : null,
                            ),
                            child: done
                                ? const AtlasCheckIcon(size: 18, color: _pGood)
                                : Icon(
                                    st.$1
                                        ? PhosphorIcons.storefront()
                                        : PhosphorIcons.house(),
                                    size: 18,
                                    color: fg),
                          ),
                          if (i < _roundStops.length - 1)
                            const Expanded(
                                child: CustomPaint(
                                    size: Size(2, double.infinity),
                                    painter: _DashedLinePainter())),
                        ]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(0, 3, 0, 17),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Flexible(
                                        child:
                                            Text(tr(st.$2), style: _ph(15.5))),
                                    if (cur || next) ...[
                                      const SizedBox(width: 7),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                            color: PandaColors.sky,
                                            borderRadius:
                                                BorderRadius.circular(99)),
                                        child: Text(tr('الخطوة الجاية'),
                                            style: const TextStyle(
                                                fontFamily: 'Thmanyah',
                                                fontSize: 11,
                                                fontWeight: FontWeight.w900,
                                                height: 1.55,
                                                color: Color(0xFF052231))),
                                      ),
                                    ],
                                  ]),
                                  Text(tr(st.$3), style: _pm(12.5)),
                                  _payBadge(st),
                                ]),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(st.$4,
                              style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  height: 1.55,
                                  color: Colors.white)),
                        ),
                      ]),
                ),
              ));
        }),
    ]);
  }

  Widget _segs() => Padding(
        padding: const EdgeInsets.fromLTRB(0, 10, 0, 18),
        child: Row(children: [
          for (var i = 0; i < _roundStops.length; i++)
            Expanded(
                child: Container(
                    height: 6,
                    margin: EdgeInsetsDirectional.only(
                        end: i < _roundStops.length - 1 ? 6 : 0),
                    decoration: BoxDecoration(
                        color: i < _stopIdx
                            ? _pGood
                            : i == _stopIdx
                                ? PandaColors.sky
                                : Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(99)))),
        ]),
      );

  Widget _pTopBar(String title, {VoidCallback? onBack, String? titleText}) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 10),
        child: Row(children: [
          if (onBack != null) ...[
            InkWell(
              onTap: onBack,
              customBorder: const CircleBorder(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: _pPanel2,
                    shape: BoxShape.circle,
                    border: Border.all(color: _pLine)),
                child: Icon(backArrowIcon(), size: 20, color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(child: Text(titleText ?? tr(title), style: _ph(27))),
        ]),
      );

  Widget _skyBtn(String label, Widget? icon, VoidCallback? onTap) =>
      FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
            backgroundColor: PandaColors.sky,
            foregroundColor: const Color(0xFF052231),
            minimumSize: const Size.fromHeight(54),
            elevation: 6,
            shadowColor: PandaColors.sky.withValues(alpha: 0.24),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) ...[icon, const SizedBox(width: 8)],
          Flexible(
              child: Text(tr(label),
                  style: const TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.6))),
        ]),
      );

  Widget _darkBtn(String label, IconData icon, VoidCallback onTap,
          {double height = 54}) =>
      OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
            backgroundColor: _pPanel2,
            foregroundColor: Colors.white,
            side: const BorderSide(color: _pLine),
            minimumSize: Size.fromHeight(height),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 19),
          const SizedBox(width: 8),
          Flexible(
              child: Text(tr(label),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      height: 1.6))),
        ]),
      );

  /// Floating «ارجع للجولة» while a round/return is active away from it.
  Widget _backToRoundBtn() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
        child: _skyBtn(
            'ارجع للجولة',
            Icon(PhosphorIcons.path(), size: 20),
            () => setState(
                () => _overlay = _failedIdx != null ? 'returning' : 'stop')),
      );

  /// Bottom bar hides scrolling down, returns scrolling up / at top /
  /// near bottom (preview bindBarScroll on every .scroll).
  Widget _barScroll(Widget child) => _BarScrollHide(
      onHide: (hide) {
        if (hide != _barHidden && mounted) {
          setState(() => _barHidden = hide);
        }
      },
      child: child);

  /// Reading-start edge swipe back (right in Arabic, left in English)
  /// beside the visible back button, same rule as courier entry.
  Widget _edgeBack(Widget child, VoidCallback onBack) {
    var drag = 0.0;
    return Stack(children: [
      child,
      PositionedDirectional(
        start: 0,
        top: 0,
        bottom: 0,
        width: 24,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: (_) => drag = 0,
          onHorizontalDragUpdate: (d) => drag += d.delta.dx,
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            final rtl = Directionality.of(context) == TextDirection.rtl;
            final passed =
                rtl ? (drag < -56 || v < -420) : (drag > 56 || v > 420);
            if (passed) onBack();
          },
        ),
      ),
    ]);
  }

  /// Preview shakeEl: short horizontal shake on a failed confirm.
  Widget _shake(int tick, Widget child) {
    if (tick == 0 || MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(tick),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 340),
      builder: (_, t, c) => Transform.translate(
          offset: Offset(math.sin(t * math.pi * 4) * 7 * (1 - t), 0), child: c),
      child: child,
    );
  }

  // --- مساري (scr-route) ----------------------------------------------------

  Widget _route() {
    final active = _roundActive || _failedIdx != null;
    return Container(
      color: PandaColors.ink,
      child: _barScroll(ListView(padding: EdgeInsets.zero, children: [
        _pTopBar('مساري'),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 104),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                tr(active
                    ? 'مسار رحلتك الحالية في طرابلس.'
                    : 'ما عندكش رحلة نشطة توا — أول ما تقبل مهمة يطلع مسارها هنا.'),
                style: _pm(13)),
            const SizedBox(height: 14),
            // Real Tripoli map + route (OSM), pickup/drop pins, courier
            // marker travelling only while heading to the current stop.
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                  color: const Color(0xFF10151C),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: _pLine)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: PandaMap(
                    height: 382,
                    stale: !active,
                    moving: active,
                    courierRoute: true),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 0, 2, 12),
              child: RichText(
                  text: const TextSpan(
                      style: TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 11,
                          height: 1.65,
                          color: _pMuted),
                      children: [
                    TextSpan(text: '© OpenStreetMap contributors, '),
                    TextSpan(
                        text: 'Map Data Legal Notices',
                        style: TextStyle(color: PandaColors.sky)),
                  ])),
            ),
            _pCard(Column(children: [
              Row(children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                      color: PandaColors.sky.withValues(alpha: 0.13),
                      border: Border.all(
                          color: PandaColors.sky.withValues(alpha: 0.22)),
                      borderRadius: BorderRadius.circular(18)),
                  child: Icon(PhosphorIcons.path(),
                      size: 24, color: PandaColors.sky),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(tr('الوصول المتوقع'), style: _pm(13)),
                      Text(tr('بعد 14 دقيقة تقريباً'),
                          style: _ph(16, Colors.white, FontWeight.w700)),
                    ])),
                OutlinedButton(
                  onPressed: () => _toast(tr('تابع موقعي')),
                  style: OutlinedButton.styleFrom(
                      backgroundColor: _pPanel2,
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: _pLine),
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99))),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(PhosphorIcons.crosshair(), size: 18),
                    const SizedBox(width: 7),
                    Text(tr('ارجع لموقعي'),
                        style: const TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            height: 1.55)),
                  ]),
                ),
              ]),
              const SizedBox(height: 16),
              _stopsList(),
            ])),
          ]),
        ),
      ])),
    );
  }

  // --- الوقفة (scr-stop) ----------------------------------------------------

  void _clearStopCode() {
    for (final c in _stopCodeC) {
      c.clear();
    }
    _stopErr = '';
    _stopCodeOk = false;
  }

  void _advanceStop() {
    setState(() {
      _stopIdx++;
      _stopPhoto = false;
      _cashGot = false;
      _failedIdx = null;
      _clearStopCode();
      if (_stopIdx >= _roundStops.length) {
        _roundDone = true;
        if (!_roundPaid) {
          // Wage 35 lands in أرباحي; the 584 cash stays recorded
          // separately (preview finishRound + tx rows).
          _roundPaid = true;
          _balance += 35;
        }
        _overlay = 'done';
      } else {
        _overlay = 'stop';
      }
    });
    _toast(tr(_roundDone
        ? 'كملت الجولة كلها — يعطيك الصحة!'
        : 'تمت الوقفة — الخطوة الجاية تبان توا.'));
  }

  void _confirmStopPickup() {
    if (_stopBusy) return;
    if (!_stopPhoto || _stopCode.length != 4) {
      setState(() {
        _stopErr = tr('صوّر الطرد واكتب رمز الاستلام الصحيح الأول.');
        _codeShake++;
      });
      return;
    }
    _succeedStop();
  }

  /// Code boxes turn green, then the next stop shows (preview
  /// morph-success 380–420ms; instant under reduced motion).
  void _succeedStop() {
    setState(() {
      _stopCodeOk = true;
      _stopBusy = true;
    });
    final delay = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 400);
    Future.delayed(delay, () {
      if (!mounted) return;
      _stopBusy = false;
      _advanceStop();
    });
  }

  void _confirmStopDelivery() {
    if (_stopBusy) return;
    final st = _roundStops[_stopIdx];
    final isCash = st.$5 != null && st.$5!.contains('كاش');
    // Cash first, then code/photo (preview doAction order).
    if (isCash && !_cashGot) {
      setState(() {
        _stopErr = tr('استلم الكاش وسجّله الأول قبل إغلاق التسليم.');
        _cashShake++;
      });
      return;
    }
    if (_stopCode.length != 4 && !_stopPhoto) {
      setState(() {
        _stopErr = tr('اكتب رمز الزبون الصحيح أو صوّر الطرد الأول.');
        _codeShake++;
      });
      return;
    }
    if (isCash && _cashRecordedIdx != _stopIdx) {
      _cashRecordedIdx = _stopIdx;
      _cashTotal += 584;
    }
    _succeedStop();
  }

  void _failedSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF151B24),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                    child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.26),
                            borderRadius: BorderRadius.circular(99)))),
                const SizedBox(height: 18),
                Text(tr('علاش تعذّر التسليم؟'), style: _ph(21)),
                const SizedBox(height: 8),
                Text(
                    tr('اختار السبب، والطرد يرجع معاك لنفس المتجر، وبعدها تكمّل باقي وقفات الجولة.'),
                    style: _pm(14)),
                const SizedBox(height: 16),
                for (var n = 1; n <= 3; n++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () => setSheet(() => _failReason = n),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 54),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 15),
                        decoration: BoxDecoration(
                            color: _failReason == n
                                ? PandaColors.sky.withValues(alpha: 0.10)
                                : _pPanel2,
                            border: Border.all(
                                color:
                                    _failReason == n ? PandaColors.sky : _pLine,
                                width: 1.5),
                            borderRadius: BorderRadius.circular(18)),
                        child: Row(children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: _failReason == n
                                        ? PandaColors.sky
                                        : _pMuted,
                                    width: 2)),
                            child: _failReason == n
                                ? Center(
                                    child: Container(
                                        width: 11,
                                        height: 11,
                                        decoration: const BoxDecoration(
                                            color: PandaColors.sky,
                                            shape: BoxShape.circle)))
                                : null,
                          ),
                          const SizedBox(width: 11),
                          Text(
                              tr([
                                'الزبون ما ردش',
                                'العنوان غلط أو ناقص',
                                'الزبون رفض الاستلام'
                              ][n - 1]),
                              style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  height: 1.65,
                                  color: Colors.white)),
                        ]),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                HoldToConfirmButton(
                  label: tr('أكّد الرجوع للمتجر'),
                  hint: tr('اضغط مطوّلاً'),
                  showIcon: false,
                  backgroundColor: PandaColors.sky,
                  foregroundColor: const Color(0xFF052231),
                  fillColor: const Color(0xFF06222F).withValues(alpha: 0.28),
                  holdDuration: const Duration(milliseconds: 1800),
                  height: 54,
                  onConfirmed: () {
                    Navigator.of(sheet).pop();
                    setState(() {
                      _failedIdx = _stopIdx;
                      _overlay = 'returning';
                      _clearStopCode();
                    });
                  },
                ),
                const SizedBox(height: 10),
                _darkBtn('إلغاء', PhosphorIcons.x(),
                    () => Navigator.of(sheet).pop()),
              ]),
        ),
      ),
    );
  }

  Widget _stopPage() {
    final st = _roundStops[_stopIdx.clamp(0, _roundStops.length - 1)];
    final isPickup = st.$1;
    final isCash = !isPickup && st.$5 != null && st.$5!.contains('كاش');
    return Container(
      color: PandaColors.ink,
      child: _edgeBack(
          _barScroll(ListView(padding: EdgeInsets.zero, children: [
            _pTopBar(isPickup ? 'استلام من المتجر' : 'تسليم للزبون',
                onBack: () => setState(() => _overlay = null)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 104),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                        text: TextSpan(style: _pm(13), children: [
                      TextSpan(text: '${tr('الوقفة')} '),
                      TextSpan(text: '${_stopIdx + 1}', style: _ph(13)),
                      TextSpan(
                          text:
                              ' ${tr('من')} ${_roundStops.length} · ${st.$4}'),
                    ])),
                    _segs(),
                    _pCard(Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                  color:
                                      PandaColors.sky.withValues(alpha: 0.13),
                                  border: Border.all(
                                      color: PandaColors.sky
                                          .withValues(alpha: 0.22)),
                                  borderRadius: BorderRadius.circular(18)),
                              child: Icon(
                                  isPickup
                                      ? PhosphorIcons.storefront()
                                      : PhosphorIcons.house(),
                                  size: 24,
                                  color: PandaColors.sky),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(tr(st.$2),
                                      style: _ph(
                                          17, Colors.white, FontWeight.w700)),
                                  Text(tr(st.$3), style: _pm(13)),
                                  _payBadge(st),
                                ])),
                          ]),
                          if (!isPickup) ...[
                            const SizedBox(height: 13),
                            // Live heading: customer map opens only while the
                            // courier heads to this customer (PRD).
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                  color: _pGood.withValues(alpha: 0.14),
                                  border: Border.all(
                                      color: _pGood.withValues(alpha: 0.45)),
                                  borderRadius: BorderRadius.circular(99)),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const _LiveDot(),
                                    const SizedBox(width: 7),
                                    Text(
                                        '${tr('الوصول المتوقع')} · ${tr('بعد 14 دقيقة تقريباً')}',
                                        style: const TextStyle(
                                            fontFamily: 'Thmanyah',
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            height: 1.65,
                                            color: _pGood)),
                                  ]),
                            ),
                            const SizedBox(height: 13),
                            Row(children: [
                              Expanded(
                                  child: _darkBtn(
                                      'راسل الزبون', PhosphorIcons.chatCircle(),
                                      height: 50, () {
                                setState(() => _overlay = null);
                                _openThread('customer');
                              })),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: _darkBtn(
                                      'اتصال داخل التطبيق',
                                      PhosphorIcons.phone(),
                                      height: 50,
                                      () => _toast(tr(
                                          'الاتصال داخل التطبيق — رقمك ورقم الزبون ما يبانوش لبعضكم.')))),
                            ]),
                          ],
                        ])),
                    if (isCash)
                      _shake(
                          _cashShake,
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [
                                  _pWarn.withValues(alpha: 0.18),
                                  _pWarn.withValues(alpha: 0.05)
                                ]),
                                border: Border.all(
                                    color: _pWarn.withValues(alpha: 0.5)),
                                borderRadius: BorderRadius.circular(24)),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tr('حصّل من الزبون كاش'),
                                      style: const TextStyle(
                                          fontFamily: 'Thmanyah',
                                          fontSize: 13,
                                          height: 1.7,
                                          color: Color(0xFFFFE9BC))),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text('584',
                                                  style: _ph(35, _pWarn)),
                                              const SizedBox(width: 6),
                                              Text(tr('د.ل'),
                                                  style: _ph(17, _pWarn,
                                                      FontWeight.w700)),
                                            ])),
                                  ),
                                  OutlinedButton(
                                    onPressed: () =>
                                        setState(() => _cashGot = !_cashGot),
                                    style: OutlinedButton.styleFrom(
                                        backgroundColor: _cashGot
                                            ? _pGood.withValues(alpha: 0.16)
                                            : _pWarn.withValues(alpha: 0.16),
                                        foregroundColor: _cashGot
                                            ? _pGood
                                            : const Color(0xFFFFE9BC),
                                        side: BorderSide(
                                            color: (_cashGot ? _pGood : _pWarn)
                                                .withValues(alpha: 0.55),
                                            width: 1.5),
                                        minimumSize: const Size.fromHeight(54),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(99))),
                                    child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (_cashGot)
                                            const AtlasCheckIcon(
                                                size: 20, color: _pGood)
                                          else
                                            Icon(PhosphorIcons.money(),
                                                size: 20,
                                                color: const Color(0xFFFFE9BC)),
                                          const SizedBox(width: 9),
                                          Text(
                                              tr(_cashGot
                                                  ? 'استلمت الكاش وسجّلته'
                                                  : 'حصّل من الزبون كاش'),
                                              style: const TextStyle(
                                                  fontFamily: 'Thmanyah',
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w700,
                                                  height: 1.6)),
                                        ]),
                                  ),
                                ]),
                          ))
                    else if (!isPickup)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 15),
                        decoration: BoxDecoration(
                            color: _pGood.withValues(alpha: 0.09),
                            border: Border.all(
                                color: _pGood.withValues(alpha: 0.4)),
                            borderRadius: BorderRadius.circular(18)),
                        child: Row(children: [
                          const AtlasCheckIcon(size: 22, color: _pGood),
                          const SizedBox(width: 11),
                          Expanded(
                              child: Text(
                                  tr(
                                      'مدفوع إلكترونياً بالكامل — ما تحصّل شي من الزبون، سلّم وخلاص.'),
                                  style: const TextStyle(
                                      fontFamily: 'Thmanyah',
                                      fontSize: 14,
                                      height: 1.75,
                                      color: Colors.white))),
                        ]),
                      ),
                    // Photo proof (dashed -> done green).
                    InkWell(
                      onTap: () => setState(() => _stopPhoto = true),
                      borderRadius: BorderRadius.circular(20),
                      child: CustomPaint(
                        foregroundPainter: _stopPhoto
                            ? null
                            : _DashedRRectPainter(
                                PandaColors.sky.withValues(alpha: 0.5), 20,
                                width: 1.5),
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 78),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 22),
                          decoration: BoxDecoration(
                              color: _stopPhoto
                                  ? _pGood.withValues(alpha: 0.07)
                                  : PandaColors.sky.withValues(alpha: 0.05),
                              border: _stopPhoto
                                  ? Border.all(
                                      color: _pGood.withValues(alpha: 0.55),
                                      width: 1.5)
                                  : null,
                              borderRadius: BorderRadius.circular(20)),
                          child: Column(children: [
                            AnimatedScale(
                              scale: _stopPhoto ? 1 : 0.92,
                              duration: const Duration(milliseconds: 380),
                              curve: Curves.easeOutBack,
                              child: _stopPhoto
                                  ? const AtlasCheckIcon(
                                      size: 25, color: _pGood)
                                  : Icon(PhosphorIcons.camera(),
                                      size: 25, color: PandaColors.sky),
                            ),
                            const SizedBox(height: 6),
                            Text(
                                tr(_stopPhoto
                                    ? 'تم تصوير الطرد'
                                    : isPickup
                                        ? 'صوّر الطرد عند الاستلام'
                                        : 'صوّر الطرد عند التسليم'),
                                style: TextStyle(
                                    fontFamily: 'Thmanyah',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.7,
                                    color:
                                        _stopPhoto ? _pGood : PandaColors.sky)),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(tr(isPickup ? 'رمز الاستلام من المتجر' : 'رمز الزبون'),
                        style: const TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            height: 1.75,
                            color: Color(0xFFC9E6F5))),
                    const SizedBox(height: 8),
                    _shake(
                        _codeShake,
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < 4; i++) ...[
                                  if (i > 0) const SizedBox(width: 9),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    curve: Curves.easeOutBack,
                                    transform: Matrix4.translationValues(
                                        0, _stopCodeF[i].hasFocus ? -2 : 0, 0),
                                    width: 56,
                                    height: 64,
                                    child: TextField(
                                      controller: _stopCodeC[i],
                                      focusNode: _stopCodeF[i],
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      maxLength: 4,
                                      style: const TextStyle(
                                          fontFamily: 'Thmanyah',
                                          fontSize: 26,
                                          fontWeight: FontWeight.w900,
                                          height: 1.55,
                                          color: Colors.white),
                                      decoration: InputDecoration(
                                        counterText: '',
                                        filled: true,
                                        fillColor: _stopCodeOk
                                            ? _pGood.withValues(alpha: 0.1)
                                            : _stopCodeC[i].text.isEmpty
                                                ? Colors.white
                                                    .withValues(alpha: 0.05)
                                                : PandaColors.sky
                                                    .withValues(alpha: 0.14),
                                        contentPadding: EdgeInsets.zero,
                                        border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            borderSide: BorderSide(
                                                color: PandaColors.sky
                                                    .withValues(alpha: 0.4),
                                                width: 1.5)),
                                        enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            borderSide: BorderSide(
                                                color: _stopCodeOk
                                                    ? _pGood
                                                    : _stopCodeC[i].text.isEmpty
                                                        ? PandaColors.sky
                                                            .withValues(
                                                                alpha: 0.4)
                                                        : PandaColors.sky,
                                                width: 1.5)),
                                        focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            borderSide: BorderSide(
                                                color: _stopCodeOk
                                                    ? _pGood
                                                    : PandaColors.sky,
                                                width: 1.5)),
                                      ),
                                      onTap: () => _stopSlots.handleTap(i),
                                      onChanged: (v) =>
                                          _stopSlots.handleChanged(i, v),
                                    ),
                                  ),
                                ],
                              ]),
                        )),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 2, 0, 10),
                      child: SizedBox(
                        height: 22,
                        child: Text(_stopErr,
                            style: const TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 13.5,
                                height: 1.65,
                                color: Color(0xFFFF9B9B))),
                      ),
                    ),
                    if (isPickup) ...[
                      _skyBtn(
                          'أكّد الاستلام',
                          const AtlasCheckIcon(
                              size: 20, color: Color(0xFF052231)),
                          _confirmStopPickup),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 14),
                        decoration: BoxDecoration(
                            color: PandaColors.sky.withValues(alpha: 0.09),
                            border: Border.all(
                                color: PandaColors.sky.withValues(alpha: 0.4)),
                            borderRadius: BorderRadius.circular(18)),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(PhosphorIcons.lock(),
                                  size: 20, color: PandaColors.sky),
                              const SizedBox(width: 11),
                              Expanded(
                                  child: RichText(
                                      text: TextSpan(
                                          style: const TextStyle(
                                              fontFamily: 'Thmanyah',
                                              fontSize: 13.5,
                                              height: 1.75,
                                              color: Color(0xFFD9F2FF)),
                                          children: [
                                    TextSpan(
                                        text:
                                            '${tr('التواصل مع الزبون مقفل توا')}\n',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w900)),
                                    TextSpan(
                                        text: tr(
                                            'ينفتح بعد ما يتأكد الطلب ويندفع وتستلم الطرد — وبعدها داخل التطبيق بس، بلا أرقام شخصية.')),
                                  ]))),
                            ]),
                      ),
                    ] else ...[
                      HoldToConfirmButton(
                        label: tr('أكّد التسليم'),
                        hint: tr('اضغط مطوّلاً'),
                        showIcon: false,
                        backgroundColor: PandaColors.sky,
                        foregroundColor: const Color(0xFF052231),
                        fillColor:
                            const Color(0xFF06222F).withValues(alpha: 0.28),
                        holdDuration: const Duration(milliseconds: 1800),
                        height: 54,
                        onConfirmed: _confirmStopDelivery,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: _failedSheet,
                        style: OutlinedButton.styleFrom(
                            backgroundColor: _pBad.withValues(alpha: 0.12),
                            foregroundColor: const Color(0xFFFF9B9B),
                            side:
                                BorderSide(color: _pBad.withValues(alpha: 0.4)),
                            minimumSize: const Size.fromHeight(54),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99))),
                        child: Text(tr('تعذّر التسليم'),
                            style: const TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                height: 1.6)),
                      ),
                    ],
                    if (_stopIdx < _roundStops.length - 1) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 22, 0, 12),
                        child: Row(children: [
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsetsDirectional.only(
                                start: 4, end: 12),
                            decoration: BoxDecoration(
                                color: PandaColors.sky,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                      color: PandaColors.sky
                                          .withValues(alpha: 0.18),
                                      spreadRadius: 3)
                                ]),
                          ),
                          Text(tr('باقي وقفات الجولة'),
                              style: _ph(15, Colors.white, FontWeight.w700)),
                        ]),
                      ),
                      _pCard(_stopsList()),
                    ],
                  ]),
            ),
          ])),
          () => setState(() => _overlay = null)),
    );
  }

  // --- الرجوع للمتجر (scr-returning) ----------------------------------------

  Widget _returningPage() {
    final storeIdx = _failedIdx == 2 ? 0 : 1;
    final store = _roundStops[storeIdx];
    return Container(
      color: PandaColors.ink,
      child: _edgeBack(
          _barScroll(ListView(padding: EdgeInsets.zero, children: [
            _pTopBar('رجّع الطرد للمتجر',
                onBack: () => setState(() => _overlay = null)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 104),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 4, 0, 15),
                      child: Text(
                          tr('امشِ لنفس المتجر وسلّم الطرد، وبعدها أكّد بالضغط المطوّل.'),
                          style: _pm(14.5)),
                    ),
                    _pCard(Row(children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                            color: PandaColors.sky.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: PandaColors.sky.withValues(alpha: 0.45),
                                width: 1.5)),
                        child: Icon(PhosphorIcons.storefront(),
                            size: 18, color: PandaColors.sky),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(tr(store.$2), style: _ph(15.5)),
                            Text(tr('نقطة الاستلام: حي الأندلس، طرابلس'),
                                style: _pm(12.5)),
                          ])),
                    ])),
                    _skyBtn('سلّمت الرجعة للمتجر', null, () {
                      _toast(tr('رجّعت الطرد للمتجر — الرحلة تسكّرت.'));
                      _advanceStop();
                    }),
                  ]),
            ),
          ])),
          () => setState(() => _overlay = null)),
    );
  }

  // --- تمت الجولة (scr-done) -------------------------------------------------

  Widget _donePage() {
    return Container(
      color: PandaColors.ink,
      child: _barScroll(ListView(padding: EdgeInsets.zero, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 90, 20, 104),
          child: Column(children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                  color: _pGood.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(color: _pGood.withValues(alpha: 0.4))),
              child: const AtlasCheckIcon(size: 44, color: _pGood),
            ),
            const SizedBox(height: 24),
            Text(tr('تمت الرحلة'), style: _ph(28)),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                  tr('يعطيك الصحة! أرباح الرحلة تزادت في أرباحي، وعنوان الزبون اختفى من عندك.'),
                  textAlign: TextAlign.center,
                  style: _pm(15)),
            ),
            const SizedBox(height: 24),
            _pCard(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('أرباح الرحلة'), style: _pm(13)),
              Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('+35', style: _ph(37, PandaColors.sky)),
                    const SizedBox(width: 6),
                    Text(tr('د.ل'),
                        style: _ph(17, PandaColors.sky, FontWeight.w700)),
                  ])),
              const SizedBox(height: 12),
              Text(tr('كاش محصّل في الجولة'), style: _pm(13)),
              Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('$_cashTotal', style: _ph(24, _pWarn)),
                    const SizedBox(width: 6),
                    Text(tr('د.ل'), style: _ph(15, _pWarn, FontWeight.w700)),
                  ])),
            ])),
            _skyBtn(
                'ارجع لمهامي',
                null,
                () => setState(() {
                      _overlay = null;
                      _tab = 0;
                    })),
          ]),
        ),
      ])),
    );
  }

  // --- PAGE 4: الرسائل (approved preview scr-msgs / scr-chat) ----------
  // Literal preview: flat thread rows (hairline dividers, no cards),
  // 52 squircle avatars, «توا» sky-tint pill / muted times; chat is
  // no-tab (bottom bar hidden), back + 46 avatar + title/sub only
  // (no call button in preview), bubbles max 80% — theirs surface-2
  // start-corner 7, mine deep gradient white text end-corner 7 —
  // composer pill + always-sky 50 send that scales when ready.
  // Numbers/links blocked with the preview toast (Arabic numerals
  // too). Edge-swipe back beside the visible back button.

  static const _mBg = Color(0xFF0A0D11);

  Widget _mAvatar(IconData icon, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: PandaColors.sky.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: PandaColors.sky.withValues(alpha: 0.22))),
        child: Icon(icon, size: size == 46 ? 22 : 23, color: PandaColors.sky),
      );

  Widget _messages() {
    if (_thread != null) return _threadView(_thread!);
    final rows = <(String, IconData, String, String, String, bool)>[
      (
        'customer',
        PhosphorIcons.user(),
        'زبون — رحلة باب بن غشير',
        'تمام، نستنى فيك عند العمارة',
        'توا',
        true
      ),
      (
        'store',
        PhosphorIcons.path(),
        'متجر النور — حي الأندلس',
        'الطرد جاهز عند الكاشير',
        '12:40',
        false
      ),
      (
        'support',
        PhosphorIcons.shield(),
        'دعم أطـــلـــس',
        'أهلاً بيك، كيف نقدروا نعاونوك؟',
        '11:05',
        false
      ),
    ];
    return Container(
      color: _mBg,
      child: _barScroll(ListView(padding: EdgeInsets.zero, children: [
        _pTopBar('الرسائل'),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 104),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                  tr('الزبون والمتجر والدعم — داخل التطبيق بس، بلا أرقام شخصية.'),
                  style: _pm(13)),
            ),
            for (var i = 0; i < rows.length; i++)
              StaggeredEntrance(
                index: i,
                child: InkWell(
                  onTap: () => _openThread(rows[i].$1),
                  highlightColor: PandaColors.sky.withValues(alpha: 0.06),
                  splashColor: PandaColors.sky.withValues(alpha: 0.06),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 76),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 15),
                    decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(color: Color(0x12FFFFFF)))),
                    child: Row(children: [
                      _mAvatar(rows[i].$2, 52),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Text(tr(rows[i].$3),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontFamily: 'Thmanyah',
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                        height: 1.6,
                                        color: Colors.white)),
                              ),
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 210),
                                child: Text(tr(rows[i].$4),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: _pm(13)),
                              ),
                            ]),
                      ),
                      const SizedBox(width: 13),
                      if (rows[i].$6)
                        Container(
                          constraints: const BoxConstraints(minHeight: 28),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                              color: PandaColors.sky.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(99)),
                          child: Text(tr(rows[i].$5),
                              style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  height: 1.55,
                                  color: PandaColors.sky)),
                        )
                      else
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(rows[i].$5, style: _pm(11.5)),
                        ),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ])),
    );
  }

  void _openThread(String key) {
    setState(() {
      _tab = 2;
      _thread = key;
      _barHidden = false;
    });
  }

  Widget _threadView(String key) {
    final (title, sub, icon) = switch (key) {
      'store' => (
          'متجر النور — حي الأندلس',
          'متجر رحلتك الحالية',
          PhosphorIcons.path()
        ),
      'support' => (
          'دعم أطـــلـــس',
          'يرد عليك فريق أطـــلـــس',
          PhosphorIcons.shield()
        ),
      _ => (
          'زبون — رحلة باب بن غشير',
          'رحلة نشطة — التواصل داخل التطبيق بس، والأرقام والروابط تتمنع',
          PhosphorIcons.user()
        ),
    };
    final msgs = _threadMsgs[key]!;
    final ready = _threadInput.text.trim().isNotEmpty;
    return _edgeBack(
      Container(
        color: _mBg,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 10),
            child: Row(children: [
              InkWell(
                onTap: () => setState(() => _thread = null),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: _pPanel2,
                      shape: BoxShape.circle,
                      border: Border.all(color: _pLine)),
                  child: Icon(backArrowIcon(), size: 20, color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              _mAvatar(icon, 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr(title),
                          style: const TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              height: 1.55,
                              color: Colors.white)),
                      Text(tr(sub), style: _pm(13)),
                    ]),
              ),
            ]),
          ),
          Expanded(
            child: ListView(
              controller: _threadScroll,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              children: [
                for (var i = 0; i < msgs.length; i++)
                  Padding(
                    padding:
                        EdgeInsets.only(bottom: i == msgs.length - 1 ? 0 : 9),
                    child: StaggeredEntrance(
                      key: ValueKey('bubble-$key-$i'),
                      index: i == 0 ? 0 : 1,
                      child: Align(
                        alignment: msgs[i].$2
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: Container(
                          constraints: BoxConstraints(
                              maxWidth: MediaQuery.sizeOf(context).width * 0.8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 12),
                          decoration: BoxDecoration(
                            color: msgs[i].$2 ? null : _pPanel2,
                            gradient: msgs[i].$2
                                ? const LinearGradient(
                                    begin: AlignmentDirectional.topStart,
                                    end: AlignmentDirectional.bottomEnd,
                                    colors: [
                                        Color(0xFF0E7FA8),
                                        PandaColors.deep
                                      ])
                                : null,
                            border: msgs[i].$2
                                ? Border.all(color: Colors.transparent)
                                : Border.all(color: _pLine),
                            borderRadius: BorderRadiusDirectional.only(
                              topStart: Radius.circular(msgs[i].$2 ? 20 : 7),
                              topEnd: Radius.circular(20),
                              bottomStart: const Radius.circular(20),
                              bottomEnd: Radius.circular(msgs[i].$2 ? 7 : 20),
                            ),
                          ),
                          child: Text(tr(msgs[i].$1),
                              style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 14.5,
                                  height: 1.75,
                                  color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
                16, 12, 16, 16 + MediaQuery.paddingOf(context).bottom),
            decoration: const BoxDecoration(
                color: Color(0xF00A0D11),
                border: Border(top: BorderSide(color: Color(0x12FFFFFF)))),
            child: Row(children: [
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(minHeight: 50),
                  decoration: BoxDecoration(
                      color: _pPanel2,
                      border: Border.all(
                          color:
                              _threadFocus.hasFocus ? PandaColors.sky : _pLine),
                      borderRadius: BorderRadius.circular(99),
                      boxShadow: _threadFocus.hasFocus
                          ? [
                              BoxShadow(
                                  color:
                                      PandaColors.sky.withValues(alpha: 0.18),
                                  spreadRadius: 4)
                            ]
                          : null),
                  child: TextField(
                    controller: _threadInput,
                    focusNode: _threadFocus,
                    style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 15,
                        height: 1.6,
                        color: Colors.white),
                    decoration: InputDecoration(
                      hintText: tr('اكتب رسالتك…'),
                      hintStyle: _pm(15),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsetsDirectional.only(
                          start: 17, end: 17, top: 13, bottom: 13),
                    ),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (v) => _sendThread(key, v),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              GestureDetector(
                onTap: () => _sendThread(key, _threadInput.text),
                child: AnimatedScale(
                  scale: ready ? 1.07 : 1,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                        color: PandaColors.sky,
                        shape: BoxShape.circle,
                        boxShadow: ready
                            ? [
                                BoxShadow(
                                    color:
                                        PandaColors.sky.withValues(alpha: 0.35),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10))
                              ]
                            : null),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..scale(isEnglish ? 1.0 : -1.0, 1.0, 1.0),
                      child: Icon(
                          PhosphorIcons.paperPlaneRight(
                              PhosphorIconsStyle.fill),
                          size: 21,
                          color: const Color(0xFF052231)),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
      () => setState(() => _thread = null),
    );
  }

  static final _contactRe = RegExp(
      r'(\+?[0-9٠-٩][0-9٠-٩\s\-]{6,}[0-9٠-٩])|(https?://)|(www\.)|(\.com|\.ly|\.net)',
      caseSensitive: false);

  void _sendThread(String key, String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    if (_contactRe.hasMatch(text)) {
      _toast(tr(
          'تمنعت الرسالة: الأرقام والروابط ما تتبعثش داخل المحادثة، خلي التواصل هنا في التطبيق.'));
      return;
    }
    setState(() {
      _threadMsgs[key]!.add((text, true));
      _threadInput.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_threadScroll.hasClients) {
        _threadScroll.animateTo(_threadScroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic);
      }
    });
  }

  // --- PAGE 5: أرباحي + حسابي (approved preview scr-earn / scr-account) --
  // Earnings: deep balance panel (dashed ring, count-up on entry),
  // withdraw sheet with hold 1.8s, cash collected recorded separately
  // from the 35 round wage (584 grouped cash), activity rows (round
  // wage / cash appear once the round is done). Nothing else on the
  // page — today/week/metrics live on مهامي only, as in the preview.
  // Account: profile, vehicle, documents, language AR/EN segment
  // (whole layout flips RTL/LTR, arrows mirror), location privacy
  // sheet, consent revoke, logout hold 1.8s, delete hold 3.0s.
  // أطـــلـــس stretched, dots
  // protected (line-height >= 1.55), no excess/demo text.

  double _balance = 142.5;
  bool _roundPaid = false;
  int _earnCountKey = 0;

  static const _eSurface = Color(0xFF131922);
  static const _eSurface2 = Color(0xFF1A222E);
  static const _eLine = Color(0x12FFFFFF);

  Widget _eCard(Widget child,
          {EdgeInsets padding = const EdgeInsets.all(18),
          Color? bg,
          Color? border,
          double radius = 24}) =>
      Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: padding,
        decoration: BoxDecoration(
          color: bg ?? _eSurface,
          border: Border.all(color: border ?? _eLine),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      );

  /// Amount + unit, digits always LTR (preview .ltr), unit smaller.
  Widget _eAmount(String amount, double size, Color color,
          {double unitSize = 14}) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(amount, style: _ph(size, color)),
          const SizedBox(width: 5),
          Text(tr('د.ل'),
              style: TextStyle(
                  fontFamily: 'Thmanyah',
                  fontSize: unitSize,
                  fontWeight: FontWeight.w800,
                  height: 1.55,
                  color: color)),
        ]),
      );

  Widget _eSecTitle(String title, {double top = 20, double bottom = 4}) =>
      Padding(
        padding: EdgeInsets.fromLTRB(0, top, 0, bottom),
        child: Row(children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsetsDirectional.only(end: 8),
            decoration: BoxDecoration(
              color: PandaColors.sky,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: PandaColors.sky.withValues(alpha: 0.18),
                    spreadRadius: 3),
              ],
            ),
          ),
          Expanded(
              child: Text(tr(title),
                  style: _ph(16, Colors.white, FontWeight.w700))),
        ]),
      );

  Widget _eAvatar(IconData icon,
          {double size = 52,
          double radius = 18,
          Color? bg,
          Color? fg,
          Color? border,
          double? iconSize}) =>
      Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg ?? PandaColors.sky.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
              color: border ?? PandaColors.sky.withValues(alpha: 0.22)),
        ),
        child: Icon(icon,
            size: iconSize ?? size * 0.46, color: fg ?? PandaColors.sky),
      );

  Widget _eSkyBtn(String label, VoidCallback onTap, {bool check = false}) =>
      FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
            backgroundColor: PandaColors.sky,
            foregroundColor: const Color(0xFF052231),
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (check) ...[
            const AtlasCheckIcon(size: 20, color: Color(0xFF052231)),
            const SizedBox(width: 8),
          ],
          Flexible(
              child: Text(tr(label),
                  style: const TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.6))),
        ]),
      );

  Widget _eDarkBtn(String label, VoidCallback onTap) => OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
            backgroundColor: _eSurface2,
            foregroundColor: Colors.white,
            side: const BorderSide(color: _eLine),
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99))),
        child: Text(tr(label),
            style: const TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 16,
                fontWeight: FontWeight.w800,
                height: 1.55)),
      );

  void _eSheet(Widget child) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF151B24),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (_) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                    child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.26),
                            borderRadius: BorderRadius.circular(99)))),
                const SizedBox(height: 18),
                child,
              ]),
        ),
      ),
    );
  }

  Widget _eSheetHead(String title, [String? sub]) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr(title), style: _ph(21)),
          if (sub != null) ...[
            const SizedBox(height: 8),
            Text(tr(sub),
                style: TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 14,
                    height: 1.75,
                    color: _pMuted)),
          ],
        ],
      );

  Widget _ePrivRow(IconData icon, String text, {bool last = false}) =>
      Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: _eLine)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 19, color: PandaColors.sky)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(tr(text),
                  style: const TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 13.5,
                      height: 1.75,
                      color: Color(0xFFD7E6F0)))),
        ]),
      );

  // --- أرباحي (scr-earn) ---------------------------------------------------

  Widget _earnings() {
    final tx = <(IconData, String, String, String, Color, bool)>[
      if (_roundPaid)
        (
          PhosphorIcons.listChecks(),
          'أجر جولة مجدولة — 5 وقفات',
          'اليوم',
          '+35',
          _pGood,
          false
        ),
      if (_cashTotal > 0)
        (
          PhosphorIcons.money(),
          'كاش محصّل',
          'اليوم',
          '$_cashTotal',
          _pWarn,
          true
        ),
      (
        PhosphorIcons.path(),
        'رحلة توصيل — باب بن غشير',
        'اليوم',
        '+18',
        _pGood,
        false
      ),
      (
        PhosphorIcons.path(),
        'رحلة توصيل — حي الأندلس',
        'اليوم',
        '+15',
        _pGood,
        false
      ),
      (PhosphorIcons.path(), 'سحب لحسابك', 'أمس', '-100', Colors.white, false),
      (
        PhosphorIcons.path(),
        'رحلة توصيل — الفرناج',
        'أمس',
        '+20',
        _pGood,
        false
      ),
    ];
    return Container(
      color: PandaColors.ink,
      child: _barScroll(ListView(padding: EdgeInsets.zero, children: [
        _pTopBar('أرباحي'),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 104),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Balance panel: deep gradient + dashed ring.
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    Color(0xFF0E7FA8),
                    Color(0xFF0A4258),
                    Color(0xFF07293D)
                  ],
                  stops: [0, 0.58, 1],
                ),
                border:
                    Border.all(color: PandaColors.sky.withValues(alpha: 0.45)),
                borderRadius: BorderRadius.circular(28),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(children: [
                  PositionedDirectional(
                    end: -96,
                    top: -118,
                    child: CustomPaint(
                      size: const Size(230, 230),
                      painter: _DashedRingPainter(const Color(0x598FD8F8)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('رصيدك القابل للسحب'),
                              style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 13,
                                  height: 1.65,
                                  color: Color(0xFFC9E6F5))),
                          const SizedBox(height: 5),
                          TweenAnimationBuilder<double>(
                            key: ValueKey(_earnCountKey),
                            tween: Tween(begin: 0, end: _balance),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 900),
                            curve: Curves.easeOutQuart,
                            builder: (_, v, __) {
                              final t = v.toStringAsFixed(2);
                              return _eAmount(
                                  t.endsWith('.00')
                                      ? t.substring(0, t.length - 3)
                                      : t,
                                  45,
                                  Colors.white,
                                  unitSize: 18);
                            },
                          ),
                          const SizedBox(height: 16),
                          _eSkyBtn('اسحب أرباحك', _withdrawSheet),
                        ]),
                  ),
                ]),
              ),
            ),
            // Cash collected: separate from the wage, never merged.
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    _pWarn.withValues(alpha: 0.15),
                    _eSurface,
                  ],
                  stops: const [0, 0.65],
                ),
                border: Border.all(color: _pWarn.withValues(alpha: 0.42)),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(children: [
                _eAvatar(PhosphorIcons.money(),
                    bg: _pWarn.withValues(alpha: 0.14),
                    fg: _pWarn,
                    border: _pWarn.withValues(alpha: 0.4)),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(tr('كاش محصّل'),
                        style: _ph(17, Colors.white, FontWeight.w700))),
                _eAmount('$_cashTotal', 26, _pWarn),
              ]),
            ),
            _eSecTitle('آخر الحركات'),
            _eCard(
              Column(children: [
                for (var i = 0; i < tx.length; i++)
                  StaggeredEntrance(
                      index: i,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 2, vertical: 14),
                        decoration: BoxDecoration(
                          border: i == tx.length - 1
                              ? null
                              : const Border(bottom: BorderSide(color: _eLine)),
                        ),
                        child: Row(children: [
                          _eAvatar(tx[i].$1,
                              size: 42,
                              radius: 14,
                              iconSize: 20,
                              bg: tx[i].$6
                                  ? _pWarn.withValues(alpha: 0.14)
                                  : null,
                              fg: tx[i].$6 ? _pWarn : null,
                              border: tx[i].$6
                                  ? _pWarn.withValues(alpha: 0.4)
                                  : null),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(tr(tx[i].$2),
                                    style: _ph(
                                        14.5, Colors.white, FontWeight.w700)),
                                Text(tr(tx[i].$3), style: _pm(12)),
                              ])),
                          const SizedBox(width: 8),
                          _eAmount(tx[i].$4, 16, tx[i].$5, unitSize: 16),
                        ]),
                      )),
              ]),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            ),
          ]),
        ),
      ])),
    );
  }

  void _withdrawSheet() {
    _eSheet(Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _eSheetHead('سحب الأرباح',
              'المبلغ يتحوّل لحسابك المسجل عندنا. أكّد بالضغط المطوّل.'),
          const SizedBox(height: 15),
          _eCard(
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('المبلغ'), style: _pm(13)),
            const SizedBox(height: 4),
            _eAmount(_balance.toStringAsFixed(0), 32, PandaColors.sky,
                unitSize: 16),
          ])),
          HoldToConfirmButton(
            label: tr('اسحب أرباحك'),
            hint: tr('اضغط مطوّلاً'),
            showIcon: false,
            backgroundColor: PandaColors.sky,
            foregroundColor: const Color(0xFF052231),
            fillColor: const Color(0xFF06222F).withValues(alpha: 0.28),
            holdDuration: const Duration(milliseconds: 1800),
            height: 54,
            onConfirmed: () {
              Navigator.of(context).pop();
              setState(() => _balance = 0);
              _toast(tr('تم طلب السحب — حيوصلك تأكيد في الرسائل.'));
            },
          ),
          const SizedBox(height: 10),
          _eDarkBtn('إلغاء', () => Navigator.of(context).pop()),
        ]));
  }

  // --- حسابي (scr-account) -------------------------------------------------

  Widget _menuRow(IconData icon, String title, String sub,
      {VoidCallback? onTap,
      bool chevron = true,
      bool last = false,
      Color? iconBg,
      Color? iconFg}) {
    final row = Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 15),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: _eLine)),
      ),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconBg ?? PandaColors.sky.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, size: 21, color: iconFg ?? PandaColors.sky),
        ),
        const SizedBox(width: 13),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr(title), style: _ph(15.5)),
          Text(tr(sub), style: _pm(12.5)),
        ])),
        if (chevron) ...[
          const SizedBox(width: 8),
          Icon(forwardCaretIcon(), size: 18, color: _pMuted),
        ],
      ]),
    );
    if (onTap == null) return row;
    return InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(16), child: row);
  }

  Widget _accountPage() {
    void back() => setState(() {
          _overlay = null;
          _tab = 0;
          _barHidden = false;
        });
    return _edgeBack(
        Container(
          color: PandaColors.ink,
          child: _barScroll(ListView(padding: EdgeInsets.zero, children: [
            _pTopBar('حسابي',
                onBack: back, titleText: isEnglish ? 'My account' : 'حسابي'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 104),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _eCard(Row(children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: PandaColors.sky.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: PandaColors.sky.withValues(alpha: 0.22)),
                        ),
                        alignment: Alignment.center,
                        child: Text(isEnglish ? 'A' : 'أ',
                            style: _ph(22, PandaColors.sky)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(tr('سلام، أحمد'),
                                style: _ph(17, Colors.white, FontWeight.w700)),
                            Text(tr('مندوب معتمد — طرابلس'), style: _pm(13)),
                          ])),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: _pGood.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(tr('تم'),
                            style: const TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                height: 1.55,
                                color: _pGood)),
                      ),
                    ])),
                    _eCard(
                      Column(children: [
                        StaggeredEntrance(
                            index: 0,
                            child: _menuRow(PhosphorIcons.car(), 'مركبتي',
                                'هيونداي أكسنت — لوحة 5-12345')),
                        StaggeredEntrance(
                            index: 1,
                            child: _menuRow(PhosphorIcons.fileText(), 'أوراقي',
                                'الهوية والرخصة معتمدات — التجديد بعد 8 شهور',
                                last: true)),
                      ]),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 4),
                    ),
                    _eSecTitle('الإعدادات', bottom: 10),
                    _eCard(Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            _eAvatar(PhosphorIcons.globe(),
                                size: 42, radius: 14, iconSize: 21),
                            const SizedBox(width: 13),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(tr('اللغة'),
                                      style: _ph(
                                          17, Colors.white, FontWeight.w700)),
                                  Text(tr('لغة التطبيق'), style: _pm(13)),
                                ])),
                          ]),
                          const SizedBox(height: 13),
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: _eSurface2,
                              border: Border.all(color: _eLine),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(children: [
                              for (final (code, label) in [
                                ('ar', 'العربية'),
                                ('en', 'English'),
                              ])
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      if (atlasLanguage.value == code) return;
                                      setState(
                                          () => atlasLanguage.value = code);
                                      _toast(tr('تبدلت اللغة.'));
                                    },
                                    borderRadius: BorderRadius.circular(99),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 260),
                                      curve: AtlasMotion.ease,
                                      constraints:
                                          const BoxConstraints(minHeight: 46),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: atlasLanguage.value == code
                                            ? PandaColors.sky
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(label,
                                          style: TextStyle(
                                              fontFamily: 'Thmanyah',
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              height: 1.55,
                                              color: atlasLanguage.value == code
                                                  ? const Color(0xFF052231)
                                                  : _pMuted)),
                                    ),
                                  ),
                                ),
                            ]),
                          ),
                        ])),
                    _eCard(
                      Column(children: [
                        StaggeredEntrance(
                            index: 0,
                            child: _menuRow(PhosphorIcons.shield(),
                                'خصوصية الموقع', 'إمتى يتشغّل موقعك وإمتى يوقف',
                                onTap: _privacySheet)),
                        StaggeredEntrance(
                            index: 1,
                            child: _menuRow(
                                PhosphorIcons.mapPin(),
                                'اسحب موافقة الموقع',
                                'يوقف التتبع طول وتطفي إتاحتك',
                                chevron: false,
                                last: true,
                                iconBg: _pWarn.withValues(alpha: 0.12),
                                iconFg: _pWarn,
                                onTap: _revokeConsent)),
                      ]),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 4),
                    ),
                    const SizedBox(height: 6),
                    HoldToConfirmButton(
                      label: isEnglish ? 'Sign out' : 'تسجيل الخروج',
                      hint: tr('اضغط مطوّلاً'),
                      showIcon: false,
                      backgroundColor: _eSurface2,
                      foregroundColor: Colors.white,
                      fillColor: PandaColors.sky.withValues(alpha: 0.28),
                      borderColor: _eLine,
                      holdDuration: const Duration(milliseconds: 1800),
                      height: 54,
                      onConfirmed: () => _exitCourier(deleted: false),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(2, 4, 2, 9),
                      child: Text(
                          tr('ينحذف حسابك وبياناتك وما يرجعش — اضغط مطوّلاً 3 ثواني للتأكيد.'),
                          style: _pm(13)),
                    ),
                    HoldToConfirmButton(
                      label: tr('حذف الحساب نهائياً'),
                      hint: tr('اضغط مطوّلاً'),
                      showIcon: false,
                      backgroundColor: _pBad.withValues(alpha: 0.12),
                      foregroundColor: const Color(0xFFFF9B9B),
                      fillColor: _pBad.withValues(alpha: 0.35),
                      borderColor: _pBad.withValues(alpha: 0.4),
                      holdDuration: const Duration(milliseconds: 3000),
                      height: 54,
                      onConfirmed: () => _exitCourier(deleted: true),
                    ),
                  ]),
            ),
          ])),
        ),
        back);
  }

  void _privacySheet() {
    _eSheet(Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _eSheetHead('خصوصية موقعك'),
          const SizedBox(height: 6),
          _ePrivRow(PhosphorIcons.mapPin(),
              'موقعك يتشغّل بس في حالتين مع بعض: انت متاح للشغل، وعندك مهمة نشطة قبلتها.'),
          _ePrivRow(PhosphorIcons.mapPin(),
              'يوقف طول لما تسكّر التطبيق بالكامل، أو تطفي الإتاحة، أو تسحب موافقتك من هنا. الزبون وقتها يشوف «توقف التتبع» وآخر وقت تحديث، مش موقعك.'),
          _ePrivRow(PhosphorIcons.mapPin(),
              'عنوان الزبون: منطقة بس قبل الاستلام، كامل بعد الاستلام، ويختفي بعد التسليم أو الرجعة.',
              last: true),
          const SizedBox(height: 18),
          _eSkyBtn('سكّر', () => Navigator.of(context).pop()),
        ]));
  }

  // --- consent / revoke / exit ---------------------------------------------

  void _consentSheet() {
    _eSheet(Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _eSheetHead('موافقة على مشاركة الموقع',
              'قبل ما تتفعّل وتوصلك المهام، لازم توافق بصراحة على مشاركة موقعك. هذي حدودها بالضبط:'),
          const SizedBox(height: 6),
          _ePrivRow(PhosphorIcons.shield(),
              'الموقع يتشغّل بس وانت متاح للشغل وعندك مهمة نشطة.'),
          _ePrivRow(PhosphorIcons.shield(),
              'يوقف طول لما تسكّر التطبيق بالكامل، أو تطفي الإتاحة، أو تسحب موافقتك.'),
          _ePrivRow(PhosphorIcons.shield(),
              'الزبون يشوف موقعك أثناء رحلته بس، ولما يوقف التتبع يشوف «توقف التتبع» وآخر وقت تحديث.'),
          _ePrivRow(PhosphorIcons.shield(),
              'عنوان الزبون يبان لك منطقة بس قبل الاستلام، والعنوان الكامل بعد ما تستلم الطرد، ويختفي بعد التسليم.',
              last: true),
          const SizedBox(height: 18),
          _eSkyBtn('أوافق وأفعّل موقعي', () {
            Navigator.of(context).pop();
            setState(() {
              _consented = true;
              _available = true;
              _online = false;
              _lastUpdate = DateTime.now();
            });
            _goOnline();
            _toast(tr(
                'تمت الموافقة — موقعك يتشغّل بس وانت متاح وعندك مهمة نشطة.'));
          }),
          const SizedBox(height: 10),
          _eDarkBtn('مش توا', () {
            Navigator.of(context).pop();
            _toast(tr(
                'بلا موافقة ما نقدروش نفعّلوك ولا نبعثولك مهام — تقدر توافق في أي وقت من حسابي.'));
          }),
        ]));
  }

  void _revokeConsent() {
    setState(() {
      _consented = false;
      _available = false;
      _setOffline();
      _lastUpdate = DateTime.now();
    });
    _toast(tr(
        'سحبت موافقة الموقع — التتبع وقف وإتاحتك طفت. تقدر توافق من جديد في أي وقت.'));
  }

  /// Preview resetToEntry: fresh courier state, back to the start.
  void _exitCourier({required bool deleted}) {
    setState(() {
      _consented = false;
      _available = false;
      _setOffline();
      _barHidden = false;
      _paused = false;
      _tab = 0;
      _overlay = null;
      _thread = null;
      _stopIdx = 0;
      _stopPhoto = false;
      _cashGot = false;
      _cashTotal = 0;
      _failedIdx = null;
      _roundAccepted = false;
      _roundDeclined = false;
      _roundDone = false;
      _roundPaid = false;
      _returnAccepted = false;
      _balance = 142.5;
      _clearStopCode();
    });
    _toast(tr(deleted ? 'انحذف الحساب — رجعناك للبداية.' : 'تم تسجيل الخروج.'));
    if (deleted) {
      widget.onDeleteAccount?.call();
    } else {
      widget.onLogout?.call();
    }
  }
}

/// Preview map route: halo + dashed sky line + pickup/drop dots,
/// path coordinates verbatim from the preview SVG (392x330).
class _TasksRoutePainter extends CustomPainter {
  const _TasksRoutePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 392, sy = size.height / 330;
    Offset pt(double x, double y) => Offset(x * sx, y * sy);
    final path = Path()
      ..moveTo(pt(62, 238).dx, pt(62, 238).dy)
      ..cubicTo(pt(128, 214).dx, pt(128, 214).dy, pt(138, 158).dx,
          pt(138, 158).dy, pt(205, 146).dx, pt(205, 146).dy)
      ..cubicTo(pt(268, 135).dx, pt(268, 135).dy, pt(300, 104).dx,
          pt(300, 104).dy, pt(336, 72).dx, pt(336, 72).dy);
    canvas.drawPath(
        path,
        Paint()
          ..color = PandaColors.sky.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round);
    final line = Paint()
      ..color = PandaColors.sky
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(
            metric.extractPath(d, math.min(d + 7, metric.length)), line);
        d += 15;
      }
    }
    for (final (c, color) in [
      (pt(62, 238), PandaColors.sky),
      (pt(336, 72), const Color(0xFF3DDC97)),
    ]) {
      canvas.drawCircle(c, 7, Paint()..color = color);
      canvas.drawCircle(
          c,
          7,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3);
    }
  }

  @override
  bool shouldRepaint(_TasksRoutePainter old) => false;
}

/// Hides the courier bottom bar while scrolling down and brings it
/// back scrolling up / at the top / near the bottom (preview
/// bindBarScroll thresholds).
class _BarScrollHide extends StatefulWidget {
  const _BarScrollHide({required this.onHide, required this.child});
  final ValueChanged<bool> onHide;
  final Widget child;
  @override
  State<_BarScrollHide> createState() => _BarScrollHideState();
}

class _BarScrollHideState extends State<_BarScrollHide> {
  double _last = 0;
  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n is ScrollUpdateNotification) {
          final y = n.metrics.pixels;
          final dy = y - _last;
          if (dy.abs() >= 6) {
            _last = y;
            final nearBottom = y >= n.metrics.maxScrollExtent - 28;
            widget.onHide(!((y < 48) || nearBottom || dy < 0) && y > 96);
          }
        }
        return false;
      },
      child: widget.child,
    );
  }
}

/// Live ETA dot (preview .live-pill i dotPulse); static when the
/// system asks for reduced motion.
class _LiveDot extends StatefulWidget {
  const _LiveDot();
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
      _c.value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.35, end: 1.0).animate(_c),
      child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
              color: Color(0xFF3DDC97), shape: BoxShape.circle)),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = PandaColors.sky.withValues(alpha: 0.55)
      ..strokeWidth = 2;
    for (var y = 0.0; y < size.height; y += 10) {
      canvas.drawLine(
          Offset(1, y), Offset(1, math.min(y + 5, size.height)), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => false;
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter(this.color, this.radius, {this.width = 1});
  final Color color;
  final double radius;
  final double width;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
          RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(
            metric.extractPath(d, math.min(d + 7, metric.length)), paint);
        d += 13;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) =>
      old.color != color || old.radius != radius || old.width != width;
}

/// Dashed ring on the balance panel (preview ::after dashed circle).
class _DashedRingPainter extends CustomPainter {
  const _DashedRingPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final rect = Offset.zero & size;
    const dash = 0.14;
    const gap = 0.09;
    for (var a = 0.0; a < 6.2832; a += dash + gap) {
      canvas.drawArc(rect.deflate(1), a, dash, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// Admin: platform manager dashboard — element-for-element match with the
// approved web preview (v-admin / v-admin-store / v-admin-chat + doc
// sheet): KPIs 7/18/4/2, pending stores (الواحة للعطور complete,
// مكتبة المدينة missing إثبات مكان العمل), open file/docs/chat before
// deciding, per-store performance, complaints, abusive reviews, platform
// settings rows and the admin audit log. Important decisions only are
// hold-to-confirm 1.8s (approve/reject/suspend/refund/reject complaint/
// remove or keep review); everything else is one tap.
//
// EXPLICIT: production admin is a separate web dashboard with its own
// admin account (Hamza decision 2026-12-30, Agent.md §4/§5). This
// Flutter admin surface is preview/inspection only and is NOT part of
// the customer app in production.
// TODO(codex): admin web + RLS admin role, verification documents in
// private storage, approve blocked while a document is missing,
// admin-store chat, suspend/complaints/moderation decisions and the
// audit log persisted server-side with actor, reason and time.
// ---------------------------------------------------------------------------

class _AdminDoc {
  _AdminDoc({
    required this.icon,
    required this.title,
    required this.desc,
    required this.ok,
    required this.file,
    required this.rows,
  });
  final IconData icon;
  final String title;
  final String desc;
  final bool ok;
  final String file;
  final List<(String, String)> rows;
}

class _AdminProduct {
  _AdminProduct(this.name, this.price, this.icon, this.meta);
  final String name;
  final int price;
  final IconData icon;
  final String meta;
}

class _PendingStore {
  _PendingStore({
    required this.id,
    required this.name,
    required this.initial,
    required this.city,
    required this.area,
    required this.owner,
    required this.activity,
    required this.requested,
    required this.state,
    required this.cardLine,
    required this.summary,
    required this.docs,
    required this.products,
    required this.quick,
    required this.thread,
  });
  final String id;
  final String name;
  final String initial;
  final String city;
  final String area;
  final String owner;
  final String activity;
  final String requested;
  final String state;
  final String cardLine;
  final String summary;
  final List<_AdminDoc> docs;
  final List<_AdminProduct> products;
  final List<String> quick;

  /// (text, isAdmin) — shared between dashboard, file and chat screens.
  final List<(String, bool)> thread;
  String? decidedLabel;
  String decidedKind = 'warn';
  String? decidedNote;
  int get docsDone => docs.where((d) => d.ok).length;
  bool get allDocsOk => docsDone == docs.length;
  String get stateLabel => decidedLabel ?? state;
  String get stateKind => decidedLabel != null ? decidedKind : 'warn';
}

List<_PendingStore> _pendingStores() => [
      _PendingStore(
        id: 'wahat',
        name: 'متجر الواحة للعطور',
        initial: 'و',
        city: tr('طرابلس'),
        area: 'حي الأندلس',
        owner: 'يوسف الحداد',
        activity: 'عطور وعناية',
        requested: 'طلب الاعتماد وصل 28 ديسمبر',
        state: 'ينتظر قرارك',
        cardLine:
            'طرابلس · أوراق النشاط والهوية مكتملة · عنده مخزونه ومكانه الخاص',
        summary:
            'أوراقه مكتملة، وعنده محله ومخزونه الخاص — التجهيز والتغليف عنده هو.',
        docs: [
          _AdminDoc(
            icon: PhosphorIcons.userCircle(PhosphorIconsStyle.fill),
            title: 'هوية صاحب المتجر',
            desc: 'بطاقة شخصية · انرفعت 28 ديسمبر',
            ok: true,
            file: 'هوية-صاحب-المتجر.jpg',
            rows: const [
              ('الاسم', 'يوسف الحداد'),
              ('رقم الهوية', '•••• 7319 (مخفي جزئياً)'),
              ('سارية لين', '2030'),
              ('مطابقة لاسم الحساب', 'نعم'),
            ],
          ),
          _AdminDoc(
            icon: PhosphorIcons.briefcase(PhosphorIconsStyle.duotone),
            title: 'سجل / رخصة النشاط',
            desc: 'رخصة تجارية · انرفعت 28 ديسمبر',
            ok: true,
            file: 'رخصة-النشاط.pdf',
            rows: [
              ('النشاط', 'تجارة عطور ومستحضرات عناية'),
              ('رقم الرخصة', '•••• 2046'),
              ('سارية لين', 'ديسمبر 2026'),
              ('المدينة', tr('طرابلس')),
            ],
          ),
          _AdminDoc(
            icon: PhosphorIcons.warehouse(PhosphorIconsStyle.duotone),
            title: 'إثبات مكان العمل والمخزن الخاص',
            desc: 'عقد إيجار محل ومخزن · انرفع 28 ديسمبر',
            ok: true,
            file: 'عقد-المحل-والمخزن.pdf',
            rows: [
              ('المكان', 'محل + مخزن خاص بالمتجر'),
              (tr('العنوان'), 'طرابلس · حي الأندلس'),
              ('العقد ساري لين', 'يونيو 2027'),
              ('التجهيز والتغليف', 'داخل المحل، عند المتجر نفسه'),
            ],
          ),
          _AdminDoc(
            icon: PhosphorIcons.creditCard(PhosphorIconsStyle.duotone),
            title: 'حساب الدفع',
            desc: 'حساب مصرفي لاستلام مستحقاته · انرفع 28 ديسمبر',
            ok: true,
            file: 'بيانات-حساب-الدفع.pdf',
            rows: const [
              ('باسم', 'يوسف الحداد — نفس اسم الهوية'),
              ('رقم الحساب', '•••• •••• 9052'),
              ('متطابق مع الهوية', 'نعم'),
            ],
          ),
        ],
        products: [
          _AdminProduct(
              'عطر شرقي فاخر — ثبات طويل',
              180,
              PhosphorIcons.drop(PhosphorIconsStyle.duotone),
              'مخزون عند المتجر: 64 قطعة'),
          _AdminProduct(
              'عطر عود ملكي 100 مل',
              240,
              PhosphorIcons.flower(PhosphorIconsStyle.duotone),
              'مخزون عند المتجر: 38 قطعة'),
          _AdminProduct(
              'مجموعة عناية بالبشرة الطبيعية',
              145,
              PhosphorIcons.sparkle(PhosphorIconsStyle.duotone),
              'مخزون عند المتجر: 52 مجموعة'),
        ],
        quick: const [
          'المخزن الخاص جاهز للتجهيز والتغليف من توا؟',
          'هل رخصة النشاط سارية ومجددة؟',
          'حساب الدفع باسم صاحب المتجر نفسه؟',
          'تقدر تبعث صورة أوضح للهوية؟',
        ],
        thread: [
          (
            'السلام عليكم، أنا يوسف من متجر الواحة للعطور. رفعت كل الأوراق، ولو تحتاجوا أي شي ثاني أنا جاهز.',
            false
          ),
          (
            'وعليكم السلام يوسف، وصلنا ملفك. بنراجعوا الأوراق والمنتجات ونردوا عليك هنا قبل أي قرار.',
            true
          ),
          ('تمام، ومخزني الخاص جاهز، والتجهيز والتغليف عندي في المحل.', false),
        ],
      ),
      _PendingStore(
        id: 'maktaba',
        name: 'مكتبة المدينة',
        initial: 'م',
        city: tr('بنغازي'),
        area: 'وسط البلاد',
        owner: 'سارة المنصوري',
        activity: 'كتب وقرطاسية',
        requested: 'طلب الاعتماد وصل 27 ديسمبر',
        state: 'أوراق ناقصة',
        cardLine:
            'بنغازي · ناقصها إثبات مكان العمل · بلا شارة توثيق لين تكتمل أوراقها',
        summary:
            'ناقصها إثبات مكان العمل والمخزن — بلا شارة توثيق وبلا ظهور للزبائن لين تكتمل أوراقها.',
        docs: [
          _AdminDoc(
            icon: PhosphorIcons.userCircle(PhosphorIconsStyle.fill),
            title: 'هوية صاحبة المتجر',
            desc: 'بطاقة شخصية · انرفعت 27 ديسمبر',
            ok: true,
            file: 'هوية-صاحبة-المتجر.jpg',
            rows: const [
              ('الاسم', 'سارة المنصوري'),
              ('رقم الهوية', '•••• 4180 (مخفي جزئياً)'),
              ('سارية لين', '2029'),
              ('مطابقة لاسم الحساب', 'نعم'),
            ],
          ),
          _AdminDoc(
            icon: PhosphorIcons.briefcase(PhosphorIconsStyle.duotone),
            title: 'سجل / رخصة النشاط',
            desc: 'رخصة تجارية · انرفعت 27 ديسمبر',
            ok: true,
            file: 'رخصة-النشاط.pdf',
            rows: [
              ('النشاط', 'مكتبة وقرطاسية'),
              ('رقم الرخصة', '•••• 1173'),
              ('سارية لين', 'أكتوبر 2026'),
              ('المدينة', tr('بنغازي')),
            ],
          ),
          _AdminDoc(
            icon: PhosphorIcons.warehouse(PhosphorIconsStyle.duotone),
            title: 'إثبات مكان العمل والمخزن الخاص',
            desc: 'ما انرفعش بعد — عقد إيجار أو إثبات مكان',
            ok: false,
            file: '',
            rows: const [],
          ),
          _AdminDoc(
            icon: PhosphorIcons.creditCard(PhosphorIconsStyle.duotone),
            title: 'حساب الدفع',
            desc: 'حساب مصرفي لاستلام مستحقاتها · انرفع 27 ديسمبر',
            ok: true,
            file: 'بيانات-حساب-الدفع.pdf',
            rows: const [
              ('باسم', 'سارة المنصوري — نفس اسم الهوية'),
              ('رقم الحساب', '•••• •••• 6631'),
              ('متطابق مع الهوية', 'نعم'),
            ],
          ),
        ],
        products: [
          _AdminProduct(
              'رواية عربية — طبعة جديدة',
              45,
              PhosphorIcons.bookOpen(PhosphorIconsStyle.duotone),
              'مخزون عند المتجر: 120 نسخة'),
          _AdminProduct(
              'حقيبة ظهر مدرسية متينة',
              95,
              PhosphorIcons.backpack(PhosphorIconsStyle.duotone),
              'مخزون عند المتجر: 47 قطعة'),
          _AdminProduct(
              'لوحة مفاتيح عربية لاسلكية',
              130,
              PhosphorIcons.keyboard(PhosphorIconsStyle.duotone),
              'مخزون عند المتجر: 29 قطعة'),
        ],
        quick: const [
          'وين وصلت في إثبات مكان العمل والمخزن؟',
          'إمتى تقدر ترفع عقد الإيجار؟',
          'هل رخصة النشاط سارية ومجددة؟',
          'حساب الدفع باسم صاحبة المتجر نفسها؟',
        ],
        thread: [
          (
            'السلام عليكم، ملف مكتبة المدينة وصلنا، لكن إثبات مكان العمل والمخزن ناقص، وبلا بيه ما نقدروش نعتمدوا المتجر.',
            true
          ),
          (
            'وعليكم السلام، عقد الإيجار عند المحامي للتوثيق، وبنرفعه أول ما يوصلني إن شاء الله.',
            false
          ),
        ],
      ),
    ];

/// Preview pill kinds: ok / warn / sky / ink.
Widget _admPill(String label, String kind) {
  final (bg, fg) = switch (kind) {
    'ok' => (PandaColors.okBg, PandaColors.success),
    'warn' => (PandaColors.warnBg, PandaColors.warn),
    'ink' => (PandaColors.ink, Colors.white),
    _ => (PandaColors.softBlue, PandaColors.deep),
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(PandaRadius.pill),
    ),
    child: Text(
      label,
      style: TextStyle(
          fontFamily: 'Thmanyah',
          fontSize: 12.5,
          height: 1.55,
          fontWeight: FontWeight.w700,
          color: fg),
    ),
  );
}

Widget _admSection(IconData icon, String title,
    {String? chip, String chipKind = 'warn'}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(2, 26, 2, 13),
    child: Row(
      children: [
        Icon(icon, size: 20, color: PandaColors.deep),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 18,
              height: 1.55,
              fontWeight: FontWeight.w800,
              color: PandaColors.ink,
            ),
          ),
        ),
        if (chip != null) _admPill(chip, chipKind),
      ],
    ),
  );
}

/// Preview avatar: rounded square, soft (softBlue/deep) or ink/sky.
Widget _admAvatar(String initial, {bool soft = true, double size = 48}) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: soft ? PandaColors.softBlue : PandaColors.ink,
      borderRadius: BorderRadius.circular(15),
    ),
    alignment: Alignment.center,
    child: Text(
      initial,
      style: TextStyle(
        fontFamily: 'Thmanyah',
        fontSize: size * 0.44,
        fontWeight: FontWeight.w900,
        color: soft ? PandaColors.deep : PandaColors.sky,
      ),
    ),
  );
}

Widget _admPerfBar(double fraction) {
  return Container(
    height: 8,
    width: double.infinity,
    decoration: BoxDecoration(
      color: PandaColors.grey100,
      borderRadius: BorderRadius.circular(PandaRadius.pill),
    ),
    child: FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: fraction.clamp(0.0, 1.0),
      child: Container(
        decoration: BoxDecoration(
          gradient:
              const LinearGradient(colors: [PandaColors.sky, PandaColors.deep]),
          borderRadius: BorderRadius.circular(PandaRadius.pill),
        ),
      ),
    ),
  );
}

void _admToast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg,
          style: const TextStyle(
              fontFamily: 'Thmanyah', fontSize: 13.5, height: 1.5)),
      backgroundColor: PandaColors.ink,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PandaRadius.md)),
    ));
}

/// One-tap admin button in preview language: sky = deep, ghost = white.
Widget _admTapButton({
  required String label,
  required IconData icon,
  required VoidCallback? onPressed,
  bool ghost = false,
  double height = 46,
}) {
  final style = ghost
      ? OutlinedButton.styleFrom(
          foregroundColor: PandaColors.ink,
          backgroundColor: Colors.white,
          side: const BorderSide(color: PandaColors.border, width: 1.5),
          minimumSize: Size(0, height),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PandaRadius.pill)),
          textStyle: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 14,
              fontWeight: FontWeight.w700),
        )
      : FilledButton.styleFrom(
          backgroundColor: PandaColors.deep,
          foregroundColor: Colors.white,
          minimumSize: Size(0, height),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PandaRadius.pill)),
          textStyle: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 14,
              fontWeight: FontWeight.w700),
        );
  return SizedBox(
    height: height,
    child: ghost
        ? OutlinedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 18),
            label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis))
        : FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 18),
            label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
  );
}

/// Hold 1.8s admin decision button: sky / ghost / danger (preview kinds).
Widget _admHoldButton({
  required String label,
  required IconData icon,
  required VoidCallback? onConfirmed,
  String kind = 'sky',
  double height = 46,
}) {
  final (bg, fg, fill) = switch (kind) {
    'danger' => (
        const Color(0xFFFFE9E9),
        PandaColors.badgeRed,
        const Color(0xFFFFC9C9)
      ),
    'ghost' => (PandaColors.grey100, PandaColors.ink, PandaColors.softBlue),
    _ => (PandaColors.deep, Colors.white, PandaColors.sky),
  };
  return HoldToConfirmButton(
    label: label,
    icon: icon,
    height: height,
    backgroundColor: bg,
    foregroundColor: fg,
    fillColor: fill,
    onConfirmed: onConfirmed,
  );
}

class AdminApprovalSection extends StatefulWidget {
  const AdminApprovalSection({super.key});
  @override
  State<AdminApprovalSection> createState() => _AdminApprovalSectionState();
}

class _AdminApprovalSectionState extends State<AdminApprovalSection> {
  final _stores = _pendingStores();
  int _decidedCount = 0;
  final _suspended = <String>{};
  String? _complaintDecision;
  String? _reviewDecision;
  bool _complaintCountDropped = false;
  bool _modCountDropped = false;

  /// (icon, title, detail, time) — newest first, preview audit log.
  final _audit = <(IconData, String, String, String)>[
    (
      PhosphorIcons.briefcase(PhosphorIconsStyle.duotone),
      'مراجعة ملف متجر ()',
      'متجر الواحة للعطور — الأوراق انفتحت قبل أي قرار اعتماد.',
      'اليوم',
    ),
  ];

  String get _approveCountLabel {
    if (_decidedCount == 0) return '7 طلبات';
    final left = 7 - _decidedCount;
    return left <= 0 ? 'ما فيش طلبات تنتظر' : '$left طلبات تنتظر قرارك';
  }

  void _addAudit(IconData icon, String title, String detail) {
    final now = DateTime.now();
    final h12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final m = now.minute.toString().padLeft(2, '0');
    _audit.insert(
        0, (icon, title, detail, '$h12:$m ${now.hour < 12 ? 'ص' : 'م'}'));
  }

  /// Preview adminDone: state pill, audit entry, toast, count drop.
  void _adminDone({
    required String label,
    required String msg,
    required VoidCallback apply,
    bool dropComplaintCount = false,
    bool dropModCount = false,
  }) {
    setState(() {
      apply();
      if (dropComplaintCount) _complaintCountDropped = true;
      if (dropModCount) _modCountDropped = true;
      _addAudit(
        PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
        label,
        '${msg.replaceAll('', '')} — انأكد بالضغط المطوّل.',
      );
    });
    _admToast(context, msg);
  }

  /// Preview adminReject: keep/reject decision, audit, toast.
  void _adminReject(String what, VoidCallback apply) {
    setState(() {
      apply();
      _addAudit(
        PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
        'رفض / إبقاء: $what',
        'قرار الإدارة انأكد بالضغط المطوّل ووصل للطرفين بكلام واضح.',
      );
    });
    _admToast(
        context, 'سجلنا قرارك على $what — القرار يوصل للطرفين بكلام واضح.');
  }

  /// Preview adminStoreDecide: approve / request docs / reject a pending
  /// store after reviewing its file. Called from the store file screen.
  void _decideStore(_PendingStore s, String kind) {
    if (s.decidedLabel != null) return;
    final (label, pillKind, note, toast, threadMsg) = switch (kind) {
      'approved' => (
          'معتمد وموثّق',
          'ok',
          'اعتمدت المتجر ووثّقته بعد مراجعة أوراقه — ظهرت عنده شارة «متجر موثّق» ومنتجاته تولي ظاهرة للزبائن.',
          'اعتمدت ووثّقت ${s.name} — بعد ما شفت أوراقه وهدرزت معاه.',
          'تمام، راجعنا أوراقك واعتمدنا متجرك ووثّقناه. أهلاً بيك في ATLAS، ومنتجاتك تولي ظاهرة للزبائن.',
        ),
      'docs' => (
          'انطلب استكمال الأوراق',
          'warn',
          'طلبت من المتجر استكمال أوراقه — يقعد بلا شارة توثيق وبلا ظهور للزبائن لين تكتمل، والطلب وصله في محادثة الاعتماد.',
          'طلبت من ${s.name} استكمال الأوراق — وصله الطلب في المحادثة.',
          'راجعنا ملفك، ونحتاجوا تستكمل الأوراق الناقصة قبل الاعتماد. ارفعها في ملفك وعلّمنا هنا.',
        ),
      _ => (
          'قرارك: رفض الاعتماد',
          'warn',
          'رفضت طلب الاعتماد — القرار وسببه يوصلوا للمتجر بكلام واضح في محادثة الاعتماد، وما يظهرش للزبائن.',
          'رفضت طلب اعتماد ${s.name} — القرار يوصله بكلام واضح.',
          'راجعنا ملفك، وللأسف ما نقدروش نعتمدوا المتجر توا. لو تغير وضع أوراقك تقدر تقدم من جديد.',
        ),
    };
    setState(() {
      s.decidedLabel = label;
      s.decidedKind = pillKind;
      s.decidedNote = note;
      _decidedCount++;
      s.thread.add((threadMsg, true));
      _addAudit(
        PhosphorIcons.sealCheck(PhosphorIconsStyle.duotone),
        '$label — ${s.name}',
        '$note ${kind == 'docs' ? 'الطلب انبعث بضغطة واحدة بعد مراجعة الأوراق.' : 'القرار انأكد بالضغط المطوّل بعد مراجعة الأوراق.'}',
      );
    });
    _admToast(context, toast);
  }

  Future<void> _openStoreFile(_PendingStore s) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _AdminStoreReviewScreen(
        store: s,
        onDecide: (kind) => _decideStore(s, kind),
      ),
    ));
    if (mounted) setState(() {});
  }

  Future<void> _openStoreChat(_PendingStore s) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _AdminStoreChatScreen(
        store: s,
        onDecide: (kind) => _decideStore(s, kind),
      ),
    ));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'لوحة مدير المنصة',
          style: TextStyle(
            fontFamily: 'Thmanyah',
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: PandaColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'انت مدير المتاجر بس: اعتماد وإيقاف وشكاوى واعتدال تقييمات وأداء كل متجر — المنصة بلا مخازن، والمخزون عند كل متجر. .',
          style:
              TextStyle(fontSize: 14, height: 1.75, color: PandaColors.grey700),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          decoration: BoxDecoration(
            color: PandaColors.warnBg,
            borderRadius: BorderRadius.circular(PandaRadius.md),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(PhosphorIcons.info(PhosphorIconsStyle.fill),
                  size: 19, color: PandaColors.warn),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'ملاحظة صريحة: إدارة المنصة في الإنتاج على لوحة ويب منفصلة بحساب إداري خاص — شاشة الإدارة هنا في Flutter للمعاينة والفحص بس، ومش جزء من تطبيق الزبون في الإنتاج.',
                  style: TextStyle(
                      fontSize: 13, height: 1.75, color: PandaColors.grey700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _kpis(),
        _admSection(
          PhosphorIcons.sealCheck(PhosphorIconsStyle.duotone),
          'متاجر تنتظر الاعتماد',
          chip: _approveCountLabel,
        ),
        for (final s in _stores) _pendingCard(s),
        _admSection(
          PhosphorIcons.trendUp(PhosphorIconsStyle.duotone),
          'أداء كل متجر',
        ),
        for (final p in _performance) _performanceCard(p),
        _admSection(
          PhosphorIcons.scales(PhosphorIconsStyle.duotone),
          'الشكاوى المفتوحة',
          chip: _complaintCountDropped ? 'نقص العدد بعد قرارك' : '4 شكاوى',
        ),
        _complaintCard(),
        _admSection(
          PhosphorIcons.flag(),
          'تقييمات مسيئة مبلغ عليها',
          chip: _modCountDropped ? 'نقص العدد بعد قرارك' : 'بلاغان',
        ),
        _reviewCard(),
        _admSection(
          PhosphorIcons.gear(PhosphorIconsStyle.duotone),
          'إعدادات المنصة',
        ),
        _settingsRows(),
        _admSection(
          PhosphorIcons.listBullets(PhosphorIconsStyle.duotone),
          'سجل تدقيق الإدارة',
          chip: tr('معاينة'),
          chipKind: 'sky',
        ),
        _auditBox(),
      ],
    );
  }

  Widget _kpis() {
    final kpis = <(IconData, String, String)>[
      (
        PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
        '7',
        'متاجر تنتظر الاعتماد'
      ),
      (
        PhosphorIcons.package(PhosphorIconsStyle.duotone),
        '18',
        'طلب جارٍ من المتاجر للزبائن'
      ),
      (
        PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
        '4',
        'شكاوى مفتوحة'
      ),
      (
        PhosphorIcons.megaphone(PhosphorIconsStyle.duotone),
        '2',
        'إعلانات بداية اليوم'
      ),
    ];
    Widget tile((IconData, String, String) k) => _rSurface(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(k.$1, size: 23, color: PandaColors.deep),
              const SizedBox(height: 7),
              Text(k.$2,
                  textDirection: TextDirection.ltr,
                  style: priceStyle(size: 23)),
              const SizedBox(height: 2),
              Text(k.$3,
                  style: const TextStyle(
                      fontSize: 12.5, height: 1.5, color: PandaColors.grey500)),
            ],
          ),
        );
    return Column(
      children: [
        Row(children: [
          Expanded(child: tile(kpis[0])),
          const SizedBox(width: 10),
          Expanded(child: tile(kpis[1])),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: tile(kpis[2])),
          const SizedBox(width: 10),
          Expanded(child: tile(kpis[3])),
        ]),
      ],
    );
  }

  Widget _pendingCard(_PendingStore s) {
    final decided = s.decidedLabel != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Opacity(
        opacity: decided ? 0.72 : 1,
        child: _rSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(PandaRadius.md),
                onTap: () => _openStoreFile(s),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _admAvatar(s.initial),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: const TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: PandaColors.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            s.cardLine,
                            style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.7,
                                color: PandaColors.grey500),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(PhosphorIcons.eye(PhosphorIconsStyle.fill),
                                  size: 15, color: PandaColors.deep),
                              const SizedBox(width: 4),
                              const Flexible(
                                child: Text(
                                  'افتح الملف وشوف الأوراق قبل القرار',
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: PandaColors.deep),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _admPill(s.stateLabel, s.stateKind),
                  ],
                ),
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(
                    child: _admTapButton(
                      label: 'شوف الأوراق',
                      icon: PhosphorIcons.briefcase(PhosphorIconsStyle.duotone),
                      onPressed: () => _openStoreFile(s),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _admTapButton(
                      label: 'راسل المتجر',
                      icon:
                          PhosphorIcons.chatCircle(PhosphorIconsStyle.duotone),
                      ghost: true,
                      onPressed: () => _openStoreChat(s),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// (initial, softAvatar, name, line, state, stateKind, fraction, pills)
  static final _performance = <(
    String,
    bool,
    String,
    String,
    String,
    String,
    double,
    List<(String, String)>
  )>[
    (
      'ن',
      false,
      'متجر النور للإلكترونيات',
      'موثّق منذ مارس 2025 · 1,284 طلب مكتمل · تقييم 4.8',
      'نشط',
      'ok',
      0.96,
      [
        ('تسليم في الوقت 96%', 'sky'),
        ('يرد خلال ساعة', 'sky'),
        ('شكاوى قليلة', 'ok'),
      ],
    ),
    (
      'د',
      true,
      'دار الأناقة',
      'موثّقة منذ يونيو 2025 · 860 طلب مكتمل · تقييم 4.7',
      'نشط',
      'ok',
      0.91,
      [
        ('تسليم في الوقت 91%', 'sky'),
        ('يرد خلال ساعتين', 'sky'),
        ('شكاوى قليلة', 'ok'),
      ],
    ),
    (
      'ب',
      true,
      'بيت النور',
      'متجر جديد موثّق · 64 طلب مكتمل · تقييم 4.6',
      'تحت المتابعة',
      'warn',
      0.78,
      [
        ('تسليم في الوقت 78%', 'warn'),
        ('يرد خلال 3 ساعات', 'sky'),
        ('3 شكاوى تأخير', 'warn'),
      ],
    ),
  ];

  Widget _performanceCard(
      (
        String,
        bool,
        String,
        String,
        String,
        String,
        double,
        List<(String, String)>
      ) p) {
    final (initial, soft, name, line, state, stateKind, fraction, pills) = p;
    final suspended = _suspended.contains(name);
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Opacity(
        opacity: suspended ? 0.72 : 1,
        child: _rSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _admAvatar(initial, soft: soft),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 5,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: PandaColors.ink,
                              ),
                            ),
                            Icon(
                                PhosphorIcons.sealCheck(
                                    PhosphorIconsStyle.fill),
                                size: 16,
                                color: PandaColors.success),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          line,
                          style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.7,
                              color: PandaColors.grey500),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _admPill(suspended ? 'موقوف مؤقتاً' : state,
                      suspended ? 'warn' : stateKind),
                ],
              ),
              const SizedBox(height: 9),
              _admPerfBar(fraction),
              const SizedBox(height: 9),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final pill in pills) _admPill(pill.$1, pill.$2)
                ],
              ),
              const SizedBox(height: 11),
              _admHoldButton(
                label: 'إيقاف المتجر مؤقتاً',
                icon: PhosphorIcons.pauseCircle(PhosphorIconsStyle.duotone),
                kind: 'danger',
                onConfirmed: suspended
                    ? null
                    : () => _adminDone(
                          label: 'موقوف مؤقتاً',
                          msg:
                              'أوقفت $name مؤقتاً — منتجاته ما تظهرش لين يتصلح وضعه.',
                          apply: () => _suspended.add(name),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _complaintCard() {
    final decided = _complaintDecision != null;
    return Opacity(
      opacity: decided ? 0.72 : 1,
      child: _rSurface(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: PandaColors.softBlue,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                      PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
                      size: 22,
                      color: PandaColors.deep),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'طلب #P-0910 — سوق المدينة',
                        style: TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: PandaColors.ink,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'الزبون يقول المنتج مختلف عن الوصف، وأرفق صوراً. المتجر رد في المحادثة.',
                        style: TextStyle(
                            fontSize: 12.5,
                            height: 1.7,
                            color: PandaColors.grey500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _admPill(_complaintDecision ?? 'تنتظر قرارك',
                    _complaintDecision == 'استرجع حق الزبون' ? 'ok' : 'warn'),
              ],
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: _admHoldButton(
                    label: 'استرجع حق الزبون',
                    icon: PhosphorIcons.arrowCounterClockwise(
                        PhosphorIconsStyle.duotone),
                    onConfirmed: decided
                        ? null
                        : () => _adminDone(
                              label: 'استرجع حق الزبون',
                              msg:
                                  'استرجعت حق الزبون في طلب #P-0910 — المبلغ رجع لمحفظته والمنتج يرجع لمتجره.',
                              apply: () =>
                                  _complaintDecision = 'استرجع حق الزبون',
                              dropComplaintCount: true,
                            ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _admHoldButton(
                    label: 'ارفض الشكوى',
                    icon: PhosphorIcons.x(PhosphorIconsStyle.duotone),
                    kind: 'ghost',
                    onConfirmed: decided
                        ? null
                        : () => _adminReject(
                              'الشكوى',
                              () => _complaintDecision = 'قرارك: رفض / إبقاء',
                            ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _reviewCard() {
    final decided = _reviewDecision != null;
    return Opacity(
      opacity: decided ? 0.72 : 1,
      child: _rSurface(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _admAvatar('ز'),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تعليق على متجر النور',
                        style: TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: PandaColors.ink,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        '«تعليق فيه ألفاظ جارحة ضد موظف المتجر» · بلّغ عليه المتجر · التقييم من طلب مكتمل',
                        style: TextStyle(
                            fontSize: 12.5,
                            height: 1.7,
                            color: PandaColors.grey500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _admPill(_reviewDecision ?? 'ينتظر مراجعتك', 'warn'),
              ],
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: _admHoldButton(
                    label: 'احذف التعليق المسيء',
                    icon: PhosphorIcons.trash(PhosphorIconsStyle.duotone),
                    kind: 'danger',
                    onConfirmed: decided
                        ? null
                        : () => _adminDone(
                              label: 'انحذف التعليق',
                              msg:
                                  'انحذف التعليق المسيء — وصاحبه ما يعرفش من بلّغ.',
                              apply: () => _reviewDecision = 'انحذف التعليق',
                              dropModCount: true,
                            ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _admHoldButton(
                    label: 'خلّي التعليق',
                    icon: PhosphorIcons.check(PhosphorIconsStyle.duotone),
                    kind: 'ghost',
                    onConfirmed: decided
                        ? null
                        : () => _adminReject(
                              'البلاغ',
                              () => _reviewDecision = 'قرارك: رفض / إبقاء',
                            ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingsRows() {
    Widget row({
      required IconData icon,
      required String title,
      required String sub,
      String? unread,
      required VoidCallback onTap,
    }) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: _rSurface(
          padding: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(PandaRadius.card),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _rIconTile(icon),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 15.5,
                            height: 1.55,
                            fontWeight: FontWeight.w700,
                            color: PandaColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sub,
                          style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.7,
                              color: Color(0xFF405767)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (unread != null)
                    Container(
                      constraints:
                          const BoxConstraints(minWidth: 21, minHeight: 21),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: PandaColors.badgeRed,
                        borderRadius: BorderRadius.circular(PandaRadius.pill),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        unread,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white),
                      ),
                    )
                  else
                    Icon(forwardCaretIcon(),
                        size: 18, color: PandaColors.mutedText),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        row(
          icon: PhosphorIcons.sealCheck(PhosphorIconsStyle.duotone),
          title: 'اعتماد وتوثيق المتاجر',
          sub:
              'افتح ملف المتجر وراجع أوراقه وراسله قبل القرار — شارة «متجر موثّق» ما تنعطاش إلا بعد تحقق',
          unread: '7',
          onTap: () => _openStoreFile(_stores.first),
        ),
        row(
          icon: PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
          title: 'إدارة ومراقبة المتاجر',
          sub: 'أداء والتزام كل متجر — مخزونه وتجهيزه عنده هو',
          onTap: () => _admToast(context,
              'متابعة أداء المتاجر والتزامها — المخزون والتجهيز والتغليف مسؤولية كل متجر.'),
        ),
        row(
          icon: PhosphorIcons.scales(PhosphorIconsStyle.duotone),
          title: 'الشكاوى والوساطة',
          sub: 'مراجعة بالأدلة وقرار موضح للطرفين',
          unread: '4',
          onTap: () async {
            await Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => AdminComplaintsScreen(
                initialDecision: _complaintDecision,
                onDecision: (label, msg) {
                  if (_complaintDecision != null) return;
                  if (label == 'استرجع حق الزبون') {
                    _adminDone(
                      label: label,
                      msg: msg,
                      apply: () => _complaintDecision = label,
                      dropComplaintCount: true,
                    );
                  } else {
                    _adminReject('الشكوى', () => _complaintDecision = label);
                  }
                },
              ),
            ));
            if (mounted) setState(() {});
          },
        ),
        row(
          icon: PhosphorIcons.megaphone(PhosphorIconsStyle.duotone),
          title: 'إعلانات البداية والمواضع الممولة',
          sub: 'عدّاد وتخطي وسقف يومي لكل مستخدم',
          onTap: () => _admToast(context,
              'إعلانات بداية بعدّاد وتخطي وسقف يومي، وكل موضع ممول موسوم «إعلان».'),
        ),
        row(
          icon: PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
          title: 'اعتدال المحتوى والعقوبات',
          sub: 'تدرج واضح قبل أي إيقاف',
          onTap: () =>
              _admToast(context, 'اعتدال محتوى وعقوبات متدرجة بقواعد معلنة.'),
        ),
        row(
          icon: PhosphorIcons.slidersHorizontal(PhosphorIconsStyle.duotone),
          title: 'إعدادات الأرقام',
          sub: 'مهل وحدود وأسعار إعلانات — قرار إدارة',
          onTap: () => _admToast(context,
              'أرقام التشغيل إعدادات قابلة للتعديل بقرار الإدارة، بلا قيم نهائية موعودة هنا.'),
        ),
      ],
    );
  }

  Widget _auditBox() {
    return _rSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'كل اعتماد أو رفض أو إيقاف أو استرجاع يتأكد بالضغط المطوّل وينسجل هنا بوقته وسببه الظاهر.',
            style:
                TextStyle(fontSize: 13, height: 1.75, color: Color(0xFF405767)),
          ),
          const SizedBox(height: 8),
          if (_audit.isEmpty)
            const Text('ما فيش إجراءات مسجلة بعد في هذي المعاينة.',
                style: TextStyle(fontSize: 13, color: PandaColors.grey500))
          else
            for (var i = 0; i < _audit.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: PandaColors.grey100),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: PandaColors.softBlue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child:
                          Icon(_audit[i].$1, size: 20, color: PandaColors.deep),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _audit[i].$2,
                            style: const TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 14,
                              height: 1.6,
                              fontWeight: FontWeight.w800,
                              color: PandaColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _audit[i].$3,
                            style: const TextStyle(
                                fontSize: 13,
                                height: 1.7,
                                color: Color(0xFF405767)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        _audit[i].$4,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF405767)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}

/// Admin: inspect a pending store, its papers and products, chat with it,
/// then decide (preview v-admin-store). Approve is locked while a
/// document is missing; approve/reject hold 1.8s, request-docs one tap.
class _AdminStoreReviewScreen extends StatefulWidget {
  const _AdminStoreReviewScreen({required this.store, required this.onDecide});
  final _PendingStore store;
  final ValueChanged<String> onDecide;
  @override
  State<_AdminStoreReviewScreen> createState() =>
      _AdminStoreReviewScreenState();
}

class _AdminStoreReviewScreenState extends State<_AdminStoreReviewScreen> {
  _PendingStore get s => widget.store;

  Future<void> _openChat({String? initialText}) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _AdminStoreChatScreen(
        store: s,
        onDecide: widget.onDecide,
        initialText: initialText,
      ),
    ));
    if (mounted) setState(() {});
  }

  void _openDoc(_AdminDoc d) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => DocumentViewerScreen(
        storeName: s.name,
        docTitle: d.title,
        fileName: d.file,
        rows: d.rows,
        missing: !d.ok,
        icon: d.icon,
        onAskAboutDoc: () {
          Navigator.of(context).pop();
          _openChat(
            initialText: d.ok
                ? 'بخصوص مستند «${d.title}» اللي رفعته، عندي سؤال: '
                : 'بخصوص «${d.title}» الناقص في ملفك، وين وصلت فيه وإمتى تقدر ترفعه؟',
          );
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final decided = s.decidedLabel != null;
    return Scaffold(
      backgroundColor: PandaColors.background,
      appBar: AppBar(
        backgroundColor: PandaColors.ink,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'مراجعة متجر قبل الاعتماد',
              style: TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              'شوف بياناته وأوراقه ومنتجاته، وراسله وتأكد بنفسك — القرار بعدها بس. .',
              style: TextStyle(
                  fontSize: 12.5,
                  height: 1.55,
                  fontWeight: FontWeight.w700,
                  color: Colors.white),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
        children: [
          _hero(),
          const SizedBox(height: 14),
          _admTapButton(
            label: 'راسل المتجر واهدرز معاه قبل القرار',
            icon: PhosphorIcons.chatCircle(PhosphorIconsStyle.duotone),
            height: 52,
            onPressed: () => _openChat(),
          ),
          _admSection(
            PhosphorIcons.briefcase(PhosphorIconsStyle.duotone),
            'الأوراق والمستندات',
            chip: '${s.docsDone} من ${s.docs.length} مكتملة',
            chipKind: s.allDocsOk ? 'ok' : 'warn',
          ),
          _rSurface(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Expanded(child: _admPerfBar(s.docsDone / s.docs.length)),
                const SizedBox(width: 11),
                Text('${s.docsDone}/${s.docs.length}',
                    textDirection: TextDirection.ltr,
                    style: priceStyle(size: 15, color: PandaColors.deep)),
              ],
            ),
          ),
          const SizedBox(height: 11),
          for (final d in s.docs) _docRow(d),
          const Padding(
            padding: EdgeInsets.fromLTRB(2, 10, 2, 0),
            child: Text(
              'اضغط أي مستند باش تشوفه بنفسك وتتأكد منه قبل الاعتماد. الأرقام الحساسة مخفية جزئياً، والمستندات ما تظهرش للزبائن.',
              style: TextStyle(
                  fontSize: 13.5, height: 1.85, color: Color(0xFF405767)),
            ),
          ),
          _admSection(
            PhosphorIcons.package(PhosphorIconsStyle.duotone),
            'منتجاته الجاهزة للعرض',
            chip: 'مش منشورة قبل الاعتماد',
          ),
          for (final p in s.products) _productRow(p),
          const SizedBox(height: 20),
          _rSurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
                        size: 21, color: PandaColors.deep),
                    const SizedBox(width: 8),
                    const Text(
                      'قرارك بعد المراجعة',
                      style: TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: PandaColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (decided) ...[
                  _admPill(s.decidedLabel!, s.decidedKind),
                  const SizedBox(height: 6),
                  Text(
                    s.decidedNote!,
                    style: const TextStyle(
                        fontSize: 13, height: 1.75, color: PandaColors.grey500),
                  ),
                ] else ...[
                  const Text(
                    'راجعت الأوراق وهدرزت مع المتجر؟ الاعتماد والرفض بالضغط المطوّل 1.8 ثانية والإفلات قبل ما يكمل الشريط يلغي، وطلب استكمال الأوراق بضغطة واحدة. كل قرار ينسجل في سجل تدقيق الإدارة.',
                    style: TextStyle(
                        fontSize: 13, height: 1.75, color: PandaColors.grey500),
                  ),
                  if (!s.allDocsOk) ...[
                    const SizedBox(height: 6),
                    const Text(
                      'الاعتماد مقفل توا: في ورقة ناقصة، فاطلب استكمالها أو ارفض — شارة «متجر موثّق» ما تنعطاش بأوراق ناقصة.',
                      style: TextStyle(
                          fontSize: 13,
                          height: 1.75,
                          fontWeight: FontWeight.w700,
                          color: PandaColors.ink),
                    ),
                  ],
                ],
                const SizedBox(height: 10),
                _admHoldButton(
                  label: 'اعتمد ووثّق المتجر',
                  icon: PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
                  height: 52,
                  onConfirmed: (!s.allDocsOk || decided)
                      ? null
                      : () {
                          widget.onDecide('approved');
                          setState(() {});
                        },
                ),
                const SizedBox(height: 10),
                _admTapButton(
                  label: 'اطلب استكمال الأوراق',
                  icon: PhosphorIcons.briefcase(PhosphorIconsStyle.duotone),
                  ghost: true,
                  height: 52,
                  onPressed: decided
                      ? null
                      : () {
                          widget.onDecide('docs');
                          setState(() {});
                        },
                ),
                const SizedBox(height: 10),
                _admHoldButton(
                  label: 'ارفض طلب الاعتماد',
                  icon: PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
                  kind: 'danger',
                  height: 52,
                  onConfirmed: decided
                      ? null
                      : () {
                          widget.onDecide('rejected');
                          setState(() {});
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    final facts = <(IconData, String, String)>[
      (
        PhosphorIcons.userCircle(PhosphorIconsStyle.fill),
        'صاحب المتجر',
        s.owner
      ),
      (
        PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
        'المدينة والمكان',
        '${s.city} · ${s.area}'
      ),
      (
        PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
        'النشاط',
        s.activity
      ),
      (
        PhosphorIcons.clock(PhosphorIconsStyle.duotone),
        'طلب الاعتماد',
        s.requested
      ),
    ];
    Widget fact((IconData, String, String) f) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(f.$1, size: 15, color: PandaColors.sky),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      f.$2,
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFA9C2D4)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                f.$3,
                style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.55,
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
              ),
            ],
          ),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topEnd,
          end: AlignmentDirectional.bottomStart,
          colors: [Color(0xFF123A52), PandaColors.ink],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: PandaColors.ink.withValues(alpha: 0.26),
            blurRadius: 44,
            offset: const Offset(0, 22),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(
                      color: PandaColors.sky.withValues(alpha: 0.4), width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  s.initial,
                  style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: PandaColors.sky,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.name,
                      style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 20,
                        height: 1.55,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${s.city} · ${s.area} · ${s.activity}\n${s.summary}',
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.7,
                          color: Color(0xFFCFE4F0)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _admPill(s.stateLabel, s.stateKind),
            ],
          ),
          const SizedBox(height: 15),
          Row(children: [
            Expanded(child: fact(facts[0])),
            const SizedBox(width: 8),
            Expanded(child: fact(facts[1])),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: fact(facts[2])),
            const SizedBox(width: 8),
            Expanded(child: fact(facts[3])),
          ]),
        ],
      ),
    );
  }

  Widget _docRow(_AdminDoc d) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: _rSurface(
        padding: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(PandaRadius.card),
          onTap: () => _openDoc(d),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: d.ok ? PandaColors.softBlue : PandaColors.warnBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(d.icon,
                      size: 23,
                      color: d.ok ? PandaColors.deep : PandaColors.warn),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.title,
                        style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 14.5,
                          height: 1.55,
                          fontWeight: FontWeight.w800,
                          color: PandaColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        d.desc,
                        style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.6,
                            color: PandaColors.grey500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _admPill(d.ok ? 'مكتمل' : 'ناقص', d.ok ? 'ok' : 'warn'),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(PhosphorIcons.eye(PhosphorIconsStyle.fill),
                            size: 15, color: PandaColors.deep),
                        const SizedBox(width: 4),
                        Text(
                          d.ok ? 'شوف المستند' : 'شوف شنو ناقص',
                          style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: PandaColors.deep),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _productRow(_AdminProduct p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: _rSurface(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: PandaColors.softBlue,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(p.icon, size: 28, color: PandaColors.deep),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 13.5,
                      height: 1.5,
                      fontWeight: FontWeight.w800,
                      color: PandaColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${p.meta} · يجهز ويغلف من مكانه',
                    style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.6,
                        color: PandaColors.grey500),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('${p.price} د.ل',
                style: priceStyle(size: 15, color: PandaColors.deep)),
          ],
        ),
      ),
    );
  }
}

/// Admin ↔ pending-store chat before approval (preview v-admin-chat):
/// recorded in-app, quick questions about the papers, auto demo reply.
class _AdminStoreChatScreen extends StatefulWidget {
  const _AdminStoreChatScreen({
    required this.store,
    required this.onDecide,
    this.initialText,
  });
  final _PendingStore store;
  final ValueChanged<String> onDecide;
  final String? initialText;
  @override
  State<_AdminStoreChatScreen> createState() => _AdminStoreChatScreenState();
}

class _AdminStoreChatScreenState extends State<_AdminStoreChatScreen> {
  late final _input = TextEditingController(text: widget.initialText ?? '');
  final _scroll = ScrollController();
  _PendingStore get s => widget.store;

  @override
  void initState() {
    super.initState();
    if (widget.initialText != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _admToast(
              context, 'جهزنا سؤالك على المستند — راجعه وابعت وقت ما تجهز.');
        }
      });
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  String _storeReply(String text) {
    if (RegExp(r'مخزن|مكان العمل|عقد|إيجار').hasMatch(text)) {
      return s.id == 'maktaba'
          ? 'العقد قريب يكمل توثيقه عند المحامي، وأول ما يوصلني بنرفعه في ملفي طول ونعلمكم هنا.'
          : 'المخزن الخاص جاهز، والبضاعة والتغليف عندي في المحل، والمندوب يستلم مني طول.';
    }
    if (RegExp(r'رخصة|سجل|نشاط').hasMatch(text)) {
      return 'رخصة النشاط سارية ومجددة، وصورتها مرفوعة في ملفي، ولو تحتاجوا نسخة أوضح نبعتها.';
    }
    if (RegExp(r'حساب|دفع|مصرف').hasMatch(text)) {
      return 'حساب الدفع باسمي نفسه، نفس اسم الهوية بالضبط.';
    }
    if (RegExp(r'هوية|بطاقة|صورة').hasMatch(text)) {
      return 'تمام، بنبعث صورة أوضح للهوية اليوم إن شاء الله.';
    }
    return 'تمام، وصلتني رسالتك. أنا جاهز لأي ورقة أو توضيح تحتاجوه قبل الاعتماد.';
  }

  void _send([String? preset]) {
    final msg = (preset ?? _input.text).trim();
    if (msg.isEmpty) {
      _admToast(context, 'اكتب رسالتك للمتجر أولاً.');
      return;
    }
    setState(() {
      s.thread.add((msg, true));
      _input.clear();
    });
    _scrollToEnd();
    _admToast(
        context, 'انبعثت رسالتك لـ${s.name} — المحادثة مسجلة داخل التطبيق.');
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      setState(() => s.thread.add((_storeReply(msg), false)));
      _scrollToEnd();
    });
  }

  Future<void> _openFile() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _AdminStoreReviewScreen(
        store: s,
        onDecide: widget.onDecide,
      ),
    ));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PandaColors.background,
      appBar: AppBar(
        backgroundColor: PandaColors.ink,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'محادثة الإدارة والمتجر',
              style: TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              'هدرز مع المتجر قبل الاعتماد، واسأله على أوراقه — الكلام داخل التطبيق ومسجل. .',
              style: TextStyle(
                  fontSize: 12.5,
                  height: 1.55,
                  fontWeight: FontWeight.w700,
                  color: Colors.white),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              children: [
                _rSurface(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      _admAvatar(s.initial),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.name,
                              style: const TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 16,
                                height: 1.55,
                                fontWeight: FontWeight.w900,
                                color: PandaColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${s.owner} · ${s.city} · أوراقه ${s.docsDone} من ${s.docs.length} مكتملة',
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  height: 1.6,
                                  color: PandaColors.grey500),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _admPill(s.stateLabel, s.stateKind),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _admTapButton(
                  label: 'افتح ملف المتجر وأوراقه',
                  icon: PhosphorIcons.briefcase(PhosphorIconsStyle.duotone),
                  ghost: true,
                  height: 52,
                  onPressed: _openFile,
                ),
                const SizedBox(height: 16),
                for (final m in s.thread) _bubble(m),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final q in s.quick)
                      InkWell(
                        borderRadius: BorderRadius.circular(PandaRadius.pill),
                        onTap: () => _send(q),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 9),
                          decoration: BoxDecoration(
                            color: PandaColors.softBlue,
                            borderRadius:
                                BorderRadius.circular(PandaRadius.pill),
                            border: Border.all(
                                color: PandaColors.sky.withValues(alpha: 0.5)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(PhosphorIcons.chatCircle(),
                                  size: 16, color: PandaColors.deep),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  q,
                                  style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: PandaColors.deep),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF6E9),
                    borderRadius: BorderRadius.circular(PandaRadius.md),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(PhosphorIcons.info(PhosphorIconsStyle.fill),
                          size: 19, color: PandaColors.warn),
                      const SizedBox(width: 9),
                      const Expanded(
                        child: Text(
                          'هذي محادثة اعتماد رسمية بين إدارة ATLAS والمتجر قبل ما يظهر للزبائن. أي وعد أو اتفاق هنا مسجل، والقرار النهائي من ملف المتجر بالضغط المطول.',
                          style: TextStyle(
                              fontSize: 12.5,
                              height: 1.75,
                              color: PandaColors.grey700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                16, 8, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: PandaColors.surface,
                borderRadius: BorderRadius.circular(PandaRadius.pill),
                boxShadow: [
                  BoxShadow(
                    color: PandaColors.ink.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      decoration: const InputDecoration(
                        hintText: 'اكتب رسالتك للمتجر...',
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsetsDirectional.only(start: 13),
                      ),
                      style:
                          const TextStyle(fontFamily: 'Thmanyah', fontSize: 14),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(PandaRadius.pill),
                    onTap: () => _send(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: PandaColors.ink,
                        shape: BoxShape.circle,
                      ),
                      child: Transform.scale(
                        scaleX: -1,
                        child: Icon(PhosphorIcons.paperPlaneTilt(),
                            size: 19, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble((String, bool) m) {
    final (text, me) = m;
    return Align(
      alignment: me
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          crossAxisAlignment:
              me ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  me ? 'إدارة ATLAS — انت' : s.name,
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: PandaColors.grey500),
                ),
                const SizedBox(width: 6),
                _admPill(
                    me ? 'الإدارة' : 'متجر ينتظر الاعتماد', me ? 'ink' : 'sky'),
              ],
            ),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: me ? PandaColors.ink : PandaColors.surface,
                borderRadius: const BorderRadiusDirectional.only(
                  topStart: Radius.circular(6),
                  topEnd: Radius.circular(18),
                  bottomStart: Radius.circular(18),
                  bottomEnd: Radius.circular(18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: PandaColors.ink.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.85,
                  color: me ? Colors.white : PandaColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Store: product CRUD (own stock and prices, at the store itself)
// ---------------------------------------------------------------------------

class StoreCrudSection extends StatefulWidget {
  const StoreCrudSection({super.key});
  @override
  State<StoreCrudSection> createState() => _StoreCrudSectionState();
}

class _StoreCrudSectionState extends State<StoreCrudSection> {
  // Real demo product photos (same source as customer feed).
  final _products = <Map<String, Object?>>[
    {
      'name': DemoData.products[0].name,
      'price': DemoData.products[0].price,
      'stock': 24,
      'imageUrl': DemoData.products[0].imageUrl,
    },
    {
      'name': DemoData.products[1].name,
      'price': DemoData.products[1].price,
      'stock': 3,
      'imageUrl': DemoData.products[1].imageUrl,
    },
    {
      'name': DemoData.products[5].name,
      'price': DemoData.products[5].price,
      'stock': 0,
      'imageUrl': DemoData.products[5].imageUrl,
    },
  ];

  String _status(int stock) =>
      stock == 0 ? 'نفد من المخزون' : (stock <= 5 ? 'قرب يخلص' : 'متوفر');
  Color _statusColor(int stock) => stock == 0
      ? PandaColors.badgeRed
      : (stock <= 5 ? PandaColors.amber : PandaColors.success);

  Future<void> _addOrEdit([int? index]) async {
    final result = await Navigator.of(context).push<Map<String, Object?>>(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(
          initialName:
              index == null ? null : _products[index]['name'] as String,
          initialPrice:
              index == null ? null : _products[index]['price'] as double,
          initialStock: index == null ? null : _products[index]['stock'] as int,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      final merged = <String, Object?>{
        if (index != null) ..._products[index],
        ...result,
        'imageUrl': result['imageUrl'] ??
            (index == null
                ? DemoData.products[2].imageUrl
                : _products[index]['imageUrl']),
      };
      if (index == null) {
        _products.insert(0, merged);
      } else {
        _products[index] = merged;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // TODO(codex): store product CRUD + images + own stock/prices,
    // RLS store-own rows only. Delete stays hold-to-confirm (Desing.md).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rSectionTitle('منتجاتي ومخزوني', chip: ''),
        PandaTapButton(
          label: 'ضيف منتج جديد',
          icon: PhosphorIcons.plus(),
          onPressed: () => _addOrEdit(),
        ),
        if (_products.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 14),
            child: Text('ما عندكش منتجات معروضة توا — ضيف أول منتج.'),
          ),
        for (var i = 0; i < _products.length; i++) ...[
          const SizedBox(height: 12),
          _productCard(context, i),
        ],
        const SizedBox(height: 10),
        const Text(
          'المخزون عندك في متجرك أنت — أنت تجهز وتغلّف، والمندوب '
          'يستلم منك طول.',
          style: TextStyle(
            fontSize: 13.5,
            height: 1.55,
            color: PandaColors.mutedText,
          ),
        ),
      ],
    );
  }

  /// Product row: real photo, name + stock/status at full width,
  /// price, then edit/photos (tap) and delete (hold) below the text.
  Widget _productCard(BuildContext context, int index) {
    final product = _products[index];
    final name = product['name'] as String;
    final price = product['price'] as double;
    final stock = product['stock'] as int;
    final imageUrl = product['imageUrl'] as String?;
    return _rSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(PandaRadius.md),
                child: imageUrl == null
                    ? Container(
                        width: 60,
                        height: 60,
                        color: PandaColors.softBlue,
                        child: Icon(PhosphorIcons.package(),
                            size: 32, color: PandaColors.deep))
                    : Image.network(
                        imageUrl,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        semanticLabel: name,
                        errorBuilder: (a, b, c) => Container(
                            width: 60,
                            height: 60,
                            color: PandaColors.softBlue,
                            child: Icon(PhosphorIcons.package(),
                                size: 32, color: PandaColors.deep)),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.55,
                        color: PandaColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _rBadge('المخزون: $stock'),
                        _rBadge(_status(stock), color: _statusColor(stock)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text('${price.toStringAsFixed(0)} د.ل',
                  maxLines: 1, softWrap: false, style: priceStyle(size: 17)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _addOrEdit(index),
                  icon: Icon(PhosphorIcons.pencilSimple(), size: 18),
                  label: Text(tr('تعديل')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => demoSheet(
                    context,
                    Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          sheetTitle(
                              context, 'صور $name', 'صور المنتج الحقيقية'),
                          if (imageUrl != null)
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(PandaRadius.md),
                              child: Image.network(imageUrl,
                                  height: 200,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (a, b, c) => Container(
                                      height: 200,
                                      color: PandaColors.softBlue)),
                            ),
                          const SizedBox(height: 12),
                          SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: Text(tr('تمام')))),
                        ]),
                  ),
                  icon: Icon(PhosphorIcons.images(), size: 18),
                  label: const Text('الصور'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'ملاحظة تدقيق: حذف المنتج بالضغط المطول بعد تأكيد واضح، '
            'وينسجل من حذف ومتى في سجل التدقيق في النسخة الحقيقية.',
            style: TextStyle(fontSize: 13.5, height: 1.5),
          ),
          const SizedBox(height: 8),
          HoldToConfirmButton(
            label: 'حذف المنتج — اضغط مطولاً',
            icon: PhosphorIcons.trash(),
            height: 44,
            backgroundColor: PandaColors.badgeRed,
            onConfirmed: () => demoSheet(
              context,
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sheetTitle(
                      context,
                      'تحذف «$name»؟',
                      'المنتج يختفي من متجرك ومخزونك المعروض، والطلبات '
                          'القديمة تقعد في سجلها. ملاحظة تدقيق: الحذف ينسجل '
                          'باسم المنفذ والوقت، والمعاينة تحذف من الشاشة بس.'),
                  HoldToConfirmButton(
                    height: 44,
                    label: 'تأكيد حذف المنتج — اضغط مطولاً',
                    icon: PhosphorIcons.trash(),
                    backgroundColor: PandaColors.badgeRed,
                    onConfirmed: () {
                      Navigator.of(context).pop();
                      setState(() => _products.removeAt(index));
                    },
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('إلغاء — خلّي المنتج'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
