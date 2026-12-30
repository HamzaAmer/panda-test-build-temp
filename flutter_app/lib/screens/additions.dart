import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../widgets/panda_map.dart';

/// Preview additions approved by Hamza 2026-12-30, matching the web
/// preview as closely as feasible in demo UI. Everything here is demo
/// data labelled as preview; real wiring is TODO(codex) for ChatGPT.
/// Model: NO platform warehouses — stores own stock/prep/packaging,
/// courier picks up from the store directly to the customer.

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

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
    ('أحمد من طرابلس', 5, 'تعامل راقي والتغليف ممتاز، وصلني في وقته.',
        'شكراً لثقتك، نورتنا.'),
    ('سارة', 4, 'المنتج مطابق للوصف، الرد تأخر شوية بس تمام.', null),
  ];
  String _filter = 'الكل';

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
                  HoldToConfirmButton(
                    label: 'قيّم المتجر — اضغط مطولاً',
                    icon: PhosphorIcons.star(PhosphorIconsStyle.fill),
                    onConfirmed: () => _rateSheet(context),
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
                leading: Icon(PhosphorIcons.userCircle(
                    PhosphorIconsStyle.duotone),
                    size: 36, color: PandaColors.deep),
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
                        onPressed: () =>
                            _snack(context, 'شكراً — بيانات معاينة'),
                        icon: Icon(PhosphorIcons.thumbsUp(), size: 16),
                        label: const Text('مفيد'),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            _snack(context, 'وصل بلاغك — بيانات معاينة'),
                        icon: Icon(PhosphorIcons.flag(), size: 16),
                        label: const Text('بلاغ'),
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
                      icon: Icon(
                          PhosphorIcons.star(PhosphorIconsStyle.fill),
                          size: 34,
                          color: i <= stars
                              ? PandaColors.amber
                              : PandaColors.border),
                    ),
                ]),
                Wrap(spacing: 8, children: [
                  for (final t in ['تعامل راقي', 'تغليف ممتاز', 'رد سريع'])
                    Chip(label: Text(t)),
                ]),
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
                  onPressed: () =>
                      _snack(sheet, 'إضافة صورة — بيانات معاينة'),
                  icon: Icon(PhosphorIcons.camera()),
                  label: const Text('صورة اختيارية'),
                ),
                const SizedBox(height: 12),
                HoldToConfirmButton(
                  label: 'انشر التقييم — اضغط مطولاً',
                  // TODO(codex): insert rating, update aggregate live.
                  onConfirmed: () {
                    setState(() => _reviews.insert(
                        0,
                        (
                          'أنت',
                          stars,
                          controller.text.isEmpty
                              ? 'تجربة ممتازة.'
                              : controller.text,
                          null
                        )));
                    Navigator.of(sheet).pop();
                    _snack(context, 'اننشر تقييمك — بيانات معاينة');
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

class CustomerTrackingSection extends StatefulWidget {
  const CustomerTrackingSection({super.key});
  @override
  State<CustomerTrackingSection> createState() =>
      _CustomerTrackingSectionState();
}

class _CustomerTrackingSectionState extends State<CustomerTrackingSection> {
  bool _pickedUp = false;
  bool _stale = false;

  @override
  Widget build(BuildContext context) {
    // TODO(codex): real map — flutter_map + OpenStreetMap tiles + OSRM
    // route (free APIs, Hamza list), live courier position only while
    // courier consented + active delivery; stops when courier closes
    // app/offline, then show stale state below, never fake movement.
    // Contact unlocks only after confirm + pay + courier pickup;
    // push notification at pickup. In-app call, no personal numbers,
    // number/link blocking in chat.
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
                  color: PandaColors.deep),
              const SizedBox(width: 8),
              Expanded(
                child: Text('تتبع طلبك على الخريطة',
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              const Chip(label: Text('طرابلس')),
            ]),
            const SizedBox(height: 10),
            PandaMap(height: 260, stale: _stale, moving: _pickedUp),
            const SizedBox(height: 8),
            Text(_stale ? 'توقف تحديث موقع المندوب — آخر تحديث قبل 4 دقائق' : _pickedUp ? 'المندوب في الطريق إليك' : 'المتجر يجهز طلبك من مخزونه'),
            if (_pickedUp && !_stale) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: PandaColors.softBlue,
                  borderRadius: BorderRadius.circular(PandaRadius.md),
                ),
                child: Row(children: [
                  Icon(PhosphorIcons.bell(PhosphorIconsStyle.fill),
                      color: PandaColors.deep),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                        'المندوب استلم طلبيتك من المتجر ومتوجه بها ليك'),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(PhosphorIcons.userCircle(
                  PhosphorIconsStyle.duotone),
                  size: 40, color: PandaColors.deep),
              title: const Text('يوسف — مندوبك'),
              subtitle: const Text('تقييم 4.9 · دراجة نارية — بيانات معاينة'),
            ),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickedUp
                      ? () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const SupportScreen(
                              roleLabel: 'المندوب يوسف')))
                      : null,
                  icon: Icon(PhosphorIcons.chatCircle()),
                  label: const Text('راسل المندوب'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _pickedUp
                      ? () => _snack(context,
                          'مكالمة داخل التطبيق — بيانات معاينة')
                      : null,
                  icon: Icon(PhosphorIcons.phone()),
                  label: const Text('اتصل بالمندوب'),
                ),
              ),
            ]),
            if (!_pickedUp)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                    'يتاح التواصل مع المندوب بعد تأكيد الطلب والدفع واستلامه الطلبية من المتجر.'),
              ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [
              OutlinedButton(
                onPressed: () => setState(() {
                  _pickedUp = !_pickedUp;
                  _stale = false;
                }),
                child: Text(_pickedUp
                    ? 'محاكاة: قبل الاستلام'
                    : 'محاكاة: المندوب استلم'),
              ),
              OutlinedButton(
                onPressed: _pickedUp
                    ? () => setState(() => _stale = !_stale)
                    : null,
                child: const Text('محاكاة: سكّر التطبيق'),
              ),
            ]),
            const SizedBox(height: 8),
            const Text('رمز الاستلام عندك أنت بس: 4821 — بيانات معاينة'),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Gaps: OTP, address pin, notifications, support, search filters, privacy
