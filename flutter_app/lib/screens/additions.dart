import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../data/demo_data.dart';
import '../widgets/panda_map.dart';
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
    ('أحمد من طرابلس', 5, 'تعامل راقي والتغليف ممتاز، وصلني في وقته.',
        'شكراً لثقتك، نورتنا.'),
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
                            setState(() => _helpful.add(name)),
                        icon: Icon(PhosphorIcons.thumbsUp(), size: 16),
                        label: Text(_helpful.contains(name)
                            ? 'شكراً لرأيك'
                            : 'مفيد'),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _reported.add(name)),
                        icon: Icon(PhosphorIcons.flag(), size: 16),
                        label: Text(_reported.contains(name)
                            ? 'وصل بلاغك'
                            : 'بلاغ'),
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
                    final ok =
                        await attachPhotoSheet(sheet, 'صورة للتقييم');
                    if (ok) setSheet(() => _ratePhoto = true);
                  },
                  icon: Icon(PhosphorIcons.camera()),
                  label:
                      Text(_ratePhoto ? 'الصورة مرفقة' : 'صورة اختيارية'),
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
                      ? () => openCall(context, 'يوسف — مندوبك', 'مندوب التوصيل')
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
        Text('أهلاً بيك في PANDA',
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
        HoldToConfirmButton(
          label: _sent
              ? 'عاود إرسال الرمز — اضغط مطولاً'
              : 'ابعت رمز التأكيد — اضغط مطولاً',
          onConfirmed: () {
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
          HoldToConfirmButton(
            label: 'تأكيد الدخول — اضغط مطولاً',
            onConfirmed: () {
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

class AddressPinScreen extends StatefulWidget {
  const AddressPinScreen({super.key});
  @override
  State<AddressPinScreen> createState() => _AddressPinScreenState();
}

class _AddressPinScreenState extends State<AddressPinScreen> {
  final _city = TextEditingController(text: 'طرابلس — حي الأندلس');
  final _landmark = TextEditingController();
  bool _saved = false;
  @override
  Widget build(BuildContext context) {
    // TODO(codex): real OSM map pin + Nominatim reverse label, saved
    // addresses; courier sees area before pickup, exact after.
    return Scaffold(
      appBar: AppBar(title: const Text('عنوان التوصيل')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const PandaMap(height: 300, moving: false),
        const SizedBox(height: 8),
        const Text('حرّك الخريطة وحط الدبوس على مكانك بالضبط — بيانات معاينة'),
        const SizedBox(height: 16),
        TextField(
            controller: _city,
            decoration: const InputDecoration(
                labelText: 'المدينة والحي', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(
            controller: _landmark,
            decoration: const InputDecoration(
                labelText: 'علامة قريبة تساعد المندوب',
                border: OutlineInputBorder())),
        const SizedBox(height: 16),
        if (_saved)
          Card(
              child: ListTile(
            leading: Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                color: PandaColors.success),
            title: Text('انحفظ عنوانك: ${_city.text}'),
            subtitle: const Text('بيانات معاينة'),
          ))
        else
          HoldToConfirmButton(
            label: 'احفظ العنوان — اضغط مطولاً',
            onConfirmed: () => setState(() => _saved = true),
          ),
      ]),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'الكل';
  @override
  Widget build(BuildContext context) {
    // TODO(codex): push tokens + notifications table, every order state.
    const items = [
      ('طلباتي', 'المندوب استلم طلبيتك من المتجر ومتوجه بها ليك', 'توّا'),
      ('طلباتي', 'تم تأكيد طلبك والدفع', 'قبل ساعة'),
      ('طلباتي', 'المتجر يجهز طلبك', 'قبل ساعتين'),
      ('العروض', 'انخفض سعر منتج في مفضلتك', 'أمس'),
    ];
    final visible =
        items.where((i) => _filter == 'الكل' || i.$1 == _filter).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('الإشعارات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(spacing: 8, children: [
            for (final f in ['الكل', 'طلباتي', 'العروض'])
              ChoiceChip(
                  label: Text(f),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f)),
          ]),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            EmptyState(
                icon: PhosphorIcons.bell(),
                title: 'ما فيش إشعارات هنا',
                message: 'لما يوصلك جديد يبان هنا.')
          else
            for (final (_, text, atTime) in visible)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(PhosphorIcons.bell(PhosphorIconsStyle.duotone),
                      color: PandaColors.deep),
                  title: Text(text),
                  subtitle: Text('$atTime — بيانات معاينة'),
                  trailing: Icon(PhosphorIcons.caretLeft()),
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const OrdersScreen())),
                ),
              ),
        ],
      ),
    );
  }
}

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key, this.roleLabel = 'دعم PANDA'});
  final String roleLabel;
  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _controller = TextEditingController();
  final _messages = <(String, bool)>[
    ('أهلاً بيك، كيف نقدر نساعدك؟ الكلام داخل التطبيق بس.', false),
  ];
  static final _blocked = RegExp(
      r'(\+?218|0)?\s?9\d[\s-]?\d{3}[\s-]?\d{4}|https?://|www\.|واتساب|whatsapp',
      caseSensitive: false);
  void _send([String? preset]) {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    setState(() {
      if (_blocked.hasMatch(text)) {
        _messages.add(('[رسالة محجوبة]', true));
        _messages.add((
          'حجبنا الرسالة لأن فيها رقم أو رابط. الكلام والدفع داخل التطبيق يحمي طلبك.',
          false
        ));
      } else {
        _messages.add((text, true));
        _messages.add(('وصلت رسالتك، ونرد عليك هنا — بيانات معاينة', false));
      }
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    // TODO(codex): support tickets for customer/store/courier, linked
    // to order, escalation, number/link blocking.
    return Scaffold(
      appBar: AppBar(title: Text(widget.roleLabel), actions: [
        IconButton(
          tooltip: 'مكالمة داخل التطبيق',
          onPressed: () => openCall(context, widget.roleLabel),
          icon: Icon(PhosphorIcons.phone()),
        ),
      ]),
      body: Column(children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final t in ['وين وصلت؟', 'العنوان', 'عندي مشكلة في طلب'])
                ActionChip(label: Text(t), onPressed: () => _send(t)),
            ]),
            const SizedBox(height: 16),
            for (final (text, mine) in _messages)
              Align(
                alignment: mine
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(maxWidth: 300),
                  decoration: BoxDecoration(
                    color: mine ? PandaColors.ink : Colors.white,
                    borderRadius: BorderRadius.circular(PandaRadius.md),
                  ),
                  child: Text(text,
                      style: TextStyle(
                          color: mine ? Colors.white : PandaColors.ink)),
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(
                    hintText: 'اكتب رسالتك', border: OutlineInputBorder()),
                onSubmitted: (_) => _send(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'ابعت',
              onPressed: _send,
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
  String _query = '';
  final _filters = <String>{};
  bool _applied = false;
  List<Product> get _results => DemoData.products
      .where((p) =>
          p.price <= _maxPrice &&
          (_query.isEmpty || p.name.contains(_query)) &&
          (!_filters.contains('شحن مجاني') || p.freeShipping) &&
          (!_filters.contains('تقييم 4.5+') || p.rating >= 4.5))
      .toList();
  @override
  Widget build(BuildContext context) {
    // TODO(codex): server search/filters price/city/verified/rating/
    // prep time; image search + similar in v1, own model.
    return Scaffold(
      appBar: AppBar(title: const Text('بحث وفلاتر')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        TextField(
          onChanged: (v) => setState(() => _query = v.trim()),
          decoration: const InputDecoration(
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
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in [
            'طرابلس',
            'بنغازي',
            'متجر موثّق',
            'تقييم 4.5+',
            'تجهيز سريع',
            'شحن مجاني'
          ])
            FilterChip(
                label: Text(f),
                selected: _filters.contains(f),
                onSelected: (v) =>
                    setState(() => v ? _filters.add(f) : _filters.remove(f))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: OutlinedButton.icon(
            onPressed: () => imageSearchSheet(context),
            icon: Icon(PhosphorIcons.camera()),
            label: const Text('ابحث بالصورة'),
          )),
          const SizedBox(width: 10),
          TextButton(
              onPressed: () => setState(() {
                    _filters.clear();
                    _query = '';
                    _maxPrice = 500;
                    _applied = false;
                  }),
              child: const Text('امسح الفلاتر')),
        ]),
        const SizedBox(height: 16),
        HoldToConfirmButton(
          label: 'طبّق الفلاتر — اضغط مطولاً',
          onConfirmed: () => setState(() => _applied = true),
        ),
        if (_applied) ...[
          const SizedBox(height: 18),
          Text('النتائج (${_results.length}) — بيانات معاينة',
              style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (_results.isEmpty)
            const Text('ما لقينا شي مطابق — جرّب توسّع الفلاتر.')
          else
            productGrid(context, _results),
        ],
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
              onPressed: () =>
                  setState(() => _attempt = _attempt == 1 ? 2 : 1),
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
              choiceChips(
                  ['غيّرت رأيي', 'طلبت بالغلط', 'المنتج ما يناسبنيش', 'سبب ثاني'],
                  reason,
                  (v) => setSheet(() => reason = v)),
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
            const Text(
                'قبل تجهيز المتجر تقدر تلغي، وبعد الاستلام تفتح طلب '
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
              fontFamily: 'Cairo',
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
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: dark
          ? PandaColors.sky.withValues(alpha: 0.14)
          : PandaColors.softBlue,
      borderRadius: BorderRadius.circular(PandaRadius.pill),
      border: Border.all(
        color: dark
            ? PandaColors.sky.withValues(alpha: 0.45)
            : PandaColors.border,
      ),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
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

Widget _rAvatar(IconData icon, {bool present = true, double size = 50}) {
  return Stack(
    children: [
      Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: PandaColors.softBlue,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: size * 0.54, color: PandaColors.deep),
      ),
      PositionedDirectional(
        end: 1,
        bottom: 1,
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: present ? PandaColors.success : PandaColors.amber,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
      ),
    ],
  );
}

Widget _rGlow(double size, Color color) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}

/// Dark ink hero shell with sky glow (same language as the customer
/// account header and the categories VIP header).
Widget _rInkHero({required Widget child}) {
  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: PandaColors.ink,
      borderRadius: BorderRadius.circular(PandaRadius.lg),
      boxShadow: [
        BoxShadow(
          color: PandaColors.sky.withValues(alpha: 0.25),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(PandaRadius.lg),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -46,
            top: -58,
            child: _rGlow(176, PandaColors.sky.withValues(alpha: 0.34)),
          ),
          PositionedDirectional(
            start: -42,
            bottom: -84,
            child: _rGlow(156, PandaColors.deep.withValues(alpha: 0.5)),
          ),
          Padding(padding: const EdgeInsets.all(18), child: child),
        ],
      ),
    ),
  );
}

/// Avatar + name + status row inside an ink hero, badge at the end.
Widget _rHeroIdentity({
  required IconData icon,
  required String name,
  required String status,
  required String badge,
  bool present = true,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Stack(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: PandaColors.darkSurface2,
              shape: BoxShape.circle,
              border: Border.all(
                color: PandaColors.sky.withValues(alpha: 0.55),
                width: 1.5,
              ),
            ),
            child: Icon(icon, color: PandaColors.sky, size: 28),
          ),
          PositionedDirectional(
            end: 2,
            bottom: 2,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: present ? PandaColors.success : PandaColors.amber,
                shape: BoxShape.circle,
                border: Border.all(color: PandaColors.ink, width: 2),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(width: 13),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              status,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 8),
      _rBadge(badge, dark: true),
    ],
  );
}

