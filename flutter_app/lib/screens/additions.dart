import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../data/demo_data.dart';
import '../widgets/panda_map.dart';
import 'final_pages.dart';
import 'gaps.dart';
import 'orders_screen.dart';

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
  String _filter = 'الكل';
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
                        const Text('612 تقييم — بيانات معاينة'),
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
                    for (final f in ['الكل', 'الأحدث', 'الأعلى', 'مع صور'])
                      ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  PandaTapButton(
                    label: 'قيّم المتجر',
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
                  label: 'انشر التقييم',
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
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('أهلاً بيك في ATLAS',
            style: Theme.of(context).textTheme.headlineSmall),
        const Text('دخولك برقم هاتفك ورمز تأكيد يوصلك برسالة. بيانات معاينة'),
        const SizedBox(height: 20),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
              labelText: 'رقم الهاتف',
              hintText: '09xxxxxxxx',
              errorText: _error,
              border: const OutlineInputBorder()),
        ),
        const SizedBox(height: 14),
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
          const SizedBox(height: 16),
          const Text('انبعت الرمز لرقمك — في المعاينة أي رمز من 4 أرقام يمشي.'),
          const SizedBox(height: 12),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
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
  const AddressPinScreen({super.key});
  @override
  Widget build(BuildContext context) => const AtlasAddressPinScreen();
}

/// Delegates to the final preview-exact page (v-notifications).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => const AtlasNotificationsScreen();
}

/// Delegates to the final preview-exact page (v-support).
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key, this.roleLabel = 'دعم ATLAS'});
  final String roleLabel;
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
  int _attempt = 0; // 0 idle, 1 failed, 2 retried ok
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
              subtitle: const Text('دبوس العنوان محفوظ — بيانات معاينة'),
              trailing: TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const AddressPinScreen())),
                child: const Text('غيّر'),
              ),
            ),
            const Divider(),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text('رسوم التوصيل'), Text('تظهر قبل التأكيد')],
            ),
            const SizedBox(height: 6),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text('وقت التوصيل المتوقع'), Text('اليوم')],
            ),
            const SizedBox(height: 6),
            const Text(
                'طرق الدفع (معاينة، مش ثابتة): معاملات · سداد · إدفعلي · موبي كاش · محفظة ATLAS'),
            const SizedBox(height: 12),
            if (_attempt == 1)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: const Color(0xFFFDECEC),
                    borderRadius: BorderRadius.circular(PandaRadius.md)),
                child: const Text(
                    'فشل الدفع — ما انخصم شي وما صارش طلب مكرر. عاود المحاولة.'),
              ),
            if (_attempt == 2)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: PandaColors.softBlue,
                    borderRadius: BorderRadius.circular(PandaRadius.md)),
                child: const Text('نجحت إعادة المحاولة — بيانات معاينة'),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => setState(() => _attempt = _attempt == 1 ? 2 : 1),
              icon: Icon(PhosphorIcons.arrowCounterClockwise()),
              label: Text(_attempt == 1
                  ? 'عاود المحاولة بلا طلب مكرر'
                  : 'محاكاة فشل الدفع وإعادة المحاولة'),
            ),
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
              sheetTitle(sheet, kind,
                  'القواعد والمهل تظهر قبل التأكيد — بيانات معاينة'),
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
                      child: const Text('إلغاء'))),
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
            const Text('قبل تجهيز المتجر تقدر تلغي، وبعد الاستلام تفتح طلب '
                'إرجاع ويرجع الطرد للمتجر نفسه. حقك في الاسترجاع '
                'محفوظ لو ثبتت المشكلة، والقواعد والمهل تظهر هنا '
                'قبل ما تأكد.'),
            const SizedBox(height: 12),
            if (_done != null)
              Chip(label: Text('انبعت طلبك: $_done — بيانات معاينة'))
            else
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _form('إلغاء الطلب'),
                    child: const Text('إلغاء الطلب'),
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
  const CourierTabs({super.key});
  @override
  State<CourierTabs> createState() => _CourierTabsState();
}

class _CourierTabsState extends State<CourierTabs> {
  int _tab = 0;
  bool _available = true;
  bool _consented = true;
  bool _appClosed = false;

  /// Agent.md: leaving مساري during an active trip pauses location.
  bool _paused = false;
  bool _picked = false;

  /// active | failed | delivered | returned
  String _delivery = 'active';
  String _offer = 'open'; // open | accepted | rejected
  final _photos = <String, bool>{
    'pickup': false,
    'proof': false,
    'return': false,
  };
  int _earn = 86;
  int _done = 4;
  bool _followMe = false;
  String? _thread; // customer | store
  bool _supportOpen = false;
  bool _privacyOpen = false;
  DateTime _lastUpdate = DateTime.now();

  final _pickupCode = TextEditingController();
  final _deliverCode = TextEditingController();
  final _returnCode = TextEditingController();
  final _threadInput = TextEditingController();
  final _supportRef = TextEditingController();
  final _supportMsg = TextEditingController();
  String _supportTopic = '';
  final _supportTickets = <(String, String, String)>[
    ('سؤال على أجر مهمة #P-1040', 'الدعم رد عليك وطلب صورة المنتج', 'بانتظارك'),
  ];

  final _history = <(String, String, int)>[
    ('طلب #P-1031 · دار الأناقة', 'كملتها 11:20 صباحاً · إثبات بالرمز', 18),
    (
      'طلب #P-1035 · سوق المدينة',
      'كملتها 12:05 ظهراً · إثبات بالرمز والصورة',
      16
    ),
    ('طلب #P-1038 · بيت النور', 'كملتها 1:40 ظهراً · إثبات بالرمز', 24),
    (
      'طلب #P-1040 · متجر الواحة للعطور',
      'كملتها 3:15 عصراً · إثبات بالرمز',
      28
    ),
  ];

  final _threadMsgs = <String, List<(String, bool)>>{
    'customer': [
      (
        'أهلاً بيك، العنوان واضح عندك؟ البيت قريب من الشارع الرئيسي في حي الأندلس.',
        false
      ),
    ],
    'store': [
      (
        'أهلاً يوسف، الطرد جاهز عند نقطة الاستلام ومغلق. رمز الاستلام يعطيهولك الموظف عند الباب.',
        false
      ),
    ],
  };

  @override
  void dispose() {
    _pickupCode.dispose();
    _deliverCode.dispose();
    _returnCode.dispose();
    _threadInput.dispose();
    _supportRef.dispose();
    _supportMsg.dispose();
    super.dispose();
  }

  String get _stage {
    if (_delivery == 'delivered' || _delivery == 'returned') return 'done';
    if (_delivery == 'failed') return 'return';
    return _picked ? 'deliver' : 'pickup';
  }