// ---------------------------------------------------------------------------

class OtpLoginScreen extends StatelessWidget {
  const OtpLoginScreen({super.key});
  @override
  Widget build(BuildContext context) {
    // TODO(codex): Supabase Auth phone OTP, rate limit, secure session.
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('أهلاً بيك في PANDA',
            style: Theme.of(context).textTheme.headlineSmall),
        const Text('دخولك برقم هاتفك ورمز تأكيد يوصلك برسالة.'),
        const SizedBox(height: 20),
        const TextField(
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
              labelText: 'رقم الهاتف', hintText: '09xxxxxxxx',
              border: OutlineInputBorder()),
        ),
        const SizedBox(height: 14),
        HoldToConfirmButton(
          label: 'ابعت رمز التأكيد — اضغط مطولاً',
          onConfirmed: () => _snack(context, 'انبعت الرمز — بيانات معاينة'),
        ),
        const SizedBox(height: 20),
        const TextField(
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: InputDecoration(
              labelText: 'رمز التأكيد', border: OutlineInputBorder()),
        ),
        HoldToConfirmButton(
          label: 'تأكيد الدخول — اضغط مطولاً',
          onConfirmed: () => Navigator.of(context).pop(),
        ),
      ]),
    );
  }
}

class AddressPinScreen extends StatelessWidget {
  const AddressPinScreen({super.key});
  @override
  Widget build(BuildContext context) {
    // TODO(codex): real OSM map pin + Nominatim reverse label, saved
    // addresses; courier sees area before pickup, exact after.
    return Scaffold(
      appBar: AppBar(title: const Text('عنوان التوصيل')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const PandaMap(height: 300, moving: false),
        const SizedBox(height: 8),
        const Text('حرّك الخريطة وحط الدبوس على مكانك بالضبط'),
        const SizedBox(height: 16),
        const TextField(
            decoration: InputDecoration(
                labelText: 'المدينة والحي', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        const TextField(
            decoration: InputDecoration(
                labelText: 'علامة قريبة تساعد المندوب',
                border: OutlineInputBorder())),
        const SizedBox(height: 16),
        HoldToConfirmButton(
          label: 'احفظ العنوان — اضغط مطولاً',
          onConfirmed: () => Navigator.of(context).pop(),
        ),
      ]),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    // TODO(codex): push tokens + notifications table, every order state.
    const items = [
      ('المندوب استلم طلبيتك من المتجر ومتوجه بها ليك', 'توّا'),
      ('تم تأكيد طلبك والدفع', 'قبل ساعة'),
      ('المتجر يجهز طلبك', 'قبل ساعتين'),
      ('انخفض سعر منتج في مفضلتك', 'أمس'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('الإشعارات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(spacing: 8, children: [
            for (final f in ['الكل', 'طلباتي', 'العروض'])
              ChoiceChip(label: Text(f), selected: f == 'الكل',
                  onSelected: (_) {}),
          ]),
          const SizedBox(height: 12),
          for (final (text, timeLabel) in items)
            Card(
              child: ListTile(
                leading: Icon(PhosphorIcons.bell(
                    PhosphorIconsStyle.duotone),
                    color: PandaColors.deep),
                title: Text(text),
                subtitle: Text('$timeLabel — بيانات معاينة'),
              ),
            ),
        ],
      ),
    );
  }
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key, this.roleLabel = 'دعم PANDA'});
  final String roleLabel;
  @override
  Widget build(BuildContext context) {
    // TODO(codex): support tickets for customer/store/courier, linked
    // to order, escalation, number/link blocking.
    return Scaffold(
      appBar: AppBar(title: Text(roleLabel)),
      body: Column(children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Wrap(spacing: 8, children: [
              for (final t in ['وين وصلت؟', 'العنوان', 'عندي مشكلة في طلب'])
                Chip(label: Text(t)),
            ]),
            const SizedBox(height: 16),
            const Card(
              child: ListTile(
                title: Text('أهلاً بيك، كيف نقدر نساعدك؟'),
                subtitle: Text('الكلام داخل التطبيق بس — بيانات معاينة'),
              ),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            const Expanded(
              child: TextField(
                decoration: InputDecoration(
                    hintText: 'اكتب رسالتك', border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: () => _snack(context, 'انبعتت — بيانات معاينة'),
              icon: Icon(PhosphorIcons.paperPlaneTilt()),
            ),
          ]),
        ),
      ]),
    );
  }
}