/// Three equal stat tiles. Labels reserve two lines so nothing squeezes
/// or changes height between tiles. [dark] = inside an ink hero.
Widget _rStatsRow(List<(IconData, String, String)> stats,
    {bool dark = false}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < stats.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(child: _rStatTile(stats[i], dark: dark)),
      ],
    ],
  );
}

Widget _rStatTile((IconData, String, String) stat, {required bool dark}) {
  final (icon, value, label) = stat;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
    decoration: BoxDecoration(
      color: dark
          ? PandaColors.darkSurface2.withValues(alpha: 0.78)
          : PandaColors.surface,
      borderRadius: BorderRadius.circular(PandaRadius.md),
      border: dark
          ? Border.all(color: Colors.white.withValues(alpha: 0.09))
          : null,
      boxShadow: dark
          ? null
          : [
              BoxShadow(
                color: PandaColors.ink.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
    ),
    child: Column(
      children: [
        Icon(icon,
            size: 18, color: dark ? PandaColors.sky : PandaColors.deep),
        const SizedBox(height: 4),
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: priceStyle(
              size: 18, color: dark ? Colors.white : PandaColors.ink),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: 30,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              height: 1.3,
              color: dark ? Colors.white70 : PandaColors.mutedText,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Rounded progress bar with a label row above it (label + value never
/// share a squeezed line with anything else).
Widget _rProgressBar({
  required String label,
  required String valueLabel,
  required double fraction,
  required Color color,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: PandaColors.mutedText,
              ),
            ),
          ),
          Text(
            valueLabel,
            textDirection: TextDirection.ltr,
            style: priceStyle(size: 13, color: color),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Container(
        height: 8,
        width: double.infinity,
        decoration: BoxDecoration(
          color: PandaColors.softBlue,
          borderRadius: BorderRadius.circular(PandaRadius.pill),
        ),
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: fraction.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(PandaRadius.pill),
            ),
          ),
        ),
      ),
    ],
  );
}

