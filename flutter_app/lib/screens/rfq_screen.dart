import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'gaps.dart';

/// Reverse market (RFQ): customer posts a need (photo/city/deadline/
/// quantity/budget form), verified stores send offers, customer
/// compares, negotiates, and chooses — every confirmation by hold.
/// TODO(codex): rfq_requests / rfq_targets / rfq_offers; chosen offer
/// converts to quotes → payment_requests (db plan).
class RfqScreen extends StatefulWidget {
  const RfqScreen({super.key});
  @override
  State<RfqScreen> createState() => _RfqScreenState();
}

class _Offer {
  const _Offer(this.store, this.price, this.days, this.rating, this.rated);
  final String store;
  final double price;
  final int days;
  final double rating;
  final bool rated;
}

class _RfqScreenState extends State<RfqScreen> {
  final _need = TextEditingController();
  final _quantity = TextEditingController();
  final _budget = TextEditingController();
  bool _photo = false;
  String? _city;
  String? _deadline;
  bool _published = false;
  bool _saved = false;
  String? _error;
  int _sort = 0;
  final _negotiated = <String>{};

  static const _offers = [
    _Offer('متجر التقنية', 420, 3, 4.8, true),
    _Offer('ليبيا ستور', 455, 2, 4.7, true),
    _Offer('بيت النور', 399, 5, 0, false),
  ];