class SearchFiltersScreen extends StatefulWidget {
  const SearchFiltersScreen({super.key});
  @override
  State<SearchFiltersScreen> createState() => _SearchFiltersScreenState();
}

class _SearchFiltersScreenState extends State<SearchFiltersScreen> {
  double _maxPrice = 500;
  @override
  Widget build(BuildContext context) {
    // TODO(codex): server search/filters price/city/verified/rating/
    // prep time; image search + similar in v1, own model.
    return Scaffold(
      appBar: AppBar(title: const Text('بحث وفلاتر')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const TextField(
          decoration: InputDecoration(
              hintText: 'دوّر على منتج أو متجر',
              border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        Text('أعلى سعر: ${_maxPrice.round()} د.ل'),
        Slider(
          value: _maxPrice,
          min: 10,
          max: 2000,
          onChanged: (v) => setState(() => _maxPrice = v),
        ),
        Wrap(spacing: 8, children: [
          for (final f in [
            'طرابلس', 'بنغازي', 'متجر موثّق', 'تقييم 4.5+', 'تجهيز سريع',
            'شحن مجاني'
          ])
            FilterChip(label: Text(f), selected: false,
                onSelected: (_) {}),
        ]),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () =>
              _snack(context, 'بحث بالصورة — بيانات معاينة'),
          icon: Icon(PhosphorIcons.camera()),
          label: const Text('ابحث بالصورة عن المشابه'),
        ),
        const SizedBox(height: 16),
        HoldToConfirmButton(
          label: 'طبّق الفلاتر — اضغط مطولاً',
          onConfirmed: () => Navigator.of(context).pop(),
        ),
      ]),
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الخصوصية')),
      body: ListView(padding: const EdgeInsets.all(20), children: const [
        Text(
          'موقع المندوب يتتبع بموافقته الصريحة، وقت ما هو متاح وفي '
          'توصيل نشط بس، والزبون يشوفه لتوصيل طلبه بس. لو سكّر '
          'المندوب التطبيق نهائياً أو طلع غير متصل يوقف التتبع فوراً. '
          'عنوان الزبون منطقة بس قبل استلام المندوب، ودقيق بعده، '
          'وينخفى بعد التسليم. صورة بحث الزبون خاصة وتنحذف تلقائياً '
          'وما تطلعش لطرف ثالث.',
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Checkout extras + cancel/return (cart/orders)
// ---------------------------------------------------------------------------

class CheckoutExtrasSection extends StatelessWidget {
  const CheckoutExtrasSection({super.key});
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
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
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
                'طرق الدفع: معاملات · سداد · إدفعلي · موبي كاش · محفظة PANDA'),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _snack(context,
                  'فشل الدفع؟ عاود المحاولة بلا طلب مكرر — بيانات معاينة'),
              icon: Icon(PhosphorIcons.arrowCounterClockwise()),
              label: const Text('محاكاة فشل الدفع وإعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}

class CancelReturnSection extends StatelessWidget {
  const CancelReturnSection({super.key});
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
                'قبل تجهيز المتجر تقدر تلغي، وبعد الاستلام تفتح طلب '
                'إرجاع ويرجع الطرد للمتجر نفسه. حقك في الاسترجاع '
                'محفوظ لو ثبتت المشكلة، والقواعد والمهل تظهر هنا '
                'قبل ما تأكد.'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      _snack(context, 'إلغاء الطلب — بيانات معاينة'),
                  child: const Text('إلغاء الطلب'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      _snack(context, 'طلب إرجاع — بيانات معاينة'),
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
// Courier role only: مهامي / مساري / الرسائل / أرباحي
// ---------------------------------------------------------------------------

class CourierTabs extends StatefulWidget {
  const CourierTabs({super.key});
  @override
  State<CourierTabs> createState() => _CourierTabsState();
}

class _CourierTabsState extends State<CourierTabs> {
  int _tab = 0;
  bool _available = false;
  bool _consented = false;

  @override
  Widget build(BuildContext context) {
    // Courier NEVER sees customer screens (طلباتي/تتبع الزبون/تقييم
    // متجر/شكوى زبون). TODO(codex): courier RLS, assignment, custody
    // QR/photo, proof of delivery, earnings; location consent gate,
    // tracking stops on app close/offline/shift end.
    final pages = [_tasks(), _route(), _messages(), _earnings()];
    return Column(children: [
      Expanded(child: pages[_tab]),
      NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
              icon: Icon(PhosphorIcons.clipboardText()),
              label: 'مهامي'),
          NavigationDestination(
              icon: Icon(PhosphorIcons.mapTrifold()), label: 'مساري'),
          NavigationDestination(
              icon: Icon(PhosphorIcons.chatCircle()), label: 'الرسائل'),
          NavigationDestination(
              icon: Icon(PhosphorIcons.wallet()), label: 'أرباحي'),
        ],
      ),
    ]);
  }

  Widget _tasks() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Card(
            child: SwitchListTile(
              title: Text(_available ? 'متاح لاستلام مهام' : 'مش متاح'),
              subtitle: Text(_consented
                  ? (_available
                      ? 'موقعك يتبع توا وقت المهمة النشطة بس'
                      : 'التتبع واقف')
                  : 'لازم توافق على الموقع قبل ما تكون متاح'),
              value: _available,
              onChanged: (v) {
                if (v && !_consented) {
                  _consentSheet();
                } else {
                  setState(() => _available = v);
                }
              },
            ),
          ),
          const SectionHeader(title: 'مهامي'),
          Card(
            child: ListTile(
              leading: Icon(PhosphorIcons.storefront(),
                  color: PandaColors.deep),
              title: const Text('مهمة جديدة: استلام من متجر التقنية'),
              subtitle: const Text(
                  'أجرك واضح قبل القبول · التوصيل لحي الأندلس — بيانات معاينة'),
              trailing: SizedBox(
                width: 120,
                child: HoldToConfirmButton(
                  label: 'اقبل المهمة',
                  height: 44,
                  onConfirmed: () =>
                      _snack(context, 'قبلت المهمة — بيانات معاينة'),
                ),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading:
                  Icon(PhosphorIcons.package(), color: PandaColors.deep),
              title: const Text('استلام من المتجر بالصورة والرمز'),
              subtitle: const Text('المتجر جهز وغلّف من مخزونه'),
              trailing: SizedBox(
                width: 120,
                child: HoldToConfirmButton(
                  label: 'أكد الاستلام',
                  height: 44,
                  onConfirmed: () => _snack(context,
                      'استلمت، والزبون وصله إشعار — بيانات معاينة'),
                ),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(PhosphorIcons.checkCircle(),
                  color: PandaColors.deep),
              title: const Text('تسليم للزبون برمزه وصورة إثبات'),
              subtitle: const Text(
                  'تعذّر التسليم؟ الطرد يرجع للمتجر نفسه'),
              trailing: SizedBox(
                width: 120,
                child: HoldToConfirmButton(
                  label: 'أكد التسليم',
                  height: 44,
                  onConfirmed: () =>
                      _snack(context, 'تم التسليم — بيانات معاينة'),
                ),
              ),
            ),
          ),
          const Card(
            child: ListTile(
              title: Text('ما فيش مندوب قريب؟'),
              subtitle: Text(
                  'المنصة تعرض الحالة بصدق للزبون بلا وعد بوقت — تعيين المندوب عند الربط'),
            ),
          ),
        ],
      );

  Widget _route() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const PandaMap(height: 340),
          const SizedBox(height: 8),
          const Text('مسارك أنت: للمتجر وبعدها للزبون'),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: Icon(PhosphorIcons.crosshair()),
                label: const Text('متابعة موقعي'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: Icon(PhosphorIcons.arrowCounterClockwise()),
                label: const Text('إعادة التمركز'),
              ),
            ),
          ]),
        ],
      );

  Widget _messages() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          for (final (name, sub) in [
            ('الزبون — طلب #P-1057', 'بعد الاستلام بس'),
            ('متجر التقنية', 'تنسيق الاستلام'),
            ('دعم PANDA', 'مساعدة المندوب'),
          ])
            Card(
              child: ListTile(
                leading: Icon(PhosphorIcons.chatCircle(),
                    color: PandaColors.deep),
                title: Text(name),
                subtitle: Text(sub),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => SupportScreen(roleLabel: name))),
              ),
            ),
        ],
      );

  Widget _earnings() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const Card(
            child: ListTile(
              title: Text('أرباح اليوم'),
              subtitle: Text('6 توصيلات مكتملة · تقييمك 4.9 — بيانات معاينة'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(PhosphorIcons.shieldCheck(),
                  color: PandaColors.deep),
              title: const Text('خصوصية موقعي'),
              subtitle: Text(_consented
                  ? 'الموافقة مفعّلة، التتبع وقت المهمة النشطة بس ويوقف لو سكرت التطبيق'
                  : 'الموافقة مش مفعّلة'),
              trailing: TextButton(
                onPressed: _consented
                    ? () => setState(() {
                          _consented = false;
                          _available = false;
                        })
                    : _consentSheet,
                child: Text(_consented ? 'إلغاء الموافقة' : 'تفعيل'),
              ),
            ),
          ),
          const Card(
            child: ListTile(
              title: Text('مركبتي وأوراقي'),
              subtitle: Text('دراجة نارية · الأوراق مكتملة — بيانات معاينة'),
            ),
          ),
        ],
      );

  void _consentSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.all(12),
        child: GlassSurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('موافقة على تتبع موقعك',
                  style: Theme.of(sheet).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text(
                  'ليش؟ باش الزبون يتبع توصيل طلبه. إمتى؟ وانت متاح '
                  'وفي مهمة جارية بس. من يشوفه؟ زبون الطلب وقت '
                  'التوصيل والمنصة. لو سكرت التطبيق نهائياً أو طلعت '
                  'غير متصل يوقف التتبع فوراً، وتقدر تلغي الموافقة '
                  'أي وقت من أرباحي.'),
              const SizedBox(height: 14),
              HoldToConfirmButton(
                label: 'أوافق وأفعّل الموقع — اضغط مطولاً',
                // TODO(codex): record consent, request OS permission.
                onConfirmed: () {
                  setState(() {
                    _consented = true;
                    _available = true;
                  });
                  Navigator.of(sheet).pop();
                },
              ),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(sheet).pop(),
                  child: const Text('لا، مش توا'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Admin: store approval with documents + chat; store product CRUD
// ---------------------------------------------------------------------------

class AdminApprovalSection extends StatelessWidget {
  const AdminApprovalSection({super.key});
  @override
  Widget build(BuildContext context) {
    // TODO(codex): verification documents in private storage, approve
    // blocked while a document is missing, admin-store chat, suspend,
    // complaints, abusive-review moderation, per-store performance.
    const stores = [
      ('متجر الواحة', 'طرابلس', true),
      ('مكتبة المدينة', 'مصراتة', false),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'متاجر بانتظار الاعتماد'),
        for (final (name, city, complete) in stores)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Card(
              child: ListTile(
                leading: Icon(PhosphorIcons.storefront(),
                    color: PandaColors.deep),
                title: Text(name),
                subtitle: Text(complete
                    ? '$city · الأوراق 4/4 مكتملة'
                    : '$city · الأوراق 3/4، ناقص إثبات مكان العمل'),
                trailing: Icon(PhosphorIcons.caretLeft()),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                        _StoreReviewScreen(name: name, complete: complete))),
              ),
            ),
          ),
        const SectionHeader(title: 'إدارة المتاجر'),
        for (final t in [
          'أداء كل متجر',
          'إيقاف متجر',
          'شكاوى ووساطة',
          'اعتدال التقييمات المسيئة',
        ])
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Card(
              child: ListTile(
                leading: Icon(PhosphorIcons.shieldCheck(),
                    color: PandaColors.deep),
                title: Text(t),
                onTap: () =>
                    _snack(context, '$t — بيانات معاينة'),
              ),
            ),
          ),
      ],
    );
  }
}