/// One vertical step: numbered/check circle, connecting line, title and
/// detail at full width. [state]: 0 upcoming, 1 current, 2 done.
Widget _rStepRow({
  required int number,
  required int state,
  required String title,
  required String detail,
  required bool last,
}) {
  final done = state == 2;
  final current = state == 1;
  return IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: done
                    ? PandaColors.success
                    : current
                        ? PandaColors.ink
                        : PandaColors.softBlue,
                shape: BoxShape.circle,
                border: current
                    ? Border.all(color: PandaColors.sky, width: 2)
                    : null,
              ),
              child: done
                  ? Icon(
                      PhosphorIcons.check(PhosphorIconsStyle.fill),
                      size: 17,
                      color: Colors.white,
                    )
                  : Center(
                      child: Text(
                        '$number',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color:
                              current ? PandaColors.sky : PandaColors.deep,
                        ),
                      ),
                    ),
            ),
            if (!last)
              Expanded(
                child: Container(
                  width: 2,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: done ? PandaColors.success : PandaColors.border,
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 18, top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: state == 0
                            ? PandaColors.mutedText
                            : PandaColors.ink,
                      ),
                    ),
                    if (current) _rBadge('الخطوة الحالية'),
                    if (done)
                      _rBadge('تمت', color: PandaColors.success),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: PandaColors.mutedText,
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