  List<_Offer> get _sortedOffers {
    final list = [..._offers];
    switch (_sort) {
      case 0:
        list.sort((a, b) => a.price.compareTo(b.price));
      case 1:
        list.sort((a, b) => a.days.compareTo(b.days));
      case 2:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  @override
  void dispose() {
    _need.dispose();
    _quantity.dispose();
    _budget.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('السوق العكسي')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('شن تحتاج؟',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _need,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'مثال: نبي 50 لوحة ألمنيوم 30×40 بشعار محلي...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                        child: TextField(
                      controller: _quantity,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'الكمية', border: OutlineInputBorder()),
                    )),
                    const SizedBox(width: 10),
                    Expanded(
                        child: TextField(
                      controller: _budget,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'الميزانية (د.ل)',
                          border: OutlineInputBorder()),
                    )),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await attachPhotoSheet(
                              context, 'صورة توضح حاجتك');
                          if (ok) setState(() => _photo = true);
                        },
                        icon: Icon(PhosphorIcons.camera()),
                        label: Text(_photo ? 'الصورة مرفقة' : 'صورة'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final v = await pickSheet(context, 'مدينة التوصيل',
                              ['طرابلس', 'بنغازي', 'مصراتة', 'الزاوية', 'سبها']);
                          if (v != null) setState(() => _city = v);
                        },
                        icon: Icon(PhosphorIcons.mapPin()),
                        label: Text(_city ?? 'المدينة'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final v = await pickSheet(context, 'المهلة',
                              ['اليوم', 'غدوة', 'خلال 3 أيام', 'خلال أسبوع']);
                          if (v != null) setState(() => _deadline = v);
                        },
                        icon: Icon(PhosphorIcons.calendarCheck()),
                        label: Text(_deadline ?? 'المهلة'),
                      ),
                      FilterChip(
                        avatar: Icon(PhosphorIcons.heart(), size: 16),
                        label: Text(_saved ? 'طلبك محفوظ' : 'احفظ الطلب'),
                        selected: _saved,
                        onSelected: (v) => setState(() => _saved = v),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!,
                        style:
                            const TextStyle(color: PandaColors.badgeRed)),
                  ],
                  const SizedBox(height: 14),
                  if (_published)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: PandaColors.softBlue,
                          borderRadius:
                              BorderRadius.circular(PandaRadius.md)),
                      child: const Text(
                          'اننشر طلبك للمتاجر الموثقة — العروض تحت. بيانات معاينة',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    )
                  else
                    HoldToConfirmButton(
                      label: 'ابعت للمتاجر الموثّقة — اضغط مطولاً',
                      icon: PhosphorIcons.paperPlaneRight(),
                      // TODO(codex): rfq_requests + matching + spam limits.
                      onConfirmed: () {
                        if (_need.text.trim().isEmpty ||
                            _city == null ||
                            _deadline == null) {
                          setState(() => _error =
                              'اكتب حاجتك واختر المدينة والمهلة قبل النشر');
                          return;
                        }
                        setState(() {
                          _published = true;
                          _error = null;
                        });
                      },
                    ),
                ],
              ),
            ),
          ),
          const SectionHeader(title: 'عروض وصلاتك'),
          Wrap(spacing: 8, children: [
            for (final (i, label) in ['الأرخص', 'الأسرع تجهيزاً', 'الأعلى تقييماً']
                .indexed)
              ChoiceChip(
                  label: Text(label),
                  selected: _sort == i,
                  onSelected: (_) => setState(() => _sort = i)),
          ]),
          const SizedBox(height: 12),
          for (final offer in _sortedOffers) _offerCard(context, offer),
        ],
      ),
    );
  }

  Widget _offerCard(BuildContext context, _Offer offer) {
    final cheapest = offer.price ==
        _offers.map((o) => o.price).reduce((a, b) => a < b ? a : b);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(offer.store,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16)),
                ),
                if (cheapest) const Chip(label: Text('الأرخص')),
                const SizedBox(width: 6),
                const VerifiedBadge(compact: true),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              offer.rated
                  ? 'تقييم ${offer.rating} · التجهيز ${offer.days} أيام'
                  : 'متجر جديد · التجهيز ${offer.days} أيام',
            ),
            if (_negotiated.contains(offer.store))
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Chip(label: Text('بعتّ عرضك المضاد — بانتظار الرد')),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text('${offer.price.toStringAsFixed(0)} د.ل',
                    maxLines: 1,
                    softWrap: false,
                    style: priceStyle(size: 22)),
                const Spacer(),
                OutlinedButton(
                  onPressed: () => _negotiateSheet(context, offer),
                  child: const Text('فاوض'),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 150,
                  child: HoldToConfirmButton(
                    label: 'اختر العرض',
                    height: 44,
                    // TODO(codex): chosen offer -> quotes -> payment_requests.
                    onConfirmed: () => _quoteScreen(context, offer),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _negotiateSheet(BuildContext context, _Offer offer) {
    final counter = TextEditingController();
    final message = TextEditingController();
    var sent = false;
    String? error;
    return demoSheet(
      context,
      StatefulBuilder(builder: (sheet, setSheet) {
        if (sent) {
          return Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                size: 52, color: PandaColors.success),
            const SizedBox(height: 12),
            sheetTitle(sheet, 'وصل عرضك المضاد لـ${offer.store}',
                'الكلام داخل التطبيق بس — بيانات معاينة'),
            SizedBox(
                width: double.infinity,
                child: FilledButton(
                    onPressed: () => Navigator.of(sheet).pop(),
                    child: const Text('تمام'))),
          ]);
        }
        return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sheetTitle(sheet, 'فاوض ${offer.store}',
                  'عرضهم ${offer.price.toStringAsFixed(0)} د.ل · التجهيز ${offer.days} أيام'),
              demoField(counter, 'السعر اللي تقترحه (د.ل)',
                  keyboard: TextInputType.number, error: error),
              demoField(message, 'رسالتك للمتجر', maxLines: 2),
              HoldToConfirmButton(
                label: 'ابعت العرض المضاد — اضغط مطولاً',
                icon: PhosphorIcons.paperPlaneRight(),
                onConfirmed: () {
                  final v = double.tryParse(counter.text.trim());
                  if (v == null || v <= 0) {
                    setSheet(() => error = 'اكتب سعر صحيح');
                    return;
                  }
                  setState(() => _negotiated.add(offer.store));
                  setSheet(() => sent = true);
                },
              ),
            ]);
      }),
    );
  }

  void _quoteScreen(BuildContext context, _Offer offer) {
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('عرض السعر')),
              body: ListView(padding: const EdgeInsets.all(16), children: [
                Card(
                    child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('عرض ${offer.store}',
                            style:
                                Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text(
                            'التجهيز ${offer.days} أيام عند المتجر، والمندوب يستلم منه طول.'),
                        const SizedBox(height: 12),
                        Row(children: [
                          const Expanded(child: Text('المجموع')),
                          Text('${offer.price.toStringAsFixed(0)} د.ل',
                              style: priceStyle(size: 22)),
                        ]),
                        const SizedBox(height: 6),
                        const Text('بيانات معاينة — الدفع داخل التطبيق بس'),
                      ]),
                )),
                const SizedBox(height: 16),
                HoldToConfirmButton(
                  label: 'اقبل العرض وادفع — اضغط مطولاً',
                  icon: PhosphorIcons.lock(),
                  onConfirmed: () => openSuccess(
                      context,
                      'تم قبول العرض',
                      '${offer.store} يجهز طلبك ويغلفه عنده، والمندوب يستلمه منه.',
                      actionLabel: 'شوف الفاتورة',
                      onAction: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => InvoiceScreen(
                                  orderId: '#RFQ-77',
                                  store: offer.store,
                                  lines: [
                                    ('طلب السوق العكسي', 1, offer.price)
                                  ],
                                  delivery: 0)))),
                ),
              ]),
            )));
  }
}