  bool get _activeTask => _delivery == 'active' || _delivery == 'failed';
  bool get _trackingLive =>
      _consented && _available && !_appClosed && !_paused && _activeTask;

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
                fontFamily: 'Thmanyah', fontSize: 13.5, height: 1.5)),
        backgroundColor: PandaColors.ink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ));
  }

  void _goTab(int i) {
    setState(() {
      if (_tab == 1 && i != 1 && _activeTask) {
        // Leaving مساري mid-trip: location pauses (Agent.md), the
        // return-to-delivery banner appears on the other tabs.
        _paused = true;
        _lastUpdate = DateTime.now();
      }
      if (i == 1) _paused = false;
      _tab = i;
      if (i != 2) {
        _thread = null;
        _supportOpen = false;
      }
      if (i != 3) _privacyOpen = false;
    });
    if (_paused && i != 1) {
      _toast('طلعت من شاشة التوصيل — توقف تحديث موقعك مؤقتاً، والزبون يشوف '
          'حالة التوقف وآخر تحديث. اضغط «الرجوع للتوصيل» باش يكمل.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: IndexedStack(
            index: _tab,
            children: [_tasks(), _route(), _messages(), _earnings()],
          ),
        ),
        if (_paused && _activeTask && _tab != 1) _returnBanner(),
        _courierBar(),
      ],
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

  /// Preview bottom bar: مهامي moped / مساري map-pin / الرسائل chat (1) /
  /// أرباحي coins, glass capsule, ink lens + sky Fill icon when active.
  Widget _courierBar() {
    final tabs = <(String, IconData, IconData)>[
      (
        'مهامي',
        PhosphorIcons.moped(),
        PhosphorIcons.moped(PhosphorIconsStyle.fill)
      ),
      (
        'مساري',
        PhosphorIcons.mapPin(),
        PhosphorIcons.mapPin(PhosphorIconsStyle.fill)
      ),
      (
        'الرسائل',
        PhosphorIcons.chatCircle(),
        PhosphorIcons.chatCircle(PhosphorIconsStyle.fill)
      ),
      (
        'أرباحي',
        PhosphorIcons.coins(),
        PhosphorIcons.coins(PhosphorIconsStyle.fill)
      ),
    ];
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
        child: GlassSurface(
          radius: PandaRadius.pill,
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(PandaRadius.pill),
                    onTap: () => _goTab(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      height: 56,
                      decoration: BoxDecoration(
                        color: _tab == i ? PandaColors.ink : Colors.transparent,
                        borderRadius: BorderRadius.circular(PandaRadius.pill),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Badge(
                            isLabelVisible: i == 2,
                            label: const Text('1'),
                            backgroundColor: PandaColors.badgeRed,
                            child: Icon(
                              _tab == i ? tabs[i].$3 : tabs[i].$2,
                              size: 23,
                              color: _tab == i
                                  ? PandaColors.sky
                                  : PandaColors.grey500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tabs[i].$1,
                            style: TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 13,
                              fontWeight:
                                  _tab == i ? FontWeight.w800 : FontWeight.w500,
                              color: _tab == i
                                  ? Colors.white
                                  : PandaColors.grey500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // --- shared preview primitives (sizes/colors from preview CSS) ---------

  Widget _head(String title, String sub, {VoidCallback? onBack}) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBack != null) ...[
            InkWell(
              onTap: onBack,
              customBorder: const CircleBorder(),
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: Icon(PhosphorIcons.arrowRight(),
                    size: 20, color: PandaColors.ink),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: PandaColors.ink)),
                const SizedBox(height: 2),
                Text(sub,
                    style: const TextStyle(
                        fontSize: 13, height: 1.6, color: PandaColors.grey500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sec(IconData icon, String title, {Widget? pill}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 22, 0, 11),
      child: Row(
        children: [
          Icon(icon, size: 20, color: PandaColors.deep),
          const SizedBox(width: 8),
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: PandaColors.ink)),
          ),
          if (pill != null) pill,
        ],
      ),
    );
  }

  Widget _pill(String label, {String kind = 'sky', IconData? icon}) {
    final (bg, fg) = switch (kind) {
      'ok' => (PandaColors.okBg, PandaColors.success),
      'warn' => (PandaColors.warnBg, PandaColors.warn),
      'ink' => (PandaColors.ink, Colors.white),
      _ => (PandaColors.softBlue, PandaColors.deep),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
        ],
        Text(label,
            style: TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: fg)),
      ]),
    );
  }

  Widget _card({required Widget child, bool offer = false, bool dim = false}) {
    return Opacity(
      opacity: dim ? 0.75 : 1,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: offer
              ? Border.all(
                  color: PandaColors.sky.withValues(alpha: 0.7), width: 1.5)
              : null,
          boxShadow: [
            BoxShadow(
              color: PandaColors.ink.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: child,
      ),
    );
  }

  Widget _letterAvatar(String letter,
      {bool soft = false, double size = 48, double radius = 15}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: soft ? PandaColors.softBlue : PandaColors.ink,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(letter,
          style: TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: soft ? PandaColors.deep : PandaColors.sky)),
    );
  }

  Widget _payBox(String amount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
          color: PandaColors.softBlue, borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Text(amount,
            style: const TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 18,
                fontWeight: FontWeight.w900,
                height: 1.25,
                color: PandaColors.deep)),
        const Text('أجرك',
            style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: PandaColors.grey700)),
      ]),
    );
  }

  Widget _metaChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
          color: PandaColors.grey100, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: PandaColors.deep),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: PandaColors.grey700)),
      ]),
    );
  }

  Widget _note(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 11, 2, 0),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12.5, height: 1.75, color: PandaColors.grey500)),
      );

  /// One-tap preview button (.btn / .btn.sky=deep / .btn.ghost / danger).
  Widget _tapBtn(String label, IconData icon, VoidCallback? onTap,
      {String kind = 'ink', double height = 48}) {
    final (bg, fg, border) = switch (kind) {
      'sky' => (PandaColors.deep, Colors.white, null),
      'ghost' => (Colors.white, PandaColors.ink, PandaColors.border),
      'danger' => (Colors.white, PandaColors.badgeRed, const Color(0xFFF0B9B9)),
      _ => (PandaColors.ink, Colors.white, null),
    };
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border:
                border == null ? null : Border.all(color: border, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 19, color: kind == 'ghost' ? PandaColors.deep : fg),
              const SizedBox(width: 8),
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: fg)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _holdBtn(String label, IconData icon, VoidCallback? onConfirmed,
      {Color bg = PandaColors.deep,
      Color fg = Colors.white,
      Duration duration = const Duration(milliseconds: 1800)}) {
    return HoldToConfirmButton(
      label: label,
      icon: icon,
      backgroundColor: bg,
      foregroundColor: fg,
      fillColor: PandaColors.sky.withValues(alpha: 0.55),
      holdDuration: duration,
      height: 48,
      onConfirmed: onConfirmed,
    );
  }

  Widget _photoBtn(String kind, String label, String takenLabel) {
    final taken = _photos[kind]!;
    return Padding(
      padding: const EdgeInsets.only(top: 11),
      child: InkWell(
        onTap: () {
          setState(() => _photos[kind] = !taken);
          final labels = {
            'pickup': 'صورة الطرد عند الاستلام',
            'proof': 'صورة إثبات التسليم',
            'return': 'صورة الطرد عند الإرجاع',
          };
          _toast(!taken
              ? 'انحفظت ${labels[kind]} في سجل المهمة (معاينة).'
              : 'انشالت ${labels[kind]} (معاينة).');
        },
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 52),
          decoration: BoxDecoration(
            color: taken ? PandaColors.okBg : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
                color: taken
                    ? PandaColors.success.withValues(alpha: 0.45)
                    : PandaColors.grey300,
                width: 1.5),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(PhosphorIcons.camera(PhosphorIconsStyle.duotone),
                size: 21,
                color: taken ? PandaColors.success : PandaColors.deep),
            const SizedBox(width: 9),
            Flexible(
              child: Text(taken ? takenLabel : label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: taken ? PandaColors.success : PandaColors.ink)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _codeField(TextEditingController c, String label, String hint) {
    return Padding(
      padding: const EdgeInsets.only(top: 13),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PandaColors.grey700)),
        const SizedBox(height: 7),
        TextField(
          controller: c,
          keyboardType: TextInputType.number,
          maxLength: 4,
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 19,
              fontWeight: FontWeight.w900,
              letterSpacing: 5),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: const TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
                color: PandaColors.grey500),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    const BorderSide(color: PandaColors.border, width: 1.5)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    const BorderSide(color: PandaColors.border, width: 1.5)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    const BorderSide(color: PandaColors.deep, width: 2)),
          ),
        ),
      ]),
    );
  }

  bool _codeOk(TextEditingController c) =>
      RegExp(r'^[0-9٠-٩]{4}$').hasMatch(c.text.trim());

  Widget _row({
    Widget? leading,
    required String title,
    required String sub,
    Widget? trailing,
    VoidCallback? onTap,
    bool dim = false,
  }) {
    return Opacity(
      opacity: dim ? 0.75 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          margin: const EdgeInsets.only(bottom: 9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: PandaColors.ink.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(children: [
            if (leading != null) ...[leading, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            height: 1.45,
                            color: PandaColors.ink)),
                    const SizedBox(height: 2),
                    Text(sub,
                        style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.6,
                            color: PandaColors.grey500)),
                  ]),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing],
          ]),
        ),
      ),
    );
  }

  Widget _ric(IconData icon, {Color? bg, Color? fg, double size = 42}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          color: bg ?? PandaColors.softBlue,
          borderRadius: BorderRadius.circular(13)),
      child: Icon(icon, size: 22, color: fg ?? PandaColors.deep),
    );
  }

  Widget _unread(String n) => Container(
        constraints: const BoxConstraints(minWidth: 21, minHeight: 21),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
            color: PandaColors.badgeRed,
            borderRadius: BorderRadius.circular(999)),
        alignment: Alignment.center,
        child: Text(n,
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.white)),
      );

  Widget _sysNote(IconData icon, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
          color: const Color(0xFFFDF6E9),
          borderRadius: BorderRadius.circular(16)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 19, color: PandaColors.warn),
        const SizedBox(width: 9),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 12, height: 1.75, color: PandaColors.grey700)),
        ),
      ]),
    );
  }

  Widget _kpis(List<(IconData, String, String)> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: PandaColors.ink.withValues(alpha: 0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(items[i].$1, size: 23, color: PandaColors.deep),
                      const SizedBox(height: 7),
                      Text(items[i].$2,
                          style: const TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              color: PandaColors.ink)),
                      Text(items[i].$3,
                          style: const TextStyle(
                              fontSize: 12, color: PandaColors.grey500)),
                    ]),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Live tracking strip (.trackstrip): live green / stopped warn / idle.
  Widget _trackStrip({bool withPrivacyBtn = false, bool inCard = false}) {
    final (kind, title, sub) = _locStatus();
    final dotColor = kind == 'live'
        ? const Color(0xFF22A06B)
        : kind == 'stopped'
            ? PandaColors.warn
            : PandaColors.grey300;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      margin: EdgeInsets.only(bottom: inCard ? 4 : 12),
      decoration: BoxDecoration(
        color: inCard ? PandaColors.background : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: inCard
            ? null
            : [
                BoxShadow(
                  color: PandaColors.ink.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Row(children: [
        Container(
          width: 13,
          height: 13,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
            boxShadow: kind == 'live'
                ? [
                    BoxShadow(
                        color: dotColor.withValues(alpha: 0.35),
                        blurRadius: 0,
                        spreadRadius: 5)
                  ]
                : null,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    height: 1.45,
                    color: kind == 'live'
                        ? PandaColors.success
                        : PandaColors.ink)),
            const SizedBox(height: 2),
            Text(sub,
                style: const TextStyle(
                    fontSize: 12, height: 1.65, color: PandaColors.grey500)),
          ]),
        ),
        if (withPrivacyBtn) ...[
          const SizedBox(width: 8),
          _tapBtn('الخصوصية', PhosphorIcons.lockKey(), () => _goTab(3),
              kind: 'ghost', height: 42),
        ],
      ]),
    );
  }

  (String, String, String) _locStatus() {
    if (_appClosed) {
      return (
        'stopped',
        'التتبع واقف — التطبيق مغلق',
        'سكّرت التطبيق نهائياً (محاكاة)، فوقف التتبع فوراً. الزبون يشوف آخر '
            'موقع معروف ووقت آخر تحديث، بلا حركة وهمية.'
      );
    }
    if (!_consented) {
      return (
        'stopped',
        'التتبع واقف — بلا موافقة',
        'ما وافقتش على مشاركة موقعك، فما تقدرش تكون متاح ولا تستلم مهام. '
            'فعّل التوفر واقرأ شاشة الموافقة.'
      );
    }
    if (_paused && _activeTask) {
      return (
        'stopped',
        'التتبع واقف مؤقتاً — طلعت من شاشة التوصيل',
        'توقف تحديث موقعك مؤقتاً وآخر تحديث $_lastUpdateLabel. الزبون يشوف '
            'حالة التوقف ووقت آخر تحديث — اضغط «الرجوع للتوصيل» باش يكمل.'
      );
    }
    if (_trackingLive) {
      return (
        'live',
        'موقعك يتبع توا',
        'انت متاح وعندك مهمة جارية — زبون هذا الطلب بس يشوف موقعك أثناء '
            'التوصيل، والمنصة للتشغيل والسلامة.'
      );
    }
    if (_available) {
      return (
        '',
        'متاح — بلا تتبع زبون',
        'موقعك يشارك مع المنصة باش توصلك مهام قريبة، وما فيش زبون يشوفك لين '
            'تبدأ توصيل جارٍ.'
      );
    }
    return (
      'stopped',
      'التتبع واقف — غير متاح',
      'انت خارج التوفر/الوردية، فموقعك ما يتتبعش وما توصلكش مهام جديدة لين '
          'ترجع متاح.'
    );
  }

  Widget _demoStep(String text, List<Widget> buttons) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PandaColors.grey300, width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(PhosphorIcons.eye(PhosphorIconsStyle.fill),
              size: 15, color: PandaColors.deep),
          const SizedBox(width: 6),
          const Text('محاكاة للمعاينة بس ',
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: PandaColors.deep)),
          const Text('— خصوصية الموقع',
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: PandaColors.grey500)),
        ]),
        const SizedBox(height: 5),
        Text(text,
            style: const TextStyle(
                fontSize: 12.5, height: 1.75, color: PandaColors.grey700)),
        const SizedBox(height: 11),
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(height: 9),
          buttons[i],
        ],
      ]),
    );
  }

  // --- مهامي ---------------------------------------------------------------

  Widget _tasks() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Column(children: [
            _head('مهامي',
                'يوسف بن عمر · دراجة توصيل زرقاء · طرابلس. أجرك يبان قبل ما تقبل أي مهمة.'),
            _availCard(),
            _courierBag(),
            _trackStrip(withPrivacyBtn: true),
            _demoStep(
              'سكّر التطبيق نهائياً وشوف التتبع يوقف فوراً، وبعدها بدّل للزبون '
              'وشوف «توقف تحديث موقع المندوب» وآخر تحديث. أو حاكي أول مرة باش '
              'تشوف شاشة موافقة الموقع قبل أول توفر.',
              [
                _tapBtn(
                    _appClosed
                        ? 'حاكي فتح التطبيق والرجوع متاحاً'
                        : 'حاكي إغلاق التطبيق نهائياً',
                    PhosphorIcons.lockKey(PhosphorIconsStyle.duotone),
                    _toggleAppClosed,
                    kind: 'ghost',
                    height: 52),
                _tapBtn(
                    'حاكي أول مرة (بلا موافقة موقع)',
                    PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
                    _simulateFirstTime,
                    kind: 'ghost',
                    height: 52),
              ],
            ),
            _kpis([
              (
                PhosphorIcons.package(PhosphorIconsStyle.duotone),
                '$_done',
                'توصيلات كملتها اليوم'
              ),
              (
                PhosphorIcons.coins(PhosphorIconsStyle.duotone),
                '$_earn د.ل',
                'أرباحك اليوم لين توا'
              ),
            ]),
          ]),
        ),
        StaggeredEntrance(
          index: 1,
          child: Column(children: [
            _sec(PhosphorIcons.bell(PhosphorIconsStyle.duotone),
                'مهمة جديدة ليك',
                pill: _offerPill()),
            _offerCard(),
          ]),
        ),
        StaggeredEntrance(
          index: 2,
          child: Column(children: [
            _sec(PhosphorIcons.moped(PhosphorIconsStyle.duotone),
                'مهمتك الجارية',
                pill: _taskPill()),
            _currentTaskCard(),
            _sysNote(PhosphorIcons.info(PhosphorIconsStyle.fill),
                'عهدة الطرد تنحفظ بسجل واضح من الاستلام للتسليم: صورة ورمز عند كل خطوة. الدفع والكلام داخل التطبيق بس، وأي اتفاق برا المنصة ما تضمنوش.'),
          ]),
        ),
      ],
    );
  }

  Widget _availCard() {
    final busy = !_available || _appClosed || !_consented;
    final (title, sub) = _appClosed
        ? (
            'التطبيق مغلق نهائياً (محاكاة)',
            'التتبع واقف فوراً — افتح التطبيق وارجع متاح باش يكمل تحديث موقعك.'
          )
        : !_consented
            ? (
                'لازم توافق على الموقع أولاً',
                'بلا موافقة صريحة ما تقدرش تكون متاح ولا تستلم مهام. اضغط مفتاح التوفر واقرأ التفاصيل.'
              )
            : _available && _activeTask
                ? (
                    'انت متاح توا',
                    'موقعك يتبع توا لأن عندك مهمة جارية — زبون هذا الطلب بس يشوفك أثناء التوصيل.'
                  )
                : _available
                    ? (
                        'انت متاح توا',
                        'المهام القريبة توصلك. ما فيش زبون يشوف موقعك لين تبدأ توصيل جارٍ.'
                      )
                    : (
                        'انت غير متاح',
                        'التتبع واقف، وما توصلكش مهام جديدة لين ترجع متاح.'
                      );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: busy
              ? [PandaColors.grey700, PandaColors.ink]
              : [PandaColors.deep, PandaColors.ink],
          stops: const [0, 0.84],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(15)),
          child: Icon(PhosphorIcons.moped(PhosphorIconsStyle.duotone),
              size: 25, color: busy ? PandaColors.grey300 : PandaColors.sky),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    height: 1.45,
                    color: Colors.white)),
            const SizedBox(height: 2),
            Text(sub,
                style: const TextStyle(
                    fontSize: 12, height: 1.65, color: Color(0xFFCFE4F0))),
          ]),
        ),
        const SizedBox(width: 8),
        Switch(
          value: _available && !_appClosed,
          activeTrackColor: const Color(0xFF22A06B),
          inactiveTrackColor: Colors.white.withValues(alpha: 0.28),
          onChanged: (_) => _toggleAvail(),
        ),
      ]),
    );
  }

  Widget _courierBag() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
          color: PandaColors.ink, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        // Shopping-bag identity: ATLAS bag mark (white/sky on ink).
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(
            'assets/images/atlas-app-icon-bag.png',
            height: 40,
            width: 40,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(
                PhosphorIcons.shoppingBag(PhosphorIconsStyle.fill),
                size: 36,
                color: PandaColors.sky),
          ),
        ),
        const SizedBox(width: 13),
        const Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('حقيبة مندوب أطلس',
                style: TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    height: 1.5,
                    color: Colors.white)),
            SizedBox(height: 2),
            Text(
                'شعار أبيض بهمزة سماوية على حقيبتك — الزبون يعرفك من أول نظرة.',
                style: TextStyle(
                    fontSize: 12, height: 1.65, color: Color(0xFFB9CBD8))),
          ]),
        ),
        const SizedBox(width: 8),
        Icon(PhosphorIcons.handbag(PhosphorIconsStyle.duotone),
            size: 24, color: PandaColors.sky),
      ]),
    );
  }

  Widget _offerPill() {
    if (_offer == 'accepted') {
      return _pill('مقبولة · بعد مهمتك الجارية', kind: 'ok');
    }
    if (_offer == 'rejected') return _pill('مرفوضة', kind: 'warn');
    if (!_consented) return _pill('لازم موافقة الموقع', kind: 'warn');
    return _available
        ? _pill('تنتظر قرارك')
        : _pill('انت غير متاح', kind: 'warn');
  }

  Widget _offerCard() {
    final note = _offer == 'accepted'
        ? 'قبلت المهمة بأجر 18 د.ل — تبداها بعد ما تكمل مهمتك الجارية، ومسارها يظهر في «مساري».'
        : _offer == 'rejected'
            ? 'رفضت هذي المهمة، وبتتعرض على مندوب ثاني. لو رجعت متاح توصلك مهام جديدة.'
            : !_consented
                ? 'بلا موافقة صريحة على الموقع ما تقدرش تكون متاح ولا تقبل مهام — فعّل التوفر من فوق واقرأ شاشة الموافقة. أجر هذي المهمة 18 د.ل.'
                : _available
                    ? 'أجرك 18 د.ل ثابت وموضح قبل القبول، وينضاف لأرباحك أول ما تكمل التسليم بإثباته.'
                    : 'انت غير متاح توا والتتبع واقف — ارجع «متاح» من فوق باش تقبل مهام جديدة. أجر هذي المهمة 18 د.ل.';
    return _card(
      offer: true,
      dim: _offer == 'rejected',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _letterAvatar('د', soft: true),
          const SizedBox(width: 12),
          const Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('طلب #P-1048 · دار الأناقة',
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      height: 1.5,
                      color: PandaColors.ink)),
              SizedBox(height: 2),
              Text('استلام من المتجر في طرابلس · توصيل لحي الأندلس',
                  style: TextStyle(
                      fontSize: 12, height: 1.65, color: PandaColors.grey500)),
            ]),
          ),
          const SizedBox(width: 8),
          _payBox('18 د.ل'),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 6, runSpacing: 6, children: [
          _metaChip(PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
              'المسافة الكلية 7.8 كم'),
          _metaChip(PhosphorIcons.clock(PhosphorIconsStyle.duotone),
              'وقت متوقع 25 دقيقة'),
          _metaChip(PhosphorIcons.package(PhosphorIconsStyle.duotone),
              'طرد صغير · 1.2 كغ'),
        ]),
        _note(
            'عنوان الزبون يبان ليك منطقة بس قبل الاستلام، والعنوان الدقيق بعد ما تستلم الطرد من المتجر، وينخفي بعد التسليم.'),
        _note(note),
        if (_offer == 'open') ...[
          const SizedBox(height: 13),
          Row(children: [
            Expanded(
              flex: 2,
              child: _holdBtn('اقبل المهمة',
                  PhosphorIcons.check(PhosphorIconsStyle.bold), _acceptOffer),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _tapBtn('ارفض', PhosphorIcons.x(), _rejectOffer,
                  kind: 'ghost'),
            ),
          ]),
        ],
      ]),
    );
  }

  Widget _taskPill() {
    return switch (_stage) {
      'pickup' => _pill('استلم من المتجر'),
      'deliver' => _pill('في الطريق للزبون'),
      'return' => _pill('إرجاع للمتجر', kind: 'warn'),
      _ => _pill('كملت', kind: 'ok'),
    };
  }

  Widget _taskSteps() {
    final states = switch (_stage) {
      'pickup' => ['now', '', ''],
      'deliver' => ['done', 'now', ''],
      'return' => ['done', 'done', 'now'],
      _ => ['done', 'done', 'done'],
    };
    final items = [
      (
        PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
        'الاستلام من المتجر'
      ),
      (PhosphorIcons.moped(PhosphorIconsStyle.duotone), 'التوصيل للزبون'),
      (PhosphorIcons.checkCircle(PhosphorIconsStyle.duotone), 'إثبات التسليم'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 15, 0, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: Column(children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: states[i] == 'done'
                        ? PandaColors.deep
                        : states[i] == 'now'
                            ? PandaColors.ink
                            : Colors.white,
                    shape: BoxShape.circle,
                    border: states[i] == ''
                        ? Border.all(color: PandaColors.border, width: 2)
                        : null,
                    boxShadow: states[i] == 'now'
                        ? [
                            const BoxShadow(
                                color: PandaColors.softBlue,
                                blurRadius: 0,
                                spreadRadius: 5)
                          ]
                        : null,
                  ),
                  child: Icon(items[i].$1,
                      size: 18,
                      color: states[i] == 'done'
                          ? Colors.white
                          : states[i] == 'now'
                              ? PandaColors.sky
                              : PandaColors.grey300),
                ),
                const SizedBox(height: 6),
                Text(items[i].$2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                        color: states[i] == 'done'
                            ? PandaColors.deep
                            : states[i] == 'now'
                                ? PandaColors.ink
                                : PandaColors.grey500)),
              ]),
            ),
        ],
      ),
    );
  }

  Widget _legBox({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
        color: PandaColors.background,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: PandaColors.border),
      ),
      child: child,
    );
  }

  Widget _legTitle(IconData icon, String title) {
    return Row(children: [
      Icon(icon, size: 21, color: PandaColors.deep),
      const SizedBox(width: 8),
      Expanded(
        child: Text(title,
            style: const TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: PandaColors.ink)),
      ),
    ]);
  }

  Widget _legAddr(String text) => Padding(
        padding: const EdgeInsets.only(top: 7),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12.5, height: 1.8, color: PandaColors.grey700)),
      );

  Widget _legDone(String title, String sub) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      margin: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
          color: PandaColors.okBg, borderRadius: BorderRadius.circular(19)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
            size: 25, color: PandaColors.success),
        const SizedBox(width: 11),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: PandaColors.success)),
            const SizedBox(height: 2),
            Text(sub,
                style: const TextStyle(
                    fontSize: 12, height: 1.7, color: PandaColors.grey700)),
          ]),
        ),
      ]),
    );
  }

  Widget _currentTaskCard() {
    final st = _stage;
    final custAddr = !_activeTask
        ? 'حي الأندلس، طرابلس · العنوان الدقيق انخفى بعد اكتمال المهمة، حفاظاً على خصوصية الزبون.'
        : _picked
            ? 'حي الأندلس، طرابلس · العنوان الدقيق ظاهر ليك توا لأنك استلمت الطرد، وينخفي بعد التسليم. التواصل داخل التطبيق بس — رقمك ورقمه ما يظهروش لبعضكم.'
            : 'حي الأندلس، طرابلس (المنطقة بس) · العنوان الدقيق يبان بعد ما تأكد استلام الطرد من المتجر، حفاظاً على خصوصية الزبون.';
    return _card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _letterAvatar('ن'),
          const SizedBox(width: 12),
          const Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('طلب #A-1042 · متجر النور للإلكترونيات',
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      height: 1.5,
                      color: PandaColors.ink)),
              SizedBox(height: 2),
              Text('سماعات لاسلكية · طرد مغلق من المتجر',
                  style: TextStyle(
                      fontSize: 12, height: 1.65, color: PandaColors.grey500)),
            ]),
          ),
          const SizedBox(width: 8),
          _payBox('22 د.ل'),
        ]),
        _taskSteps(),
        if (st == 'pickup')
          _legBox(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _legTitle(PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
                  'استلم الطرد من المتجر'),
              _legAddr(
                  'متجر النور للإلكترونيات · طرابلس — نقطة الاستلام عند باب المتجر. المتجر جهّز وغلّف من مخزونه، انت تستلم وتوصّل طول.'),
              const SizedBox(height: 11),
              Row(children: [
                Expanded(
                    child: _tapBtn(
                        'افتح مساري للمتجر',
                        PhosphorIcons.navigationArrow(PhosphorIconsStyle.fill),
                        () => _goTab(1),
                        kind: 'ghost')),
                const SizedBox(width: 9),
                Expanded(
                    child: _tapBtn('راسل المتجر', PhosphorIcons.chatCircle(),
                        () => _openThread('store'),
                        kind: 'ghost')),
              ]),
              _photoBtn('pickup', 'صوّر الطرد عند الاستلام',
                  'انحفظت صورة الطرد عند الاستلام'),
              _codeField(_pickupCode, 'رمز الاستلام من المتجر',
                  'الرمز اللي يعطيهولك المتجر'),
              const SizedBox(height: 11),
              _holdBtn(
                  'أكّد استلام الطرد',
                  PhosphorIcons.package(PhosphorIconsStyle.duotone),
                  _confirmPickup),
              _note(
                  'أول ما تأكد الاستلام، يوصل الزبون إشعار إنك استلمت طلبيته ومتوجه بيها ليه، ويتفتح بينكم المراسلة والمكالمة داخل التطبيق. وقبل الاستلام تشوف منطقة الزبون بس، والعنوان الدقيق يبان بعد تأكيد الاستلام.'),
            ]),
          )
        else
          _legDone('استلمت الطرد من متجر النور',
              'الصورة والرمز مسجلين في عهدة الطرد، والزبون وصله إشعار الاستلام.'),
        if (st == 'pickup' || st == 'deliver')
          _legBox(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _legTitle(PhosphorIcons.house(PhosphorIconsStyle.duotone),
                  'وصّل الطرد للزبون'),
              _legAddr(custAddr),
              const SizedBox(height: 11),
              _tapBtn(
                  'افتح مساري للزبون',
                  PhosphorIcons.navigationArrow(PhosphorIconsStyle.fill),
                  () => _goTab(1),
                  kind: 'ghost'),
              const SizedBox(height: 11),
              Row(children: [
                Expanded(
                    child: _tapBtn('راسل الزبون', PhosphorIcons.chatCircle(),
                        _picked ? () => _openThread('customer') : null,
                        kind: 'sky')),
                const SizedBox(width: 9),
                Expanded(
                    child: _tapBtn(
                        'اتصل بالزبون',
                        PhosphorIcons.phone(PhosphorIconsStyle.fill),
                        _picked ? _callCustomer : null)),
              ]),
              if (!_picked)
                _note(
                    'المراسلة والمكالمة مع الزبون تتفتح بعد ما تأكد استلام الطرد من المتجر.'),
              _photoBtn('proof', 'صوّر إثبات التسليم (عند الحاجة)',
                  'انحفظت صورة إثبات التسليم'),
              _codeField(_deliverCode, 'رمز تأكيد الاستلام من الزبون',
                  'الرمز اللي يقولهولك الزبون عند الباب'),
              const SizedBox(height: 11),
              _holdBtn(
                  'أكّد التسليم',
                  PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                  _confirmDeliver),
              const SizedBox(height: 11),
              _tapBtn(
                  'تعذّر التسليم',
                  PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
                  _failSheet,
                  kind: 'danger'),
            ]),
          ),
        if (st == 'return')
          _legBox(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _legTitle(
                  PhosphorIcons.arrowCounterClockwise(
                      PhosphorIconsStyle.duotone),
                  'ارجع بالطرد للمتجر'),
              _legAddr(
                  'المرتجع يرجع لمتجر النور نفسه، مش لأي مخزن مركزي — المنصة ما عندهاش مخازن. سلّمه للمتجر وأكّد برمزه وصورة، وأجر الإرجاع 10 د.ل ينضاف لأرباحك.'),
              const SizedBox(height: 11),
              Row(children: [
                Expanded(
                    child: _tapBtn(
                        'افتح مساري للمتجر',
                        PhosphorIcons.navigationArrow(PhosphorIconsStyle.fill),
                        () => _goTab(1),
                        kind: 'ghost')),
                const SizedBox(width: 9),
                Expanded(
                    child: _tapBtn('راسل المتجر', PhosphorIcons.chatCircle(),
                        () => _openThread('store'),
                        kind: 'ghost')),
              ]),
              _photoBtn('return', 'صوّر الطرد عند إرجاعه',
                  'انحفظت صورة الطرد عند الإرجاع'),
              _codeField(_returnCode, 'رمز إرجاع الطرد من المتجر',
                  'الرمز اللي يعطيهولك المتجر عند الإرجاع'),
              const SizedBox(height: 11),
              _holdBtn(
                  'أكّد إرجاع الطرد للمتجر',
                  PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
                  _confirmReturn),
            ]),
          ),
        if (st == 'done')
          _legDone(
            _delivery == 'delivered'
                ? 'كملت التوصيل بإثباته'
                : 'رجّعت الطرد للمتجر بإثباته',
            _delivery == 'delivered'
                ? 'انضاف أجرك 22 د.ل لأرباح اليوم. شوف «مهامي» لأي مهمة جديدة.'
                : 'انضاف أجر الإرجاع 10 د.ل لأرباح اليوم. شوف «مهامي» لأي مهمة جديدة.',
          ),
      ]),
    );
  }

  // --- task actions --------------------------------------------------------

  void _toggleAvail() {
    if (_appClosed) {
      _toast('التطبيق مغلق نهائياً (محاكاة) والتتبع واقف — افتحه من زر '
          'المحاكاة وارجع متاح باش يكمل تحديث موقعك.');
      return;
    }
    if (!_available && !_consented) {
      _consentSheet();
      return;
    }
    setState(() {
      _available = !_available;
      if (_available) _lastUpdate = DateTime.now();
    });
    _toast(_available
        ? (_activeTask
            ? 'انت متاح توا — موقعك يتبع لأن عندك مهمة جارية، وزبون هذا الطلب بس يشوفك أثناء التوصيل (معاينة).'
            : 'انت متاح توا — المهام القريبة بتوصلك، وما فيش زبون يشوف موقعك لين تبدأ توصيل جارٍ (معاينة).')
        : 'انت غير متاح — وقف تتبع موقعك فوراً وما توصلكش مهام جديدة. مهمتك الجارية تقدر تكملها، والزبون يشوف آخر موقع معروف ووقت آخر تحديث (معاينة).');
  }

  void _acceptOffer() {
    if (_appClosed) {
      _toast('التطبيق مغلق نهائياً (محاكاة) — افتحه وارجع متاح باش تقبل مهام.');
      return;
    }
    if (!_consented) {
      _consentSheet();
      return;
    }
    if (!_available) {
      _toast('انت غير متاح توا — ارجع «متاح» من مهامي باش تقبل مهام جديدة.');
      return;
    }
    setState(() => _offer = 'accepted');
    _toast('قبلت مهمة #P-1048 بأجر 18 د.ل (معاينة) — تبداها بعد ما تكمل '
        'مهمتك الجارية، ومسارها يظهر في «مساري».');
  }

  void _rejectOffer() {
    setState(() => _offer = 'rejected');
    _toast('رفضت مهمة #P-1048 (معاينة) — بتتعرض على مندوب ثاني، ورفضك ما '
        'يأثرش على تقييمك.');
  }

  void _addEarning(int amount, String title, String sub) {
    _earn += amount;
    _done++;
    _history.insert(0, (title, sub, amount));
  }

  void _confirmPickup() {
    if (_picked) {
      _toast('انت استلمت الطرد من المتجر خلاص — كمّل التوصيل للزبون.');
      return;
    }
    if (!_photos['pickup']!) {
      _toast('صوّر الطرد عند الاستلام أولاً — الصورة جزء من عهدة الطرد.');
      return;
    }
    if (!_codeOk(_pickupCode)) {
      _toast('اكتب رمز الاستلام من المتجر (4 أرقام) قبل التأكيد.');
      return;
    }
    setState(() {
      _picked = true;
      _lastUpdate = DateTime.now();
    });
    _toast('أكدت استلام الطرد من متجر النور (معاينة) — الزبون وصله إشعار '
        'إنك استلمت طلبيته ومتوجه بيها ليه، وتفتح بينكم المراسلة والمكالمة.');
  }

  void _confirmDeliver() {
    if (!_picked) {
      _toast('استلم الطرد من المتجر وأكّد الاستلام أولاً، وبعدها وصّل للزبون.');
      return;
    }
    if (_delivery != 'active') return;
    final v = _deliverCode.text.trim();
    if (!RegExp(r'^[0-9٠-٩]{4}$').hasMatch(v)) {
      _toast(
          'اكتب رمز تأكيد الاستلام اللي يقولهولك الزبون عند الباب (4 أرقام).');
      return;
    }
    if (v != '4821') {
      _toast('الرمز مش صحيح — تأكد من الزبون وعاود، وما تسلّمش الطرد لين '
          'يطابق الرمز.');
      return;
    }
    setState(() {
      _delivery = 'delivered';
      _paused = false;
      _addEarning(22, 'طلب #A-1042 · متجر النور للإلكترونيات',
          'كملتها توا · إثبات بالرمز${_photos['proof']! ? ' والصورة' : ''}');
    });
    _toast('تم التسليم بإثباته (معاينة) — انضاف أجرك 22 د.ل لأرباح اليوم، '
        'وولّت $_earn د.ل.');
  }

  void _confirmReturn() {
    if (!_photos['return']!) {
      _toast('صوّر الطرد عند إرجاعه للمتجر أولاً.');
      return;
    }
    if (!_codeOk(_returnCode)) {
      _toast('اكتب رمز إرجاع الطرد من المتجر (4 أرقام) قبل التأكيد.');
      return;
    }
    setState(() {
      _delivery = 'returned';
      _paused = false;
      _addEarning(10, 'إرجاع طلب #A-1042 · متجر النور للإلكترونيات',
          'كملتها توا · إثبات بالرمز والصورة');
    });
    _toast('أكدت إرجاع الطرد لمتجر النور (معاينة) — انضاف أجر الإرجاع '
        '10 د.ل لأرباحك، وولّت $_earn د.ل.');
  }

  void _failSheet() {
    String? reason;
    demoSheet(
      context,
      StatefulBuilder(builder: (sheet, setSheet) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
                  size: 24, color: PandaColors.badgeRed),
              const SizedBox(width: 8),
              const Text('تعذّر التسليم؟',
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: PandaColors.ink)),
            ]),
            const SizedBox(height: 8),
            const Text(
                'اختار السبب، وبعدها ارجع بالطرد لمتجر النور نفسه — المنصة ما '
                'عندهاش مخازن. أجر الإرجاع 10 د.ل ينضاف لأرباحك بعد تأكيد المتجر.',
                style: TextStyle(
                    fontSize: 13.5, height: 1.7, color: PandaColors.grey700)),
            const SizedBox(height: 11),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final r in [
                'الزبون ما ردش',
                'العنوان مش واضح',
                'الزبون رفض الاستلام',
                'سبب ثاني',
              ])
                ChoiceChip(
                  label: Text(r),
                  selected: reason == r,
                  onSelected: (_) => setSheet(() => reason = r),
                ),
            ]),
            const SizedBox(height: 16),
            _holdBtn(
              reason == null ? 'اختر سبباً أولاً' : 'أكّد تعذّر التسليم',
              PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.duotone),
              reason == null
                  ? null
                  : () {
                      Navigator.of(sheet).pop();
                      setState(() => _delivery = 'failed');
                      _toast('تسجل تعذّر التسليم: $reason (معاينة) — ارجع '
                          'بالطرد لمتجر النور نفسه، ومسار الإرجاع جاهز في «مساري».');
                    },
              bg: PandaColors.badgeRed,
            ),
            const SizedBox(height: 9),
            _tapBtn('إلغاء، بنحاول نوصل', PhosphorIcons.x(),
                () => Navigator.of(sheet).pop(),
                kind: 'ghost'),
          ],
        );
      }),
    );
  }

  // --- مساري ---------------------------------------------------------------

  (String, String, String, String) get _routeEta {
    return switch (_stage) {
      'pickup' => (
          'توصل للمتجر خلال 2 دقائق تقريباً',
          'باقي 2.2 كم · استلم الطرد وبعدها للزبون',
          'باقي 2.2 كم للمتجر',
          'حوالي 2 دقائق'
        ),
      'deliver' => (
          'توصل للزبون خلال 10 دقائق تقريباً',
          'باقي 6.2 كم · حي الأندلس، طرابلس',
          'باقي 6.2 كم للزبون',
          'حوالي 10 دقائق'
        ),
      'return' => (
          'ارجع لمتجر النور · حوالي 10 دقائق',
          'باقي 9.4 كم · سلّم الطرد المرتجع للمتجر نفسه',
          'باقي 9.4 كم للمتجر',
          'حوالي 10 دقائق'
        ),
      _ => ('ما عندكش وجهة جارية', 'شوف «مهامي» للمهام الجديدة', '—', '—'),
    };
  }

  Widget _route() {
    final st = _stage;
    final eta = _routeEta;
    final (destIcon, destTitle, destSub, destPill, routeSub, arrived) =
        switch (st) {
      'pickup' => (
          PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
          'وجهتك الجاية: متجر النور',
          'استلم الطرد من المتجر وبعدها طول للزبون في حي الأندلس.',
          'الاستلام',
          'مسارك انت: من موقعك لمتجر النور، وبعد الاستلام طول للزبون.',
          'وصلت للمتجر'
        ),
      'deliver' => (
          PhosphorIcons.house(PhosphorIconsStyle.duotone),
          'وجهتك الجاية: الزبون',
          'حي الأندلس، طرابلس · العنوان الدقيق ظاهر ليك بعد الاستلام وينخفي بعد التسليم، والتواصل داخل التطبيق بس.',
          'التوصيل',
          'مسارك انت: من متجر النور لعنوان الزبون في حي الأندلس.',
          'وصلت عند الزبون'
        ),
      'return' => (
          PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
          'وجهتك الجاية: متجر النور (إرجاع)',
          'ارجع بالطرد المرتجع للمتجر نفسه وأكّد برمزه وصورة.',
          'الإرجاع',
          'مسارك انت: من عند الزبون راجع لمتجر النور بالطرد المرتجع.',
          'وصلت للمتجر'
        ),
      _ => (
          PhosphorIcons.checkCircle(PhosphorIconsStyle.duotone),
          'ما عندكش وجهة جارية',
          'كملت مهمتك — شوف «مهامي» للمهام الجديدة وأجرها قبل القبول.',
          'كملت',
          'مسارك انت على خريطة حقيقية لطرابلس.',
          'وصلت'
        ),
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Column(children: [
            _head('مساري', routeSub),
            Stack(children: [
              // Real OSM map (PandaMap); stale = location stopped/paused.
              PandaMap(
                height: 312,
                stale: !_trackingLive && _activeTask,
                moving: _trackingLive,
              ),
              PositionedDirectional(
                top: 10,
                start: 10,
                child: _mapChip(
                  'تابع موقعي',
                  PhosphorIcons.navigationArrow(PhosphorIconsStyle.fill),
                  active: _followMe,
                  onTap: () {
                    setState(() => _followMe = !_followMe);
                    _toast(_followMe
                        ? 'الخريطة تتابع موقعك — حرّكها بنفسك وتوقف المتابعة.'
                        : 'وقفت متابعة موقعك.');
                  },
                ),
              ),
              PositionedDirectional(
                top: 10,
                end: 10,
                child: _mapChip(
                  'مركّز المسار',
                  PhosphorIcons.crosshair(PhosphorIconsStyle.duotone),
                  onTap: () => _toast('مركّزنا الخريطة على مسارك (معاينة).'),
                ),
              ),
              PositionedDirectional(
                bottom: 12,
                end: 10,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
                  decoration: BoxDecoration(
                    color: PandaColors.ink.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(PhosphorIcons.moped(PhosphorIconsStyle.fill),
                        size: 22, color: PandaColors.sky),
                    const SizedBox(width: 9),
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(eta.$1,
                              style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w900,
                                  height: 1.3,
                                  color: Colors.white)),
                          Text(eta.$2,
                              style: const TextStyle(
                                  fontSize: 10.5,
                                  height: 1.45,
                                  color: Color(0xFFB9CBD8))),
                        ]),
                  ]),
                ),
              ),
            ]),
            const Padding(
              padding: EdgeInsets.fromLTRB(2, 10, 2, 12),
              child: Text(
                  'خريطة حقيقية لشوارع طرابلس: البلاطات من OpenStreetMap والمسار محسوب بـ OSRM، APIs مجانية بلا مفتاح — وموقعك وبيانات المهمة هنا للمعاينة. حرّك الخريطة وكبّرها براحتك.',
                  style: TextStyle(
                      fontSize: 12.5,
                      height: 1.75,
                      color: PandaColors.grey500)),
            ),
          ]),
        ),
        StaggeredEntrance(
          index: 1,
          child: _card(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _ric(destIcon, size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(destTitle,
                            style: const TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                height: 1.5,
                                color: PandaColors.ink)),
                        const SizedBox(height: 2),
                        Text(destSub,
                            style: const TextStyle(
                                fontSize: 12,
                                height: 1.65,
                                color: PandaColors.grey500)),
                      ]),
                ),
                const SizedBox(width: 8),
                _pill(destPill,
                    kind: st == 'done'
                        ? 'ok'
                        : st == 'return'
                            ? 'warn'
                            : 'sky'),
              ]),
              const SizedBox(height: 12),
              Wrap(spacing: 6, runSpacing: 6, children: [
                _metaChip(
                    PhosphorIcons.mapPin(PhosphorIconsStyle.duotone), eta.$3),
                _metaChip(
                    PhosphorIcons.clock(PhosphorIconsStyle.duotone), eta.$4),
                _metaChip(PhosphorIcons.coins(PhosphorIconsStyle.duotone),
                    'أجر المهمة 22 د.ل'),
              ]),
              const SizedBox(height: 13),
              if (st == 'done')
                _tapBtn(
                    'شوف مهامي',
                    PhosphorIcons.moped(PhosphorIconsStyle.fill),
                    () => _goTab(0),
                    kind: 'sky')
              else if (st == 'deliver')
                Row(children: [
                  Expanded(
                      child: _tapBtn('راسل الزبون', PhosphorIcons.chatCircle(),
                          () => _openThread('customer'),
                          kind: 'sky')),
                  const SizedBox(width: 9),
                  Expanded(
                      child: _tapBtn(
                          'اتصل بالزبون',
                          PhosphorIcons.phone(PhosphorIconsStyle.fill),
                          _callCustomer)),
                ])
              else
                Row(children: [
                  Expanded(
                      child: _tapBtn('راسل المتجر', PhosphorIcons.chatCircle(),
                          () => _openThread('store'),
                          kind: 'sky')),
                  const SizedBox(width: 9),
                  Expanded(
                      child: _tapBtn(
                          'اتصل بالمتجر',
                          PhosphorIcons.phone(PhosphorIconsStyle.fill),
                          () => openCall(
                              context, 'متجر النور للإلكترونيات', 'المتجر'))),
                ]),
              const SizedBox(height: 11),
              _tapBtn(arrived, PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
                  st == 'done' ? null : _arrived),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _mapChip(String label, IconData icon,
      {bool active = false, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color:
              active ? PandaColors.ink : Colors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon,
              size: 16, color: active ? PandaColors.sky : PandaColors.deep),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : PandaColors.ink)),
        ]),
      ),
    );
  }

  void _arrived() {
    _toast(switch (_stage) {
      'pickup' =>
        'وصلت لمتجر النور (معاينة) — صوّر الطرد واكتب رمز الاستلام في «مهامي» وأكّد بالضغط المطول.',
      'deliver' =>
        'وصلت عند الزبون (معاينة) — راسله أو اتصل بيه من هنا، واطلب رمز تأكيد الاستلام عند الباب.',
      'return' =>
        'وصلت لمتجر النور (معاينة) — سلّم الطرد المرتجع وأكّد برمز الإرجاع والصورة في «مهامي».',
      _ => 'ما عندكش وجهة جارية توا — شوف «مهامي» للمهام الجديدة.',
    });
  }

  // --- الرسائل -------------------------------------------------------------

  Widget _messages() {
    if (_supportOpen) return _supportView();
    if (_thread != null) return _threadView(_thread!);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Column(children: [
            _head('الرسائل',
                'محادثاتك على مهامك: الزبون بعد الاستلام، والمتجر، ودعم ATLAS — كلها داخل التطبيق بس.'),
            _row(
              leading: _letterAvatar('ز'),
              title: 'الزبون — طلب #A-1042',
              sub: _picked
                  ? 'الزبون: العنوان واضح عندك؟ البيت قريب من الشارع الرئيسي'
                  : 'يتاح التواصل بعد استلامك الطرد من المتجر',
              trailing: _picked
                  ? _unread('1')
                  : _pill('بعد الاستلام',
                      kind: 'warn', icon: PhosphorIcons.lockKey()),
              dim: !_picked,
              onTap: () => _openThread('customer'),
            ),
            _row(
              leading: _letterAvatar('ن'),
              title: 'متجر النور للإلكترونيات',
              sub: 'الطرد جاهز عند نقطة الاستلام، مرحبا بيك',
              trailing: _unread('1'),
              onTap: () => _openThread('store'),
            ),
            _row(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: PandaColors.deep,
                    borderRadius: BorderRadius.circular(15)),
                child: Icon(PhosphorIcons.headset(PhosphorIconsStyle.fill),
                    size: 23, color: Colors.white),
              ),
              title: 'دعم المندوبين',
              sub: 'مهمة، أجر، عنوان أو زبون — افتح تذكرة وردنا يوصلك هنا',
              trailing: _pill('يرد خلال دقائق'),
              onTap: () => setState(() => _supportOpen = true),
            ),
            _sysNote(PhosphorIcons.shieldCheck(PhosphorIconsStyle.fill),
                'الأرقام والروابط الخارجية محجوبة تلقائياً في المحادثات، ورقمك ما يظهرش للزبون ولا للمتجر. أي اتفاق برا المنصة ما تضمنوش المنصة.'),
          ]),
        ),
      ],
    );
  }

  void _openThread(String key) {
    if (key == 'customer' && !_picked) {
      _toast('يتاح التواصل مع الزبون بعد استلامك الطرد من المتجر — أول ما '
          'تأكد الاستلام يتفتح طول.');
      if (_tab != 2) _goTab(2);
      return;
    }
    setState(() {
      _tab = 2;
      _thread = key;
      _supportOpen = false;
    });
  }

  Widget _threadView(String key) {
    final isCustomer = key == 'customer';
    final title = isCustomer ? 'محادثة الزبون' : 'محادثة المتجر';
    final sub = isCustomer
        ? 'طلب #A-1042 · التواصل مفتوح لأنك استلمت الطرد من المتجر'
        : 'طلب #A-1042 · نقطة الاستلام عند باب المتجر';
    final name =
        isCustomer ? 'الزبون — طلب #A-1042' : 'متجر النور للإلكترونيات';
    final meta = isCustomer
        ? 'حي الأندلس، طرابلس · التواصل داخل التطبيق بس'
        : 'طرابلس · يرد خلال ساعة عادة';
    final quick = isCustomer
        ? [
            'استلمت طلبيتك ومتوجه بيك',
            'وصلت عند الباب',
            'في زحمة في الطريق، بتأخر شوية'
          ]
        : ['أنا قريب من المتجر', 'الطرد جاهز؟', 'وصلت عند باب المتجر'];
    final msgs = _threadMsgs[key]!;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            children: [
              _head(title, sub, onBack: () => setState(() => _thread = null)),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                margin: const EdgeInsets.only(bottom: 13),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22)),
                child: Row(children: [
                  _letterAvatar(isCustomer ? 'ز' : 'ن', size: 52, radius: 17),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w900,
                                  height: 1.45,
                                  color: PandaColors.ink)),
                          const SizedBox(height: 2),
                          Text(meta,
                              style: const TextStyle(
                                  fontSize: 11.5,
                                  height: 1.6,
                                  color: PandaColors.grey500)),
                        ]),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: isCustomer
                        ? _callCustomer
                        : () => openCall(
                            context, 'متجر النور للإلكترونيات', 'المتجر'),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                          color: PandaColors.deep, shape: BoxShape.circle),
                      child: Icon(PhosphorIcons.phone(PhosphorIconsStyle.fill),
                          size: 22, color: Colors.white),
                    ),
                  ),
                ]),
              ),
              for (final (text, mine) in msgs)
                Align(
                  alignment: mine
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 300),
                    margin: const EdgeInsets.only(bottom: 11),
                    child: Column(
                      crossAxisAlignment: mine
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        if (!mine)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: Text(isCustomer ? 'الزبون' : 'متجر النور',
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: PandaColors.grey500)),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: mine ? PandaColors.ink : Colors.white,
                            borderRadius: BorderRadiusDirectional.only(
                              topStart: Radius.circular(mine ? 18 : 6),
                              topEnd: Radius.circular(mine ? 6 : 18),
                              bottomStart: const Radius.circular(18),
                              bottomEnd: const Radius.circular(18),
                            ),
                          ),
                          child: Text(text,
                              style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.75,
                                  color:
                                      mine ? Colors.white : PandaColors.ink)),
                        ),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 2),
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final q in quick)
                    InkWell(
                      onTap: () => _sendThread(key, q),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 42),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                              color: PandaColors.sky.withValues(alpha: 0.65),
                              width: 1.5),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(
                              PhosphorIcons.chatCircle(
                                  PhosphorIconsStyle.duotone),
                              size: 15,
                              color: PandaColors.deep),
                          const SizedBox(width: 6),
                          Text(q,
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: PandaColors.deep)),
                        ]),
                      ),
                    ),
                ]),
              ),
              _sysNote(PhosphorIcons.info(PhosphorIconsStyle.fill),
                  'المراسلة والمكالمة داخل التطبيق بس: الأرقام ما تظهرش لبعضكم، والأرقام والروابط الخارجية محجوبة تلقائياً. جرّب تكتب رقم هاتف وشوف الحجب.'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: PandaColors.border, width: 1.5),
            ),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _threadInput,
                  decoration: const InputDecoration(
                    hintText: 'اكتب رسالتك...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsetsDirectional.only(start: 13),
                  ),
                  onSubmitted: (v) => _sendThread(key, v),
                ),
              ),
              InkWell(
                onTap: () => _sendThread(key, _threadInput.text),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                      color: PandaColors.ink, shape: BoxShape.circle),
                  child: Icon(
                      PhosphorIcons.paperPlaneRight(PhosphorIconsStyle.fill),
                      size: 19,
                      color: Colors.white),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  static final _contactRe = RegExp(
      r'(\+?[0-9٠-٩][0-9٠-٩\s\-]{6,}[0-9٠-٩])|(https?://)|(www\.)|(\.com|\.ly|\.net)',
      caseSensitive: false);

  void _sendThread(String key, String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    if (key == 'customer' && !_picked) {
      _toast('يتاح التواصل مع الزبون بعد استلامك الطرد من المتجر.');
      return;
    }
    final blocked = _contactRe.hasMatch(text);
    setState(() {
      _threadMsgs[key]!
          .add((blocked ? '[انحجب رقم أو رابط خارجي لحمايتك]' : text, true));
      _threadInput.clear();
    });
    if (blocked) {
      _toast('انحجب الرقم أو الرابط: المراسلة والمكالمة داخل التطبيق بس، '
          'ورقمك ما يظهرش للطرف الثاني.');
      return;
    }
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _threadMsgs[key]!.add((
            key == 'customer'
                ? 'تمام، شكراً ليك. نستنى فيك، وكلّمني من التطبيق لما توصل.'
                : 'تمام، الموظف يستنى فيك عند نقطة الاستلام.',
            false
          )));
    });
  }

  void _callCustomer() {
    if (!_picked) {
      _toast('يتاح الاتصال بالزبون بعد استلامك الطرد من المتجر.');
      return;
    }
    openCall(context, 'الزبون — طلب #A-1042', 'زبونك');
  }

  Widget _supportView() {
    const topics = <(String, String)>[
      (
        'الزبون ما يردش',
        'راسله واتصل بيه داخل التطبيق من مهمتك، واستنى عند العنوان وقتاً معقولاً. لو ما ردش، سجّل «تعذّر التسليم» وارجع بالطرد للمتجر نفسه وأجر الإرجاع ينضاف ليك.'
      ),
      (
        'أجري ما وصلش',
        'أجر كل مهمة يبان قبل قبولها وينضاف لأرباحك أول ما تكمل التسليم بإثباته. لو ناقص، افتح تذكرة برقم المهمة وبنراجعوا سجلها.'
      ),
      (
        'العنوان مش واضح',
        'قبل الاستلام تشوف منطقة الزبون بس، والعنوان الدقيق والدبوس يبانوا بعد تأكيد الاستلام. راسل الزبون داخل التطبيق لعلامة أوضح، وأرقامكم مخفية.'
      ),
      (
        'موقعي وخصوصيتي',
        'موقعك يتتبع بس بموافقتك وانت متاح وفي مهمة جارية، ويوقف فوراً لو سكّرت التطبيق أو طلعت غير متاح أو ألغيت الموافقة من «أرباحي > الخصوصية والموقع».'
      ),
    ];
    final selected = topics.where((t) => t.$1 == _supportTopic).firstOrNull;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        _head('دعم المندوبين',
            'مهمة، أجر، عنوان، زبون أو موقع — نحن معاك وردنا يوصلك هنا وبإشعار.',
            onBack: () => setState(() => _supportOpen = false)),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            Container(
                width: 13,
                height: 13,
                decoration: const BoxDecoration(
                    color: Color(0xFF22A06B), shape: BoxShape.circle)),
            const SizedBox(width: 11),
            const Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الدعم متاح توا',
                        style: TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: PandaColors.ink)),
                    SizedBox(height: 2),
                    Text(
                        'الرد المعتاد خلال دقائق في أوقات العمل، والتذاكر العاجلة على طلب جارٍ تتقدم.',
                        style: TextStyle(
                            fontSize: 12,
                            height: 1.65,
                            color: PandaColors.grey500)),
                  ]),
            ),
            const SizedBox(width: 8),
            _pill('متصل', kind: 'ok'),
          ]),
        ),
        const Text('شنو موضوعك؟',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: PandaColors.grey700)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in topics)
            ChoiceChip(
              label: Text(t.$1),
              selected: _supportTopic == t.$1,
              onSelected: (_) => setState(() => _supportTopic = t.$1),
            ),
        ]),
        const SizedBox(height: 13),
        _card(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(selected?.$1 ?? 'اختر موضوعاً',
                style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: PandaColors.ink)),
            const SizedBox(height: 7),
            Text(
                selected?.$2 ??
                    'بنعرضولك الحل السريع أولاً، ولو ما نفعش افتح تذكرة تحت وفريق الدعم يكمل معاك.',
                style: const TextStyle(
                    fontSize: 13, height: 1.85, color: PandaColors.grey700)),
          ]),
        ),
        _supportField(_supportRef, 'رقم المهمة (اختياري)', 'مثال: A-1042'),
        _supportField(_supportMsg, 'احكيلنا شن صار',
            'اكتب المشكلة بالتفصيل، وشنو تبي يصير...',
            maxLines: 4),
        _tapBtn('ارفق صور (اختياري)', PhosphorIcons.image(),
            () => _toast('معاينة: هنا ترفق صور أو لقطات شاشة تقوّي تذكرتك.'),
            kind: 'ghost'),
        const SizedBox(height: 10),
        _tapBtn('ابعث تذكرة الدعم',
            PhosphorIcons.paperPlaneTilt(PhosphorIconsStyle.duotone), () {
          if (_supportMsg.text.trim().isEmpty) {
            _toast('اكتب مشكلتك أولاً باش يقدر الدعم يساعدك.');
            return;
          }
          setState(() {
            _supportTickets.insert(0, (
              '${_supportTopic.isEmpty ? 'تذكرة دعم' : _supportTopic}'
                  '${_supportRef.text.trim().isEmpty ? '' : ' · ${_supportRef.text.trim()}'}',
              'استلمناها توا — الرد المعتاد خلال دقائق ويوصلك إشعار.',
              'جديدة'
            ));
            _supportMsg.clear();
          });
          _toast('انبعثت تذكرة الدعم (معاينة) — ردنا يوصلك هنا وبإشعار، '
              'ورقمك ما يظهرش لحد.');
        }, kind: 'sky'),
        _sec(PhosphorIcons.listBullets(PhosphorIconsStyle.duotone), 'تذاكرك'),
        for (final t in _supportTickets)
          _row(
            leading: _ric(PhosphorIcons.headset(PhosphorIconsStyle.fill)),
            title: t.$1,
            sub: t.$2,
            trailing: _pill(t.$3, kind: t.$3 == 'جديدة' ? 'sky' : 'warn'),
          ),
        const Padding(
          padding: EdgeInsets.fromLTRB(2, 10, 2, 0),
          child: Text(
              'الدعم داخل التطبيق بس: ما تشاركش رمز التأكيد ولا بيانات بطاقتك مع حد، وفريق ATLAS ما يطلبهمش منك أبداً.',
              style: TextStyle(
                  fontSize: 12.5, height: 1.75, color: PandaColors.grey500)),
        ),
      ],
    );
  }

  Widget _supportField(TextEditingController c, String label, String hint,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PandaColors.grey700)),
        const SizedBox(height: 7),
        TextField(
          controller: c,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    const BorderSide(color: PandaColors.border, width: 1.5)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    const BorderSide(color: PandaColors.border, width: 1.5)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    const BorderSide(color: PandaColors.deep, width: 2)),
          ),
        ),
      ]),
    );
  }

  // --- أرباحي وحسابي -------------------------------------------------------

  Widget _earnings() {
    if (_privacyOpen) return _privacyView();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Column(children: [
            _head('أرباحي وحسابي',
                'أرباحك وتوصيلاتك وتقييمك ومركبتك وأوراقك. بيانات معاينة.'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(17),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(22)),
              child: Row(children: [
                _letterAvatar('ي', size: 60, radius: 20),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('يوسف بن عمر',
                            style: TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: PandaColors.ink)),
                        SizedBox(height: 3),
                        Text(
                            'مندوب ATLAS منذ 2025 · طرابلس · دراجة توصيل زرقاء',
                            style: TextStyle(
                                fontSize: 12.5, color: PandaColors.grey500)),
                      ]),
                ),
                const SizedBox(width: 8),
                _pill('4.9',
                    kind: 'ok',
                    icon: PhosphorIcons.star(PhosphorIconsStyle.fill)),
              ]),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [PandaColors.deep, PandaColors.ink],
                  stops: [0, 0.84],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('أرباحك القابلة للسحب',
                        style: TextStyle(
                            fontSize: 12.5, color: Color(0xFFCFE4F0))),
                    const SizedBox(height: 4),
                    Text('$_earn د.ل',
                        style: const TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(
                        'من $_done توصيلات كملتها اليوم · أجر كل مهمة يبان قبل قبولها',
                        style: const TextStyle(
                            fontSize: 12.5, color: Color(0xFFCFE4F0))),
                    const SizedBox(height: 14),
                    _holdBtn(
                        'اسحب أرباحك',
                        PhosphorIcons.coins(PhosphorIconsStyle.duotone),
                        () => _toast(
                            'طلب سحب أرباحك $_earn د.ل تسجل (معاينة) — في النسخة الحقيقية يوصلك على حسابك المسجل عند الإدارة.'),
                        bg: PandaColors.sky,
                        fg: PandaColors.ink),
                  ]),
            ),
            _kpis([
              (
                PhosphorIcons.package(PhosphorIconsStyle.duotone),
                '$_done',
                'توصيلات مكتملة اليوم'
              ),
              (
                PhosphorIcons.star(PhosphorIconsStyle.duotone),
                '4.9',
                'تقييمك من الزبائن والمتاجر'
              ),
            ]),
          ]),
        ),
        StaggeredEntrance(
          index: 1,
          child: Column(children: [
            _sec(
                PhosphorIcons.clockCounterClockwise(PhosphorIconsStyle.duotone),
                'توصيلاتك اليوم'),
            for (final h in _history)
              _row(
                leading:
                    _ric(PhosphorIcons.package(PhosphorIconsStyle.duotone)),
                title: h.$1,
                sub: h.$2,
                trailing: Text('+${h.$3} د.ل',
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: PandaColors.ink)),
                onTap: () => _toast(
                    'معاينة: تفاصيل التوصيلة وإثبات التسليم محفوظين في سجل المهمة.'),
              ),
            _sec(PhosphorIcons.moped(PhosphorIconsStyle.duotone),
                'مركبتك وأوراقك'),
            _row(
              leading: _ric(PhosphorIcons.moped(PhosphorIconsStyle.duotone)),
              title: 'دراجة توصيل زرقاء',
              sub: 'المركبة المسجلة لمهامك في طرابلس',
              trailing: _pill('مسجلة', kind: 'ok'),
              onTap: () =>
                  _toast('معاينة: بيانات مركبتك المسجلة عند إدارة ATLAS.'),
            ),
            _row(
              leading:
                  _ric(PhosphorIcons.briefcase(PhosphorIconsStyle.duotone)),
              title: 'رخصة القيادة',
              sub: 'موثقة · تتجدد قبل انتهائها بتنبيه من الإدارة',
              trailing: _pill('موثقة', kind: 'ok'),
              onTap: () => _toast('معاينة: رخصة قيادتك موثقة عند الإدارة.'),
            ),
            _row(
              leading:
                  _ric(PhosphorIcons.briefcase(PhosphorIconsStyle.duotone)),
              title: 'أوراق الدراجة',
              sub: 'موثقة · الملكية والتأمين مسجلين',
              trailing: _pill('موثقة', kind: 'ok'),
              onTap: () => _toast('معاينة: أوراق دراجتك موثقة عند الإدارة.'),
            ),
            _row(
              leading:
                  _ric(PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone)),
              title: 'بطاقة الهوية',
              sub: 'موثقة عند الإدارة · ما تظهرش للزبون ولا للمتجر',
              trailing: _pill('موثقة', kind: 'ok'),
              onTap: () =>
                  _toast('معاينة: هويتك موثقة عند الإدارة، وما تظهرش للزبائن.'),
            ),
          ]),
        ),
        StaggeredEntrance(
          index: 2,
          child: Column(children: [
            _sec(PhosphorIcons.lockKey(PhosphorIconsStyle.duotone),
                'الخصوصية والموقع'),
            _privacyCard(),
            _sec(
                PhosphorIcons.gear(PhosphorIconsStyle.duotone), 'حساب المندوب'),
            _row(
              leading: _ric(PhosphorIcons.moped(PhosphorIconsStyle.duotone)),
              title: 'حالة التوفر',
              sub: _appClosed
                  ? 'التطبيق مغلق (محاكاة) — التتبع واقف'
                  : !_consented
                      ? 'بلا موافقة موقع — ما تقدرش تستلم مهام'
                      : _available
                          ? 'انت متاح لاستلام مهام جديدة'
                          : 'انت غير متاح — التتبع واقف',
              trailing: Icon(PhosphorIcons.caretLeft(),
                  size: 18, color: PandaColors.grey300),
              onTap: () => _goTab(0),
            ),
            _row(
              leading: _ric(PhosphorIcons.headset(PhosphorIconsStyle.fill)),
              title: 'دعم المندوبين',
              sub: 'مشكلة في مهمة أو أجر أو زبون — افتح تذكرة دعم هنا',
              trailing: Icon(PhosphorIcons.caretLeft(),
                  size: 18, color: PandaColors.grey300),
              onTap: () => setState(() {
                _tab = 2;
                _supportOpen = true;
              }),
            ),
            _dangerZone(),
          ]),
        ),
      ],
    );
  }

  Widget _privacyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(children: [
        _trackStrip(inCard: true),
        _privRow(
          PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
          'مشاركة موقعي',
          _consented
              ? 'موافق — موقعك يتشارك بس وانت متاح وفي مهمة جارية، ويوقف فوراً لو سكّرت التطبيق أو طلعت غير متاح'
              : 'مش موافق — ما تقدرش تكون متاح ولا تستلم مهام لين توافق',
          trailing: Switch(
            value: _consented,
            activeTrackColor: PandaColors.deep,
            onChanged: (_) {
              if (_consented) {
                _revokeConsent();
              } else {
                _consentSheet();
              }
            },
          ),
        ),
        _privRow(
          PhosphorIcons.clock(PhosphorIconsStyle.duotone),
          'سجل موقعك',
          'نقاط مسار كل مهمة تنحفظ 30 يوماً بعد التسليم للمراجعة والشكاوى، وبعدها تنحذف تلقائياً. ما تنباع ولا تنشارك للإعلانات.',
        ),
        _privRow(
          PhosphorIcons.house(PhosphorIconsStyle.duotone),
          'عنوان الزبون',
          'تشوف المنطقة بس قبل الاستلام، والعنوان الدقيق بعد تأكيد استلام الطرد، وينخفي بعد التسليم.',
        ),
        _privRow(
          PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
          'سياسة الخصوصية والموقع',
          'شنو يتتبع، إمتى، من يشوفه، وإمتى يوقف فوراً',
          trailing: Icon(PhosphorIcons.caretLeft(),
              size: 18, color: PandaColors.grey300),
          onTap: () => setState(() => _privacyOpen = true),
        ),
        const SizedBox(height: 9),
        _holdBtn(
          'إلغاء موافقة الموقع',
          PhosphorIcons.lockKey(PhosphorIconsStyle.duotone),
          _consented ? _revokeConsent : null,
          bg: Colors.white,
          fg: PandaColors.ink,
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(2, 10, 2, 0),
          child: Text(
              'إلغاء الموافقة يوقف التتبع فوراً ويخليك غير متاح، وما توصلكش مهام جديدة لين توافق من جديد. ولو سكّرت التطبيق نهائياً أو كمّلت ورديتك، التتبع يوقف في نفس اللحظة بلا ما تحتاج تلغي.',
              style: TextStyle(
                  fontSize: 12.5, height: 1.75, color: PandaColors.grey500)),
        ),
        const SizedBox(height: 12),
        _demoStep(
          'سكّر التطبيق نهائياً أو ارجع لأول مرة بلا موافقة، وشوف حالة التتبع هنا وعند الزبون.',
          [
            _tapBtn(
                _appClosed
                    ? 'حاكي فتح التطبيق والرجوع متاحاً'
                    : 'حاكي إغلاق التطبيق نهائياً',
                PhosphorIcons.lockKey(PhosphorIconsStyle.duotone),
                _toggleAppClosed,
                kind: 'ghost',
                height: 52),
            _tapBtn(
                'حاكي أول مرة (بلا موافقة موقع)',
                PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
                _simulateFirstTime,
                kind: 'ghost',
                height: 52),
          ],
        ),
      ]),
    );
  }

  Widget _privRow(IconData icon, String title, String sub,
      {Widget? trailing, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        margin: const EdgeInsets.only(bottom: 9),
        decoration: BoxDecoration(
            color: PandaColors.background,
            borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          _ric(icon),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      height: 1.45,
                      color: PandaColors.ink)),
              const SizedBox(height: 2),
              Text(sub,
                  style: const TextStyle(
                      fontSize: 12.5, height: 1.6, color: PandaColors.grey500)),
            ]),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ]),
      ),
    );
  }

  Widget _dangerZone() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.fromLTRB(0, 22, 0, 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF3CACA), width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
              size: 21, color: PandaColors.badgeRed),
          const SizedBox(width: 8),
          const Text('الخروج وحذف الحساب',
              style: TextStyle(
                  fontFamily: 'Thmanyah',
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: PandaColors.ink)),
        ]),
        const SizedBox(height: 6),
        const Text(
            'تسجيل الخروج يطلعك من هذا الجهاز بس وأرباحك وسجل مهامك يقعدوا محفوظين. حذف الحساب نهائي وما يتراجعش.',
            style: TextStyle(
                fontSize: 12.5, height: 1.75, color: PandaColors.grey700)),
        const SizedBox(height: 13),
        _tapBtn('تسجيل الخروج', PhosphorIcons.arrowUUpRight(), _logoutSheet,
            kind: 'ghost', height: 52),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: const Color(0xFFF0B9B9), width: 1.5),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(PhosphorIcons.trash(PhosphorIconsStyle.duotone),
                  size: 21, color: PandaColors.badgeRed),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('حذف حساب المندوب نهائياً',
                    style: TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: PandaColors.badgeRed)),
              ),
            ]),
            const SizedBox(height: 10),
            for (final t in [
              'حسابك وسجل مهامك وتقييمك ينحذفوا نهائياً.',
              'أرباح ما انسحبتش تضيع لو حذفت قبل سحبها.',
              'ما تقدرش تستلم مهام جديدة لين تسجل وتتوثق من جديد.',
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                          PhosphorIcons.warningCircle(
                              PhosphorIconsStyle.duotone),
                          size: 16,
                          color: PandaColors.badgeRed),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(t,
                            style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.7,
                                color: PandaColors.grey700)),
                      ),
                    ]),
              ),
            const SizedBox(height: 12),
            _tapBtn('حذف الحساب',
                PhosphorIcons.trash(PhosphorIconsStyle.duotone), _deleteSheet,
                kind: 'danger', height: 52),
          ]),
        ),
      ]),
    );
  }

  Widget _privacyView() {
    final items = <(IconData, String, String)>[
      (
        PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
        'موقع المندوب بموافقته الصريحة بس',
        'قبل أول مرة يكون فيها المندوب «متاح» لازم يوافق بنفسه على مشاركة موقعه، بعد ما يقرأ علاش وإمتى ومن يشوفه. بلا موافقة ما يقدرش يكون متاح ولا يستلم مهام، ويقدر يلغي الموافقة في أي وقت من «أرباحي».'
      ),
      (
        PhosphorIcons.moped(PhosphorIconsStyle.duotone),
        'التتبع بس وهو متاح وفي توصيل جارٍ',
        'موقع المندوب يتتبع بس لما يكون «متاح» وعنده مهمة توصيل جارية، وعنده مؤشر واضح «موقعك يتبع توا» طول المهمة. برا الوردية ما فيش تتبع.'
      ),
      (
        PhosphorIcons.eye(PhosphorIconsStyle.fill),
        'من يشوف موقع المندوب؟',
        'زبون هذا الطلب بس، أثناء توصيل طلبه وبعد استلام المندوب للطلبية من المتجر، والمنصة للتشغيل والسلامة ومراجعة الشكاوى. المتاجر والزبائن الثانيين ما يشوفوش موقعه.'
      ),
      (
        PhosphorIcons.lockKey(PhosphorIconsStyle.duotone),
        'يوقف فوراً لما يطلع من التطبيق',
        'لو المندوب سكّر التطبيق نهائياً، أو طلع غير متاح، أو كمّل ورديته، أو ألغى موافقته — التتبع يوقف في نفس اللحظة. الزبون وقتها يشوف «توقف تحديث موقع المندوب» وآخر موقع معروف ووقت آخر تحديث، بلا أي حركة وهمية على الخريطة.'
      ),
      (
        PhosphorIcons.house(PhosphorIconsStyle.duotone),
        'موقع الزبون: عنوان التوصيل بس',
        'ما نتتبعوش حركة الزبون. المندوب يشوف منطقة التوصيل بس قبل استلام الطرد، والعنوان الدقيق يبان له بعد تأكيد الاستلام من المتجر، وينخفي بعد التسليم.'
      ),
      (
        PhosphorIcons.clock(PhosphorIconsStyle.duotone),
        'قداش يقعد سجل الموقع؟',
        'نقاط مسار كل مهمة تنحفظ مع سجلها 30 يوماً بعد التسليم للمراجعة والشكاوى، وبعدها تنحذف تلقائياً. موقعك ما ينباع ولا ينشارك للإعلانات.'
      ),
      (
        PhosphorIcons.phone(PhosphorIconsStyle.duotone),
        'أرقام الهاتف مخفية',
        'المراسلة والمكالمة بين الزبون والمندوب والمتجر داخل التطبيق بس، والأرقام ما تظهرش لبعضكم.'
      ),
    ];
    final rows = items;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        _head('الخصوصية والموقع',
            'بكلام واضح: شنو يتتبع، إمتى، من يشوفه، وإمتى يوقف فوراً. بيانات معاينة.',
            onBack: () => setState(() => _privacyOpen = false)),
        _card(
          child: Column(children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: 14),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _ric(rows[i].$1),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rows[i].$2,
                            style: const TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: PandaColors.ink)),
                        const SizedBox(height: 3),
                        Text(rows[i].$3,
                            style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.75,
                                color: PandaColors.grey500)),
                      ]),
                ),
              ]),
            ],
          ]),
        ),
        _sysNote(PhosphorIcons.shieldCheck(PhosphorIconsStyle.fill),
            'هذي قواعد المعاينة للخصوصية والموقع — النص النهائي لسياسة الخصوصية يُعلن قبل الإطلاق، وما يتغيرش عليك بلا إشعار واضح.'),
      ],
    );
  }

  // --- consent / privacy actions ------------------------------------------

  void _consentSheet() {
    final bullets = <(IconData, String, String)>[
      (
        PhosphorIcons.moped(PhosphorIconsStyle.duotone),
        'علاش؟',
        'باش نعرضولك مهام قريبة منك، والزبون يتابع طلبه على الخريطة بعد ما تستلم الطلبية، وللسلامة وإثبات مسار المهمة.'
      ),
      (
        PhosphorIcons.clock(PhosphorIconsStyle.duotone),
        'إمتى يتتبع؟',
        'بس وانت «متاح» وعندك توصيل جارٍ، وعندك مؤشر واضح «موقعك يتبع توا». برا الوردية ما فيش تتبع.'
      ),
      (
        PhosphorIcons.eye(PhosphorIconsStyle.fill),
        'من يشوفه؟',
        'زبون هذا الطلب بس أثناء توصيل طلبه، والمنصة للتشغيل والسلامة. المتاجر والزبائن الثانيين ما يشوفوش موقعك.'
      ),
      (
        PhosphorIcons.lockKey(PhosphorIconsStyle.duotone),
        'يوقف فوراً',
        'لو سكّرت التطبيق نهائياً، أو طلعت غير متاح، أو كمّلت ورديتك. الزبون وقتها يشوف آخر موقع معروف ووقت آخر تحديث، بلا حركة وهمية.'
      ),
      (
        PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
        'تقدر توقفه أي وقت',
        'من «أرباحي > الخصوصية والموقع». نقاط مسار المهمة تنحفظ 30 يوماً للشكاوى وبعدها تنحذف، وما تنباع ولا تنشارك للإعلانات.'
      ),
    ];
    demoSheet(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
                size: 24, color: PandaColors.deep),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('فعّل موقعك باش تستلم مهام',
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: PandaColors.ink)),
            ),
          ]),
          const SizedBox(height: 8),
          const Text(
              'باش تكون «متاح» وتوصلك مهام قريبة، لازم توافق بنفسك على مشاركة موقعك. اقرأ شنو بيصير بالضبط قبل ما توافق:',
              style: TextStyle(
                  fontSize: 13.5, height: 1.7, color: PandaColors.grey700)),
          const SizedBox(height: 12),
          for (final b in bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(b.$1, size: 21, color: PandaColors.deep),
                const SizedBox(width: 10),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 13,
                          height: 1.7,
                          color: PandaColors.grey700),
                      children: [
                        TextSpan(
                            text: '${b.$2} ',
                            style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: PandaColors.ink)),
                        TextSpan(text: b.$3),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          _holdBtn('أوافق وأفعّل الموقع',
              PhosphorIcons.mapPin(PhosphorIconsStyle.duotone), () {
            Navigator.of(context).pop();
            setState(() {
              _consented = true;
              _appClosed = false;
              _available = true;
              _lastUpdate = DateTime.now();
            });
            _toast(_activeTask
                ? 'وافقت وفعّلت موقعك (معاينة) — انت متاح وموقعك يتبع توا لأن عندك مهمة جارية، وزبون هذا الطلب بس يشوفك.'
                : 'وافقت وفعّلت موقعك (معاينة) — انت متاح والمهام القريبة بتوصلك، وما فيش زبون يشوف موقعك لين تبدأ توصيل.');
          }),
          const SizedBox(height: 9),
          _tapBtn('لا، مش توا', PhosphorIcons.x(), () {
            Navigator.of(context).pop();
            setState(() => _available = false);
            _toast('تمام، مش توا — بلا موافقة على الموقع ما تقدرش تكون متاح '
                'ولا تستلم مهام. تقدر توافق أي وقت من «أرباحي > الخصوصية والموقع».');
          }, kind: 'ghost'),
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
                'بلا موافقة ما تقدرش تكون متاح ولا تستلم مهام — وتقدر توافق بعدين في أي وقت. هذي معاينة، ما فيش موقع حقيقي يتشارك من هنا.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12.5, height: 1.75, color: PandaColors.grey500)),
          ),
        ],
      ),
    );
  }

  void _revokeConsent() {
    if (!_consented) {
      _toast(
          'انت أصلاً مش موافق على مشاركة موقعك — التتبع واقف وما توصلكش مهام.');
      return;
    }
    setState(() {
      _consented = false;
      _available = false;
      _lastUpdate = DateTime.now();
    });
    _toast('انلغت موافقة الموقع (معاينة) — وقف التتبع فوراً وانت غير متاح، '
        'وما توصلكش مهام جديدة لين توافق من جديد.');
  }

  void _toggleAppClosed() {
    if (_appClosed) {
      if (!_consented) {
        setState(() => _appClosed = false);
        _toast('فتحت التطبيق (محاكاة) — لازم توافق على الموقع أولاً باش تكون '
            'متاح وتستلم مهام.');
        _consentSheet();
        return;
      }
      setState(() {
        _appClosed = false;
        _available = true;
        _lastUpdate = DateTime.now();
      });
      _toast('فتحت التطبيق ورجعت متاح (معاينة) — كمل تحديث موقعك، وزبون '
          'مهمتك الجارية بس يشوفك.');
    } else {
      setState(() {
        _appClosed = true;
        _available = false;
        _lastUpdate = DateTime.now();
      });
      _toast('محاكاة: سكّرت التطبيق نهائياً — وقف تتبع موقعك فوراً. بدّل '
          'للزبون وشوف «توقف تحديث موقع المندوب» وآخر تحديث.');
    }
  }

  void _simulateFirstTime() {
    setState(() {
      _consented = false;
      _available = false;
      _appClosed = false;
    });
    _consentSheet();
  }

  // --- logout / delete sheets ----------------------------------------------

  void _logoutSheet() {
    demoSheet(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(PhosphorIcons.arrowUUpRight(),
                size: 24, color: PandaColors.deep),
            const SizedBox(width: 8),
            const Text('تسجيل الخروج؟',
                style: TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: PandaColors.ink)),
          ]),
          const SizedBox(height: 8),
          const Text(
              'بتطلع من حساب المندوب على هذا الجهاز بس. أرباحك وسجل مهامك وتقييمك يقعدوا محفوظين، وتقدر ترجع برقم هاتفك في أي وقت.',
              style: TextStyle(
                  fontSize: 13.5, height: 1.7, color: PandaColors.grey700)),
          const Padding(
            padding: EdgeInsets.fromLTRB(2, 10, 2, 0),
            child: Text(
                'التأكيد بالضغط المطوّل 1.8 ثانية — سيّب صبعك بدري يلغي. الإجراء ينسجل في سجل إجراءات الحساب (معاينة).',
                style: TextStyle(
                    fontSize: 12.5, height: 1.75, color: PandaColors.grey500)),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: _tapBtn('إلغاء', PhosphorIcons.x(),
                    () => Navigator.of(context).pop(),
                    kind: 'ghost')),
            const SizedBox(width: 9),
            Expanded(
              flex: 2,
              child:
                  _holdBtn('تسجيل الخروج', PhosphorIcons.arrowUUpRight(), () {
                Navigator.of(context).pop();
                _toast('تم تسجيل الخروج (معاينة) — حسابك وبياناتك محفوظين، '
                    'والإجراء انسجل في سجل الحساب.');
                Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const OtpLoginScreen()));
              }, bg: PandaColors.ink),
            ),
          ]),
        ],
      ),
    );
  }

  void _deleteSheet() {
    String? reason;
    demoSheet(
      context,
      StatefulBuilder(builder: (sheet, setSheet) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(PhosphorIcons.trash(PhosphorIconsStyle.duotone),
                  size: 24, color: PandaColors.badgeRed),
              const SizedBox(width: 8),
              const Text('حذف الحساب نهائياً؟',
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: PandaColors.ink)),
            ]),
            const SizedBox(height: 8),
            const Text(
                'هذي خطوة ما تتراجعش. قبل ما تكمل، تأكد إنك فاهم شنو بيصير:',
                style: TextStyle(
                    fontSize: 13.5, height: 1.7, color: PandaColors.grey700)),
            const SizedBox(height: 10),
            for (final t in [
              'حساب المندوب وسجل مهامك وتقييمك ينحذفوا نهائياً.',
              'أرباح ما انسحبتش تضيع لو حذفت قبل سحبها.',
              'ما تقدرش تستلم مهام جديدة لين تسجل وتتوثق من جديد.',
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                          PhosphorIcons.warningCircle(
                              PhosphorIconsStyle.duotone),
                          size: 16,
                          color: PandaColors.badgeRed),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(t,
                            style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.7,
                                color: PandaColors.grey700)),
                      ),
                    ]),
              ),
            const SizedBox(height: 12),
            const Text('علاش تبي تحذف حسابك؟',
                style: TextStyle(
                    fontWeight: FontWeight.w800, color: PandaColors.ink)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final r in [
                'ما عادش نستخدم التطبيق',
                'عندي حساب ثاني',
                'قلق على خصوصيتي',
                'سبب ثاني',
              ])
                ChoiceChip(
                  label: Text(r),
                  selected: reason == r,
                  onSelected: (_) => setSheet(() => reason = r),
                ),
            ]),
            const SizedBox(height: 16),
            _holdBtn(
              reason == null ? 'اختر سبباً أولاً' : 'حذف الحساب نهائياً',
              PhosphorIcons.trash(PhosphorIconsStyle.duotone),
              reason == null
                  ? null
                  : () {
                      Navigator.of(sheet).pop();
                      _toast('معاينة: انسجل طلب حذف الحساب في سجل الإجراءات — '
                          'هنا يتنفذ الحذف النهائي في النسخة الحقيقية، وحسابك ما انحذفش.');
                    },
              bg: PandaColors.badgeRed,
              duration: const Duration(milliseconds: 3000),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(2, 10, 2, 0),
              child: Text(
                  'اضغط مطولاً 3 ثواني وخلّي صبعك على الزر لين يكمل الشريط — لو سيّبته بدري يلغي ويرجع من الصفر. الإجراء ينسجل في سجل إجراءات الحساب. هذي معاينة، ما يتنفذش حذف حقيقي.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12.5,
                      height: 1.75,
                      color: PandaColors.grey500)),
            ),
            const SizedBox(height: 9),
            _tapBtn('إلغاء، بنخلي حسابي', PhosphorIcons.x(),
                () => Navigator.of(sheet).pop(),
                kind: 'ghost'),
          ],
        );
      }),
    );
  }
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
        city: 'طرابلس',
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
            rows: const [
              ('النشاط', 'تجارة عطور ومستحضرات عناية'),
              ('رقم الرخصة', '•••• 2046'),
              ('سارية لين', 'ديسمبر 2026'),
              ('المدينة', 'طرابلس'),
            ],
          ),
          _AdminDoc(
            icon: PhosphorIcons.warehouse(PhosphorIconsStyle.duotone),
            title: 'إثبات مكان العمل والمخزن الخاص',
            desc: 'عقد إيجار محل ومخزن · انرفع 28 ديسمبر',
            ok: true,
            file: 'عقد-المحل-والمخزن.pdf',
            rows: const [
              ('المكان', 'محل + مخزن خاص بالمتجر'),
              ('العنوان', 'طرابلس · حي الأندلس'),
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
        city: 'بنغازي',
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
            rows: const [
              ('النشاط', 'مكتبة وقرطاسية'),
              ('رقم الرخصة', '•••• 1173'),
              ('سارية لين', 'أكتوبر 2026'),
              ('المدينة', 'بنغازي'),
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
          height: 1.35,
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
              height: 1.45,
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
      'مراجعة ملف متجر (بيانات تجربة)',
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
        '${msg.replaceAll(' (معاينة)', '')} — انأكد بالضغط المطوّل.',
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
    _admToast(context,
        'سجلنا قرارك على $what (معاينة) — القرار يوصل للطرفين بكلام واضح.');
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
          'اعتمدت ووثّقت ${s.name} (معاينة) — بعد ما شفت أوراقه وهدرزت معاه.',
          'تمام، راجعنا أوراقك واعتمدنا متجرك ووثّقناه. أهلاً بيك في ATLAS، ومنتجاتك تولي ظاهرة للزبائن.',
        ),
      'docs' => (
          'انطلب استكمال الأوراق',
          'warn',
          'طلبت من المتجر استكمال أوراقه — يقعد بلا شارة توثيق وبلا ظهور للزبائن لين تكتمل، والطلب وصله في محادثة الاعتماد.',
          'طلبت من ${s.name} استكمال الأوراق (معاينة) — وصله الطلب في المحادثة.',
          'راجعنا ملفك، ونحتاجوا تستكمل الأوراق الناقصة قبل الاعتماد. ارفعها في ملفك وعلّمنا هنا.',
        ),
      _ => (
          'قرارك: رفض الاعتماد',
          'warn',
          'رفضت طلب الاعتماد — القرار وسببه يوصلوا للمتجر بكلام واضح في محادثة الاعتماد، وما يظهرش للزبائن.',
          'رفضت طلب اعتماد ${s.name} (معاينة) — القرار يوصله بكلام واضح.',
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
          'انت مدير المتاجر بس: اعتماد وإيقاف وشكاوى واعتدال تقييمات وأداء كل متجر — المنصة بلا مخازن، والمخزون عند كل متجر. بيانات معاينة.',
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
          chip: _complaintCountDropped
              ? 'نقص العدد بعد قرارك (معاينة)'
              : '4 شكاوى',
        ),
        _complaintCard(),
        _admSection(
          PhosphorIcons.flag(),
          'تقييمات مسيئة مبلغ عليها',
          chip: _modCountDropped ? 'نقص العدد بعد قرارك (معاينة)' : 'بلاغان',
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
          chip: 'معاينة',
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
                              'أوقفت $name مؤقتاً (معاينة) — منتجاته ما تظهرش لين يتصلح وضعه.',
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
                                  'استرجعت حق الزبون في طلب #P-0910 (معاينة) — المبلغ رجع لمحفظته والمنتج يرجع لمتجره.',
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
                                  'انحذف التعليق المسيء (معاينة) — وصاحبه ما يعرفش من بلّغ.',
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
                    Icon(PhosphorIcons.caretLeft(),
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
              'معاينة: متابعة أداء المتاجر والتزامها — المخزون والتجهيز والتغليف مسؤولية كل متجر.'),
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
              'معاينة: إعلانات بداية بعدّاد وتخطي وسقف يومي، وكل موضع ممول موسوم «إعلان».'),
        ),
        row(
          icon: PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
          title: 'اعتدال المحتوى والعقوبات',
          sub: 'تدرج واضح قبل أي إيقاف',
          onTap: () => _admToast(
              context, 'معاينة: اعتدال محتوى وعقوبات متدرجة بقواعد معلنة.'),
        ),
        row(
          icon: PhosphorIcons.slidersHorizontal(PhosphorIconsStyle.duotone),
          title: 'إعدادات الأرقام',
          sub: 'مهل وحدود وأسعار إعلانات — قرار إدارة',
          onTap: () => _admToast(context,
              'معاينة: أرقام التشغيل إعدادات قابلة للتعديل بقرار الإدارة، بلا قيم نهائية موعودة هنا.'),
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
              'شوف بياناته وأوراقه ومنتجاته، وراسله وتأكد بنفسك — القرار بعدها بس. بيانات معاينة.',
              style: TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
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
                        height: 1.35,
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
                          height: 1.45,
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
    _admToast(context,
        'انبعثت رسالتك لـ${s.name} (معاينة) — المحادثة مسجلة داخل التطبيق.');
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
              'هدرز مع المتجر قبل الاعتماد، واسأله على أوراقه — الكلام داخل التطبيق ومسجل. بيانات معاينة.',
              style: TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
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
                                height: 1.4,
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
        _rSectionTitle('منتجاتي ومخزوني', chip: 'بيانات معاينة'),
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
            height: 1.45,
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
                        height: 1.35,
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
                  label: const Text('تعديل'),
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
                          sheetTitle(context, 'صور $name',
                              'صور المنتج الحقيقية — بيانات معاينة'),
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
                                  child: const Text('تمام'))),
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