Widget _rActionRow(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String subtitle,
  VoidCallback? onTap,
}) {
  return InkWell(
    borderRadius: BorderRadius.circular(PandaRadius.card),
    onTap: onTap ??
        () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => DemoListScreen(
                  title: title,
                  intro: '$subtitle — بيانات معاينة',
                  rows: [
                    (icon, title, subtitle),
                    (PhosphorIcons.checkCircle(), 'الحالة',
                        'كل شي تمام — بيانات معاينة'),
                  ],
                ))),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          _rIconTile(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: PandaColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: PandaColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(PhosphorIcons.caretLeft(),
              size: 18, color: PandaColors.mutedText),
        ],
      ),
    ),
  );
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

  /// Demo task flow: 0 not accepted, 1 accepted (go pick up),
  /// 2 picked up (go deliver), 3 delivered.
  int _taskStep = 0;
  bool _parcelPhoto = false;
  bool _proofPhoto = false;
  bool _failed = false;
  bool _followMe = false;
  bool _withdrawn = false;

  @override
  Widget build(BuildContext context) {
    // Courier NEVER sees customer screens (طلباتي/تتبع الزبون/تقييم
    // متجر/شكوى زبون). TODO(codex): courier RLS, assignment, custody
    // QR/photo, proof of delivery, earnings; location consent gate,
    // tracking stops on app close/offline/shift end.
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: _rInkHero(
            child: _rHeroIdentity(
              icon: PhosphorIcons.motorcycle(PhosphorIconsStyle.fill),
              name: 'يوسف — مندوب توصيل',
              status: _available
                  ? 'متاح لاستلام مهام · طرابلس · بيانات معاينة'
                  : 'مش متاح توا · طرابلس · بيانات معاينة',
              badge: 'تقييم 4.9',
              present: _available,
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _tab,
            children: [_tasks(), _route(), _messages(), _earnings()],
          ),
        ),
        _courierBar(),
      ],
    );
  }

  /// Glass capsule bar in the customer shell's language: ink lens,
  /// Fill icon + sky for the active tab, red unread badge on الرسائل.
  Widget _courierBar() {
    final tabs = <(String, IconData, IconData)>[
      (
        'مهامي',
        PhosphorIcons.clipboardText(),
        PhosphorIcons.clipboardText(PhosphorIconsStyle.fill),
      ),
      (
        'مساري',
        PhosphorIcons.mapTrifold(),
        PhosphorIcons.mapTrifold(PhosphorIconsStyle.fill),
      ),
      (
        'الرسائل',
        PhosphorIcons.chatCircle(),
        PhosphorIcons.chatCircle(PhosphorIconsStyle.fill),
      ),
      (
        'أرباحي',
        PhosphorIcons.wallet(),
        PhosphorIcons.wallet(PhosphorIconsStyle.fill),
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
                    onTap: () => setState(() => _tab = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      height: 56,
                      decoration: BoxDecoration(
                        color: _tab == i
                            ? PandaColors.ink
                            : Colors.transparent,
                        borderRadius:
                            BorderRadius.circular(PandaRadius.pill),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Badge(
                            isLabelVisible: i == 2,
                            label: const Text('2'),
                            backgroundColor: PandaColors.badgeRed,
                            child: Icon(
                              _tab == i ? tabs[i].$3 : tabs[i].$2,
                              size: 23,
                              color: _tab == i
                                  ? PandaColors.sky
                                  : PandaColors.mutedText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tabs[i].$1,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: _tab == i
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: _tab == i
                                  ? Colors.white
                                  : PandaColors.mutedText,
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

  // --- مهامي ---------------------------------------------------------------

  Widget _tasks() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        StaggeredEntrance(index: 0, child: _availabilityCard()),
        const SizedBox(height: 12),
        StaggeredEntrance(
          index: 1,
          child: _rStatsRow([
            (PhosphorIcons.clipboardText(), '7', 'مهام اليوم'),
            (PhosphorIcons.checkCircle(), '6', 'توصيلات مكتملة'),
            (
              PhosphorIcons.star(PhosphorIconsStyle.fill),
              '4.9',
              'تقييمك'
            ),
          ]),
        ),
        StaggeredEntrance(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rSectionTitle('مهمة جديدة قريبة منك', chip: 'بيانات معاينة'),
              _newTaskCard(),
            ],
          ),
        ),
        StaggeredEntrance(
          index: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rSectionTitle('المهمة الجارية'),
              _currentTaskCard(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        StaggeredEntrance(
          index: 4,
          child: _rSurface(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _rIconTile(PhosphorIcons.motorcycle(
                    PhosphorIconsStyle.duotone)),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ما فيش مندوب قريب؟',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: PandaColors.ink,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'المنصة تعرض الحالة بصدق للزبون بلا وعد بوقت — '
                        'تعيين المندوب عند الربط.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: PandaColors.mutedText,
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
    );
  }

  Widget _availabilityCard() {
    return _rSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rIconTile(
                _available
                    ? PhosphorIcons.motorcycle(PhosphorIconsStyle.fill)
                    : PhosphorIcons.motorcycle(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _available ? 'متاح لاستلام مهام' : 'مش متاح',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: PandaColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _consented
                          ? (_available
                              ? 'موقعك يتبع توا وقت المهمة النشطة بس'
                              : 'التتبع واقف — فعّل الإتاحة لما تكون جاهز')
                          : 'لازم توافق على الموقع قبل ما تكون متاح',
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: PandaColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: _available,
                onChanged: (v) {
                  if (v && !_consented) {
                    _consentSheet();
                  } else {
                    setState(() => _available = v);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: PandaColors.softBlue,
              borderRadius: BorderRadius.circular(PandaRadius.md),
            ),
            child: Row(
              children: [
                Icon(PhosphorIcons.lock(),
                    size: 17, color: PandaColors.deep),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _consented
                        ? 'الموافقة مفعّلة — تقدر تلغيها أي وقت من أرباحي'
                        : 'بلا موافقة على الموقع ما فيش مهام',
                    style: const TextStyle(
                      fontSize: 12,
                      color: PandaColors.mutedText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _newTaskCard() {
    final accepted = _taskStep >= 1;
    return _rSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rAvatar(
                  PhosphorIcons.storefront(PhosphorIconsStyle.fill)),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'استلام من متجر التقنية',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: PandaColors.ink,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'التوصيل لحي الأندلس — أجرك واضح قبل القبول',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: PandaColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _rBadge(accepted ? 'قبلتها' : 'جديدة',
                  color: accepted ? PandaColors.success : null),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _taskFact('أجرك', '15 د.ل')),
              const SizedBox(width: 8),
              Expanded(child: _taskFact('المسافة', '3.2 كم')),
              const SizedBox(width: 8),
              Expanded(child: _taskFact('الوقت المتوقع', '18 دقيقة')),
            ],
          ),
          const SizedBox(height: 14),
          _rStepRow(
            number: 1,
            state: accepted ? 2 : 1,
            title: 'الاستلام — متجر التقنية',
            detail: 'شارع الجمهورية · المتجر جهز وغلّف من مخزونه',
            last: false,
          ),
          _rStepRow(
            number: 2,
            state: _taskStep >= 2 ? 1 : 0,
            title: 'التسليم — حي الأندلس',
            detail: 'عنوان الزبون الكامل يبان بعد الاستلام بس',
            last: true,
          ),
          const SizedBox(height: 14),
          HoldToConfirmButton(
            label: accepted
                ? 'قبلت المهمة — كمّل من المهمة الجارية'
                : 'اقبل المهمة — اضغط مطولاً',
            onConfirmed: accepted
                ? null
                : () {
                    setState(() => _taskStep = 1);
                  },
          ),
        ],
      ),
    );
  }

  Widget _taskFact(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
        color: PandaColors.softBlue,
        borderRadius: BorderRadius.circular(PandaRadius.md),
      ),
      child: Column(
        children: [
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: priceStyle(size: 16),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 30,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                height: 1.3,
                color: PandaColors.mutedText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _currentTaskCard() {
    final step = _taskStep;
    return _rSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _rStepRow(
            number: 1,
            state: step >= 2 ? 2 : (step == 1 ? 1 : 0),
            title: 'استلام من المتجر بالصورة والرمز',
            detail: 'صوّر الطرد وأكد برمز الاستلام عند المتجر',
            last: false,
          ),
          _rStepRow(
            number: 2,
            state: step >= 3 ? 2 : (step == 2 ? 1 : 0),
            title: 'في الطريق للزبون',
            detail: 'المراسلة والمكالمة داخل التطبيق بعد الاستلام',
            last: false,
          ),
          _rStepRow(
            number: 3,
            state: step >= 3 ? 2 : 0,
            title: 'تسليم للزبون برمزه وصورة إثبات',
            detail: 'تعذّر التسليم؟ الطرد يرجع للمتجر نفسه',
            last: true,
          ),
          const SizedBox(height: 14),
          if (step >= 1 && step < 3) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(PandaRadius.md),
              child: Image.network(
                DemoData.products.first.imageUrl,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                semanticLabel: 'صورة الطرد',
                errorBuilder: (a, b, c) => Container(
                    height: 150,
                    color: PandaColors.softBlue,
                    child: Icon(PhosphorIcons.package(),
                        size: 52, color: PandaColors.deep)),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: PandaColors.ink,
                  borderRadius: BorderRadius.circular(PandaRadius.md)),
              child: Row(children: [
                Icon(PhosphorIcons.lock(), color: PandaColors.sky),
                const SizedBox(width: 8),
                const Expanded(
                    child: Text('رمز الاستلام من المتجر',
                        style: TextStyle(color: Colors.white))),
                Text('7315',
                    textDirection: TextDirection.ltr,
                    style: priceStyle(size: 22, color: PandaColors.sky)),
              ]),
            ),
            const SizedBox(height: 12),
          ],
          if (step == 0)
            const Text(
              'اقبل المهمة الجديدة فوق باش تبدأ خطوات الاستلام والتسليم.',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: PandaColors.mutedText,
              ),
            )
          else if (step == 1)
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final ok =
                      await attachPhotoSheet(context, 'صورة الطرد عند الاستلام');
                  if (ok) setState(() => _parcelPhoto = true);
                },
                icon: Icon(PhosphorIcons.camera()),
                label: Text(
                    _parcelPhoto ? 'صورة الطرد مرفقة' : 'صوّر الطرد'),
              ),
              const SizedBox(height: 10),
              HoldToConfirmButton(
                label: _parcelPhoto
                    ? 'أكد الاستلام بالرمز — اضغط مطولاً'
                    : 'صوّر الطرد قبل تأكيد الاستلام',
                onConfirmed: _parcelPhoto
                    ? () => setState(() => _taskStep = 2)
                    : null,
              ),
            ])
          else if (step == 2)
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (_failed)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: const Color(0xFFFDECEC),
                      borderRadius:
                          BorderRadius.circular(PandaRadius.md)),
                  child: const Text(
                      'تعذّر التسليم — رجّع الطرد لمتجر التقنية نفسه.'),
                )
              else ...[
                Row(children: [
                  Expanded(
                      child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => const SupportScreen(
                                roleLabel: 'الزبون — طلب #P-1057'))),
                    icon: Icon(PhosphorIcons.chatCircle()),
                    label: const Text('راسل الزبون'),
                  )),
                  const SizedBox(width: 10),
                  Expanded(
                      child: FilledButton.icon(
                    onPressed: () =>
                        openCall(context, 'الزبون — طلب #P-1057', 'زبونك'),
                    icon: Icon(PhosphorIcons.phone()),
                    label: const Text('اتصل بالزبون'),
                  )),
                ]),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await attachPhotoSheet(
                        context, 'صورة إثبات التسليم');
                    if (ok) setState(() => _proofPhoto = true);
                  },
                  icon: Icon(PhosphorIcons.camera()),
                  label: Text(_proofPhoto
                      ? 'صورة الإثبات مرفقة'
                      : 'صوّر إثبات التسليم'),
                ),
                const SizedBox(height: 10),
                HoldToConfirmButton(
                  label: _proofPhoto
                      ? 'أكد التسليم برمز الزبون — اضغط مطولاً'
                      : 'صوّر الإثبات قبل تأكيد التسليم',
                  onConfirmed: _proofPhoto
                      ? () => setState(() => _taskStep = 3)
                      : null,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => deliveryFailureSheet(context,
                        onConfirmed: () =>
                            setState(() => _failed = true)),
                    icon: Icon(PhosphorIcons.warning()),
                    label: const Text('تعذّر التسليم'),
                  ),
                ),
              ],
            ])
          else
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: PandaColors.softBlue,
                borderRadius: BorderRadius.circular(PandaRadius.md),
              ),
              child: Row(
                children: [
                  Icon(
                    PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                    size: 22,
                    color: PandaColors.success,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'تم التسليم — أجرك انضاف لأرباحك. بيانات معاينة',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: PandaColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // --- مساري ---------------------------------------------------------------

  Widget _route() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rSectionTitle('مسارك توا', chip: 'بيانات معاينة'),
              const PandaMap(height: 320),
            ],
          ),
        ),
        const SizedBox(height: 12),
        StaggeredEntrance(
          index: 1,
          child: _rStatsRow([
            (PhosphorIcons.mapPin(), '2.1 كم', 'المسافة المتبقية'),
            (PhosphorIcons.motorcycle(), '12 دقيقة', 'الوصول المتوقع'),
            (PhosphorIcons.package(), '2', 'محطات في المسار'),
          ]),
        ),
        StaggeredEntrance(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rSectionTitle('محطات المسار'),
              _rSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _rStepRow(
                      number: 1,
                      state: _taskStep >= 2 ? 2 : 1,
                      title: 'للمتجر — متجر التقنية',
                      detail: 'شارع الجمهورية · استلام الطرد بالرمز والصورة',
                      last: false,
                    ),
                    _rStepRow(
                      number: 2,
                      state: _taskStep >= 3
                          ? 2
                          : (_taskStep == 2 ? 1 : 0),
                      title: 'للزبون — حي الأندلس',
                      detail: _taskStep >= 2
                          ? 'العنوان الكامل ظاهر توا بعد الاستلام'
                          : 'المنطقة بس — العنوان الكامل بعد الاستلام',
                      last: true,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'هذا مسارك أنت: للمتجر وبعدها للزبون.',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: PandaColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          setState(() => _followMe = !_followMe),
                      icon: Icon(PhosphorIcons.crosshair()),
                      label: Text(
                          _followMe ? 'المتابعة شغالة' : 'متابعة موقعي'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          setState(() => _followMe = true),
                      icon: Icon(PhosphorIcons.arrowCounterClockwise()),
                      label: const Text('إعادة التمركز'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- الرسائل -------------------------------------------------------------

  Widget _messages() {
    final chats = <(IconData, String, String, String, int, bool)>[
      (
        PhosphorIcons.userCircle(PhosphorIconsStyle.fill),
        'الزبون — طلب #P-1057',
        'تمام، أنا قريب من الباب',
        'قبل 5 دقائق',
        2,
        true,
      ),
      (
        PhosphorIcons.storefront(PhosphorIconsStyle.fill),
        'متجر التقنية',
        'الطلب جاهز ومغلّف، تعال استلمه',
        'قبل 12 دقيقة',
        0,
        true,
      ),
      (
        PhosphorIcons.headset(PhosphorIconsStyle.fill),
        'دعم PANDA',
        'مساعدة المندوب — بيانات معاينة',
        'أمس',
        0,
        false,
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rSectionTitle('الرسائل', chip: 'بيانات معاينة'),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: PandaColors.softBlue,
                  borderRadius: BorderRadius.circular(PandaRadius.md),
                ),
                child: Row(
                  children: [
                    Icon(PhosphorIcons.lock(),
                        size: 18, color: PandaColors.deep),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'التواصل مع الزبون يتاح بعد استلامك الطلبية من '
                        'المتجر، والكلام داخل التطبيق بس.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: PandaColors.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _rSurface(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < chats.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      _chatRow(chats[i]),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chatRow(
      (IconData, String, String, String, int, bool) chat) {
    final (icon, name, preview, time, unread, present) = chat;
    return InkWell(
      borderRadius: BorderRadius.circular(PandaRadius.card),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SupportScreen(roleLabel: name),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _rAvatar(icon, present: present, size: 52),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: PandaColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 11,
                          color: PandaColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: unread > 0
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: unread > 0
                                ? PandaColors.ink
                                : PandaColors.mutedText,
                          ),
                        ),
                      ),
                      if (unread > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: PandaColors.badgeRed,
                            borderRadius:
                                BorderRadius.circular(PandaRadius.pill),
                          ),
                          child: Text(
                            '$unread',
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- أرباحي --------------------------------------------------------------

  Widget _earnings() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        StaggeredEntrance(index: 0, child: _balanceHero()),
        StaggeredEntrance(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rSectionTitle('خصوصية موقعي'),
              _rSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _rIconTile(
                            PhosphorIcons.shieldCheck(
                                PhosphorIconsStyle.duotone)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment:
                                    WrapCrossAlignment.center,
                                children: [
                                  const Text(
                                    'موافقة تتبع الموقع',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: PandaColors.ink,
                                    ),
                                  ),
                                  _rBadge(
                                    _consented ? 'مفعّلة' : 'مش مفعّلة',
                                    color: _consented
                                        ? PandaColors.success
                                        : PandaColors.amber,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _consented
                                    ? 'التتبع وقت المهمة النشطة بس، ويوقف '
                                        'لو سكرت التطبيق نهائياً أو طلعت '
                                        'غير متصل.'
                                    : 'الموافقة مش مفعّلة — بلا موافقة '
                                        'ما تقدرش تكون متاح للمهام.',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  height: 1.45,
                                  color: PandaColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: _consented
                          ? OutlinedButton(
                              onPressed: () => setState(() {
                                _consented = false;
                                _available = false;
                              }),
                              child: const Text('إلغاء الموافقة'),
                            )
                          : FilledButton(
                              onPressed: _consentSheet,
                              child: const Text('تفعيل الموافقة'),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        StaggeredEntrance(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rSectionTitle('حسابي'),
              _rSurface(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _rActionRow(
                      context,
                      icon: PhosphorIcons.motorcycle(),
                      title: 'مركبتي وأوراقي',
                      subtitle: 'دراجة نارية · الأوراق مكتملة — بيانات معاينة',
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _rActionRow(
                      context,
                      icon: PhosphorIcons.star(),
                      title: 'تقييمي وتوصيلاتي',
                      subtitle: 'تقييمك 4.9 · 34 توصيلة هذا الأسبوع',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              HoldToConfirmButton(
                label: 'تسجيل الخروج — اضغط مطولاً',
                icon: PhosphorIcons.user(),
                onConfirmed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const OtpLoginScreen())),
              ),
              const SizedBox(height: 10),
              HoldToConfirmButton(
                label: 'حذف الحساب — اضغط مطولاً 3 ثوانٍ',
                icon: PhosphorIcons.trash(),
                backgroundColor: PandaColors.badgeRed,
                holdDuration: const Duration(milliseconds: 3000),
                onConfirmed: () => openSuccess(context, 'حذف الحساب',
                    'في النسخة الحقيقية ينحذف حسابك نهائياً هنا. المعاينة ما حذفت شي.'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _balanceHero() {
    return _rInkHero(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'رصيد أرباحك اليوم',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
              ),
              _rBadge('بيانات معاينة', dark: true),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '86 د.ل',
            style: priceStyle(size: 36, color: Colors.white),
          ),
          const SizedBox(height: 4),
          const Text(
            '6 توصيلات مكتملة اليوم · أجرك أنت بس اللي يبان هنا',
            style: TextStyle(fontSize: 12.5, color: Colors.white70),
          ),
          const SizedBox(height: 16),
          _rStatsRow(
            [
              (PhosphorIcons.wallet(), '412 د.ل', 'أرباح الأسبوع'),
              (PhosphorIcons.checkCircle(), '34', 'توصيلات الأسبوع'),
              (
                PhosphorIcons.star(PhosphorIconsStyle.fill),
                '4.9',
                'تقييمك'
              ),
            ],
            dark: true,
          ),
          const SizedBox(height: 14),
          HoldToConfirmButton(
            label: _withdrawn
                ? 'انبعت طلب السحب — بيانات معاينة'
                : 'طلب سحب الأرباح — اضغط مطولاً',
            icon: PhosphorIcons.coins(),
            backgroundColor: PandaColors.sky,
            foregroundColor: PandaColors.ink,
            fillColor: PandaColors.deep,
            onConfirmed: _withdrawn
                ? null
                : () => setState(() => _withdrawn = true),
          ),
        ],
      ),
    );
  }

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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _rIconTile(PhosphorIcons.mapPin(
                      PhosphorIconsStyle.duotone)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'موافقة على تتبع موقعك',
                      style: Theme.of(sheet).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'ليش؟ باش الزبون يتبع توصيل طلبه. إمتى؟ وانت متاح '
                'وفي مهمة جارية بس. من يشوفه؟ زبون الطلب وقت '
                'التوصيل والمنصة. لو سكرت التطبيق نهائياً أو طلعت '
                'غير متصل يوقف التتبع فوراً، وتقدر تلغي الموافقة '
                'أي وقت من أرباحي.',
                style: TextStyle(height: 1.55),
              ),
              const SizedBox(height: 16),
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
// Admin: store approval with documents + chat, per-store performance
// ---------------------------------------------------------------------------

class AdminApprovalSection extends StatelessWidget {
  const AdminApprovalSection({super.key});
  @override
  Widget build(BuildContext context) {
    // TODO(codex): verification documents in private storage, approve
    // blocked while a document is missing, admin-store chat, suspend,
    // complaints, abusive-review moderation, per-store performance.
    const stores = <(String, String, String, int, String?)>[
      ('متجر الواحة', 'طرابلس', 'أحمد الواحة', 4, null),
      ('مكتبة المدينة', 'مصراتة', 'سارة المدينة', 3, 'إثبات مكان العمل'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rSectionTitle('متاجر بانتظار الاعتماد', chip: 'متجرين'),
        for (var i = 0; i < stores.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _approvalCard(context, stores[i]),
        ],
        _rSectionTitle('أداء المتاجر', chip: 'بيانات معاينة'),
        _performanceCard(),
        _rSectionTitle('إدارة المتاجر'),
        _rSurface(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _rActionRow(
                context,
                icon: PhosphorIcons.pauseCircle(),
                title: 'إيقاف متجر',
                subtitle: 'إيقاف مؤقت أو نهائي بسبب واضح — بالضغط المطول',
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const SuspendStoreScreen())),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _rActionRow(
                context,
                icon: PhosphorIcons.flag(),
                title: 'اعتدال التقييمات المسيئة',
                subtitle: 'مراجعة التقييمات المبلّغ عنها وقرارها',
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => DemoListScreen(
                              title: 'التقييمات المبلّغ عنها',
                              intro: 'راجع وقرر لكل تقييم — بيانات معاينة',
                              rows: [
                                (PhosphorIcons.flag(), 'تقييم مبلّغ عنه',
                                    'تعليق مسيء على متجر التقنية'),
                                (PhosphorIcons.star(), 'تقييم مبلّغ عنه',
                                    'نجمة وحدة بلا تعليق'),
                              ],
                            ))),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Approval card: store identity full width, document progress bar,
  /// then review + chat buttons side by side below — nothing squeezes.
  Widget _approvalCard(
    BuildContext context,
    (String, String, String, int, String?) store,
  ) {
    final (name, city, owner, docsDone, missing) = store;
    final complete = docsDone >= 4;
    return _rSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rAvatar(PhosphorIcons.storefront(PhosphorIconsStyle.fill),
                  present: complete),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: PandaColors.ink,
                          ),
                        ),
                        _rBadge(
                          complete ? 'جاهز للاعتماد' : 'ناقص ورقة',
                          color: complete
                              ? PandaColors.success
                              : PandaColors.amber,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$city · صاحب المتجر: $owner',
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: PandaColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _rProgressBar(
            label: complete
                ? 'الأوراق مكتملة'
                : 'الأوراق — ناقص $missing',
            valueLabel: '$docsDone/4',
            fraction: docsDone / 4,
            color: complete ? PandaColors.success : PandaColors.amber,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => _StoreReviewScreen(
                        name: name,
                        city: city,
                        owner: owner,
                        complete: complete,
                      ),
                    ),
                  ),
                  child: const Text('راجع الملف'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          SupportScreen(roleLabel: 'محادثة $name'),
                    ),
                  ),
                  icon: Icon(PhosphorIcons.chatCircle(), size: 19),
                  label: const Text('راسل المتجر'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _performanceCard() {
    const stores = <(String, String, double, double, double)>[
      ('متجر التقنية', '4.8 · 5400 طلب مكتمل', 0.96, 0.92, 0.94),
      ('ليبيا ستور', '4.7 · 3100 طلب مكتمل', 0.93, 0.85, 0.90),
    ];
    return _rSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < stores.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: 18),
              const Divider(height: 1),
              const SizedBox(height: 18),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _rAvatar(
                    PhosphorIcons.storefront(PhosphorIconsStyle.fill)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stores[i].$1,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: PandaColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            PhosphorIcons.star(PhosphorIconsStyle.fill),
                            size: 14,
                            color: PandaColors.amber,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              stores[i].$2,
                              style: const TextStyle(
                                fontSize: 12,
                                color: PandaColors.mutedText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _rProgressBar(
              label: 'تسليم في الوقت',
              valueLabel: '${(stores[i].$3 * 100).round()}%',
              fraction: stores[i].$3,
              color: PandaColors.success,
            ),
            const SizedBox(height: 12),
            _rProgressBar(
              label: 'سرعة الرد على الزبائن',
              valueLabel: '${(stores[i].$4 * 100).round()}%',
              fraction: stores[i].$4,
              color: PandaColors.deep,
            ),
            const SizedBox(height: 12),
            _rProgressBar(
              label: 'رضا الزبائن',
              valueLabel: '${(stores[i].$5 * 100).round()}%',
              fraction: stores[i].$5,
              color: PandaColors.sky,
            ),
          ],
        ],
      ),
    );
  }
}

class _StoreReviewScreen extends StatelessWidget {
  const _StoreReviewScreen({
    required this.name,
    required this.city,
    required this.owner,
    required this.complete,
  });
  final String name;
  final String city;
  final String owner;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    const docs = [
      'هوية صاحب المتجر',
      'سجل / رخصة نشاط',
      'إثبات مكان العمل والمخزن الخاص',
      'حساب دفع',
    ];
    final docsDone = complete ? 4 : 3;
    return Scaffold(
      backgroundColor: PandaColors.background,
      appBar: AppBar(
        backgroundColor: PandaColors.ink,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ملف $name',
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const Text(
              'مراجعة قبل الاعتماد — بيانات معاينة',
              style: TextStyle(fontSize: 11, color: PandaColors.sky),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
        children: [
          StaggeredEntrance(
            index: 0,
            child: _rInkHero(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _rHeroIdentity(
                    icon: PhosphorIcons.storefront(
                        PhosphorIconsStyle.fill),
                    name: name,
                    status: '$city · صاحب المتجر: $owner',
                    badge: complete ? 'جاهز للاعتماد' : 'ناقص ورقة',
                    present: complete,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:
                          PandaColors.darkSurface2.withValues(alpha: 0.78),
                      borderRadius:
                          BorderRadius.circular(PandaRadius.md),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.09)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'أوراق التوثيق',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                            Text(
                              '$docsDone/4',
                              textDirection: TextDirection.ltr,
                              style: priceStyle(
                                size: 15,
                                color: complete
                                    ? PandaColors.sky
                                    : PandaColors.amber,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 8,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius:
                                BorderRadius.circular(PandaRadius.pill),
                          ),
                          child: FractionallySizedBox(
                            alignment:
                                AlignmentDirectional.centerStart,
                            widthFactor: docsDone / 4,
                            child: Container(
                              decoration: BoxDecoration(
                                color: complete
                                    ? PandaColors.success
                                    : PandaColors.amber,
                                borderRadius: BorderRadius.circular(
                                    PandaRadius.pill),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          complete
                              ? 'الأوراق الأربعة مكتملة — تقدر تعتمد المتجر'
                              : 'ناقص إثبات مكان العمل — الاعتماد مقفل '
                                  'لين تكمل الورقة',
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.45,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          StaggeredEntrance(
            index: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _rSectionTitle('الأوراق الأربعة'),
                _rSurface(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < docs.length; i++) ...[
                        if (i > 0)
                          const Divider(
                              height: 1, indent: 16, endIndent: 16),
                        _docRow(context, docs[i],
                            missing: !complete && i == 2),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          StaggeredEntrance(
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _rSectionTitle('بيانات المتجر'),
                _rSurface(
                  child: Column(
                    children: [
                      _infoRow('صاحب المتجر', owner),
                      const Divider(height: 22),
                      _infoRow('المدينة', city),
                      const Divider(height: 22),
                      _infoRow('منتجات جاهزة للعرض', '24 منتج'),
                      const Divider(height: 22),
                      _infoRow('المخزن', 'عند المتجر نفسه'),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          SupportScreen(roleLabel: 'محادثة $name'),
                    )),
                    icon: Icon(PhosphorIcons.chatCircle()),
                    label: const Text('راسل المتجر'),
                  ),
                ),
              ],
            ),
          ),
          StaggeredEntrance(
            index: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _rSectionTitle('قرار الاعتماد'),
                if (!complete) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: PandaColors.softBlue,
                      borderRadius:
                          BorderRadius.circular(PandaRadius.md),
                    ),
                    child: Row(
                      children: [
                        Icon(PhosphorIcons.lock(),
                            size: 18, color: PandaColors.deep),
                        const SizedBox(width: 9),
                        const Expanded(
                          child: Text(
                            'الاعتماد مقفل: في ورقة ناقصة. اطلب '
                            'استكمالها من المتجر قبل الاعتماد.',
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.45,
                              color: PandaColors.mutedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                HoldToConfirmButton(
                  label: complete
                      ? 'اعتماد المتجر — اضغط مطولاً'
                      : 'الاعتماد مقفل: في ورقة ناقصة',
                  icon: PhosphorIcons.shieldCheck(),
                  onConfirmed: complete
                      ? () {
                          Navigator.of(context).pop();
                          openSuccess(context, 'تم اعتماد $name',
                              'المتجر يقدر يبيع توا على المنصة.');
                        }
                      : null,
                ),
                const SizedBox(height: 10),
                HoldToConfirmButton(
                  label: 'طلب استكمال الأوراق — اضغط مطولاً',
                  icon: PhosphorIcons.clipboardText(),
                  backgroundColor: PandaColors.deep,
                  onConfirmed: () {
                    Navigator.of(context).pop();
                    openSuccess(context, 'انبعت طلب الاستكمال',
                        'المتجر يوصله شن ناقصه بالضبط.');
                  },
                ),
                const SizedBox(height: 10),
                HoldToConfirmButton(
                  label: 'رفض المتجر — اضغط مطولاً',
                  icon: PhosphorIcons.x(),
                  backgroundColor: PandaColors.badgeRed,
                  onConfirmed: () {
                    Navigator.of(context).pop();
                    openSuccess(context, 'انرفض $name',
                        'وصل المتجر سبب الرفض.');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _docRow(BuildContext context, String title,
      {required bool missing}) {
    return InkWell(
      borderRadius: BorderRadius.circular(PandaRadius.card),
      onTap: missing
          ? () => demoSheet(
              context,
              Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sheetTitle(context, title,
                        'الورقة ناقصة — اطلب استكمالها من المتجر قبل الاعتماد'),
                    HoldToConfirmButton(
                      label: 'اطلب الورقة — اضغط مطولاً',
                      onConfirmed: () =>
                          Navigator.of(context).pop(),
                    ),
                  ]))
          : () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => DocumentViewerScreen(
                  storeName: name, docTitle: title))),
      child: Container(
        color: missing
            ? PandaColors.amber.withValues(alpha: 0.08)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: missing
                    ? PandaColors.amber.withValues(alpha: 0.16)
                    : PandaColors.softBlue,
                shape: BoxShape.circle,
              ),
              child: Icon(
                missing
                    ? PhosphorIcons.warning(PhosphorIconsStyle.fill)
                    : PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                size: 23,
                color: missing ? PandaColors.amber : PandaColors.success,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: PandaColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    missing
                        ? 'ناقص — بانتظار المتجر يرفعه'
                        : 'مكتمل — اضغط للعرض، والبيانات الحساسة مقنّعة',
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: PandaColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            _rBadge(
              missing ? 'ناقص' : 'مكتمل',
              color: missing ? PandaColors.amber : PandaColors.success,
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: PandaColors.mutedText,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: PandaColors.ink,
            ),
          ),
        ),
      ],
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
          initialName: index == null ? null : _products[index]['name'] as String,
          initialPrice:
              index == null ? null : _products[index]['price'] as double,
          initialStock:
              index == null ? null : _products[index]['stock'] as int,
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
        HoldToConfirmButton(
          label: 'ضيف منتج جديد — اضغط مطولاً',
          icon: PhosphorIcons.plus(),
          onConfirmed: () => _addOrEdit(),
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
            fontSize: 12.5,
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
                        fontFamily: 'Cairo',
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
                  maxLines: 1,
                  softWrap: false,
                  style: priceStyle(size: 17)),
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
                                  onPressed: () =>
                                      Navigator.of(context).pop(),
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
          HoldToConfirmButton(
            label: 'حذف المنتج — اضغط مطولاً',
            icon: PhosphorIcons.trash(),
            height: 48,
            backgroundColor: PandaColors.badgeRed,
            onConfirmed: () => setState(() => _products.removeAt(index)),
          ),
        ],
      ),
    );
  }
}