class _StoreReviewScreen extends StatelessWidget {
  const _StoreReviewScreen({required this.name, required this.complete});
  final String name;
  final bool complete;
  @override
  Widget build(BuildContext context) {
    const docs = [
      'هوية صاحب المتجر',
      'سجل / رخصة نشاط',
      'إثبات مكان العمل والمخزن الخاص',
      'حساب دفع',
    ];
    return Scaffold(
      appBar: AppBar(title: Text('ملف $name')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('راجع المتجر وأوراقه قبل الاعتماد، وكلمه شات لو تبي تتأكد.'),
        const SizedBox(height: 12),
        for (var i = 0; i < docs.length; i++)
          Card(
            child: ListTile(
              leading: Icon(
                (!complete && i == 2)
                    ? PhosphorIcons.warning()
                    : PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                color: (!complete && i == 2)
                    ? PandaColors.amber
                    : PandaColors.success,
              ),
              title: Text(docs[i]),
              subtitle:
                  Text((!complete && i == 2) ? 'ناقص' : 'مكتمل — اضغط للعرض'),
              onTap: () =>
                  _snack(context, 'عرض المستند — بيانات معاينة'),
            ),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SupportScreen(roleLabel: 'محادثة $name'))),
          icon: Icon(PhosphorIcons.chatCircle()),
          label: const Text('راسل المتجر'),
        ),
        const SizedBox(height: 16),
        HoldToConfirmButton(
          label: complete
              ? 'اعتماد المتجر — اضغط مطولاً'
              : 'الاعتماد مقفل: في ورقة ناقصة',
          onConfirmed: complete
              ? () {
                  Navigator.of(context).pop();
                  _snack(context, 'تم الاعتماد — بيانات معاينة');
                }
              : null,
        ),
        const SizedBox(height: 10),
        HoldToConfirmButton(
          label: 'طلب استكمال الأوراق — اضغط مطولاً',
          backgroundColor: PandaColors.deep,
          onConfirmed: () => Navigator.of(context).pop(),
        ),
        const SizedBox(height: 10),
        HoldToConfirmButton(
          label: 'رفض — اضغط مطولاً',
          backgroundColor: PandaColors.badgeRed,
          onConfirmed: () => Navigator.of(context).pop(),
        ),
      ]),
    );
  }
}

class StoreCrudSection extends StatelessWidget {
  const StoreCrudSection({super.key});
  @override
  Widget build(BuildContext context) {
    // TODO(codex): store product CRUD + images + own stock/prices,
    // RLS store-own rows only.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'منتجاتي ومخزوني'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: HoldToConfirmButton(
            label: 'ضيف منتج — اضغط مطولاً',
            icon: PhosphorIcons.plus(),
            onConfirmed: () =>
                _snack(context, 'إضافة منتج — بيانات معاينة'),
          ),
        ),
        for (final p in ['سماعات لاسلكية', 'ساعة ذكية'])
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Card(
              child: ListTile(
                leading:
                    Icon(PhosphorIcons.package(), color: PandaColors.deep),
                title: Text(p),
                subtitle: const Text('مخزونك عندك في متجرك — بيانات معاينة'),
                trailing: Wrap(children: [
                  IconButton(
                    tooltip: 'تعديل',
                    onPressed: () =>
                        _snack(context, 'تعديل منتج — بيانات معاينة'),
                    icon: Icon(PhosphorIcons.pencilSimple()),
                  ),
                  IconButton(
                    tooltip: 'حذف',
                    onPressed: () =>
                        _snack(context, 'حذف بالضغط المطول — بيانات معاينة'),
                    icon: Icon(PhosphorIcons.trash()),
                  ),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}
