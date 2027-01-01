import 'package:flutter/material.dart';
import '../l10n.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import '../widgets/panda_map.dart';
import 'final_pages.dart';
import 'gaps.dart';

/// Orders + tracking, matching the approved ATLAS preview 100% element
/// by element: orders list with state filters, then the customer-only
/// tracking page — real OpenStreetMap Tripoli map + route, courier
/// contact unlocked only after confirm + pay + pickup, location
/// privacy (stale state, never fake movement), kraft packaging strip
/// with the أطـــلـــس logo, delivery code shown to the customer only.
/// No platform warehouses: the store prepares from its own stock and
/// the courier picks up from the store straight to the customer.
/// TODO(codex): orders + custody_events + live courier GPS with
/// consent; demo data labelled preview.
Product get reorderProduct => DemoData.products.first;

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _filter = tr('الكل');

  @override
  Widget build(BuildContext context) {
    final orders = <(String, String, String, String, VoidCallback)>[
      (
        'جارية',
        'طلب #A-1042 — سماعات + حقيبة من متجرين',
        'جولة مجمّعة · أنت الوقفة الجاية · كاش 584 د.ل · رمز 4821',
        tr('تتبع'),
        () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const TrackingScreen())),
      ),
      (
        'اكتملت',
        'طلب #P-0987 — متجر النور للإلكترونيات',
        'اكتمل طلبك · قيّم المتجر واكتب تعليقك عليه',
        tr('قيّم المتجر'),
        () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RateStoreScreen())),
      ),
      (
        tr('استرجاع'),
        'طلب #P-0910 — سوق المدينة',
        'اكتمل · عندك مشكلة؟ افتح شكوى',
        'شكوى',
        () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ComplaintScreen())),
      ),
    ];
    final visible =
        orders.where((o) => _filter == tr('الكل') || o.$1 == _filter).toList();
    var i = 0;
    Widget stagger(Widget child) => StaggeredEntrance(index: i++, child: child);
    return Scaffold(
      appBar: AppBar(title: Text(tr('طلباتي'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          stagger(const Text('كل طلبية بفاتورتها وحالتها، خطوة بخطوة.',
              style: TextStyle(color: PandaColors.grey500, fontSize: 13.5))),
          const SizedBox(height: 14),
          stagger(Wrap(spacing: 8, children: [
            for (final f in [tr('الكل'), 'جارية', 'اكتملت', tr('استرجاع')])
              ChoiceChip(
                label: Text(f),
                selected: _filter == f,
                selectedColor: PandaColors.ink,
                labelStyle: TextStyle(
                    color: _filter == f ? Colors.white : PandaColors.ink,
                    fontWeight: FontWeight.w700),
                onSelected: (_) => setState(() => _filter = f),
              ),
          ])),
          const SizedBox(height: 14),
          if (visible.isEmpty)
            stagger(const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('ما فيش طلبات في الحالة هذي توا.')),
            ))
          else
            for (final o in visible)
              stagger(Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(
                      PhosphorIcons.package(PhosphorIconsStyle.duotone),
                      color: PandaColors.deep,
                      size: 30),
                  title: Text(o.$2,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(o.$3),
                  trailing: FilledButton(onPressed: o.$5, child: Text(o.$4)),
                ),
              )),
          const SizedBox(height: 6),
          stagger(Card(
            child: Column(children: [
              ListTile(
                leading: Icon(PhosphorIcons.arrowCounterClockwise(),
                    color: PandaColors.deep),
                title:
                    const Text('إلغاء أو إرجاع أو استرجاع — القواعد والخطوات'),
                trailing: Icon(forwardCaretIcon()),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const ReturnsScreen())),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(PhosphorIcons.repeat(), color: PandaColors.deep),
                title: const Text('إعادة طلب سابقة'),
                trailing: Icon(forwardCaretIcon()),
                onTap: () => addToCartSheet(context, reorderProduct,
                    quantity: 1, color: tr('أسود'), total: 349),
              ),
            ]),
          )),
          const SizedBox(height: 14),
          stagger(const Text(
              'يوصلك إشعار عند كل حالة: تأكيد الطلب، الدفع، تجهيز المتجر، تعيين المندوب، استلامه، خروجه للتوصيل، قربه منك، وصوله، والتسليم.',
              style: TextStyle(color: PandaColors.grey500, fontSize: 13))),
        ],
      ),
    );
  }
}

/// Customer-only tracking page (preview v-tracking).
class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('تتبع الطلب #A-1042')),
        body: const TrackingBody(),
      );
}

class TrackingBody extends StatefulWidget {
  const TrackingBody({super.key});
  @override
  State<TrackingBody> createState() => _TrackingBodyState();
}

class _TrackingBodyState extends State<TrackingBody> {
  bool _pickedUp = true; // preview default: confirmed, paid, picked up
  bool _stale = false;
  bool _noCourier = false;

  @override
  Widget build(BuildContext context) {
    var i = 0;
    Widget stagger(Widget child) => StaggeredEntrance(index: i++, child: child);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        stagger(const Text(
            'جولة مجمّعة من متجرين · المندوب متجه إليك · أنت الوقفة الجاية.',
            style: TextStyle(color: PandaColors.grey500, fontSize: 13.5))),
        const SizedBox(height: 12),
        if (_pickedUp && !_noCourier)
          stagger(Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PandaColors.softBlue,
              borderRadius: BorderRadius.circular(PandaRadius.card),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(PhosphorIcons.bell(PhosphorIconsStyle.fill),
                  color: PandaColors.deep),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('المندوب استلم من المتجرين ومتجه ليك',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      SizedBox(height: 4),
                      Text(
                          'يوسف استلم السماعات من متجر النور والحقيبة من دار الأناقة في جولة مجمّعة، وتقدر تراسله أو تكلمه طول من هنا.'),
                    ]),
              ),
              Chip(
                  label: Text(tr('جديد')),
                  backgroundColor: PandaColors.sky,
                  visualDensity: VisualDensity.compact),
            ]),
          )),
        const SizedBox(height: 12),

        stagger(Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: PandaColors.ink, borderRadius: BorderRadius.circular(20)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(PhosphorIcons.truck(PhosphorIconsStyle.fill),
                  size: 22, color: PandaColors.sky),
              const SizedBox(width: 8),
              const Expanded(
                  child: Text('جولة مجمّعة — سماعات + حقيبة',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900))),
              const Text('متجه إليك',
                  style: TextStyle(
                      color: PandaColors.sky, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 14),
            const Row(children: [
              Expanded(
                  child: _TourStat(
                      'خلال 7 دقائق', 'الوصول المتوقع · نافذتك 5–8 مساءً')),
              SizedBox(width: 8),
              Expanded(
                  child: _TourStat('0 — أنت الجاي', 'وقفات قبلك في الجولة')),
              SizedBox(width: 8),
              Expanded(child: _TourStat('4821', 'رمز التسليم')),
            ]),
            const SizedBox(height: 14),
            const Text(
                '✓ متجر النور  —  ✓ دار الأناقة  —  ✓ زبونان  —  أنت الآن',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            const Text(
                'كاش عند الاستلام: جهّز 584 د.ل للمندوب. نفس المبلغ ظاهر عنده في تطبيقه «حصّل 584 د.ل»، ورمز التسليم 4821 واحد عندك وعنده — أعطيه له عند الاستلام بس.',
                style: TextStyle(color: Color(0xFFD6E7F2), height: 1.7)),
          ]),
        )),
        const SizedBox(height: 12),
        // Kraft packaging strip: أطـــلـــس logo on kraft, as approved.
        stagger(Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: PandaColors.kraft,
            borderRadius: BorderRadius.circular(PandaRadius.card),
          ),
          child: Row(children: [
            Text(tr('أطـــلـــس'),
                style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    color: PandaColors.ink)),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('طلبك يوصلك بتغليف أطـــلـــس',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: PandaColors.ink)),
                    Text(
                        'شعار أطـــلـــس على بوكس الكرافت وشريط التغليف — تأكد إن الشريط سليم قبل ما تستلم.',
                        style: TextStyle(color: PandaColors.ink)),
                  ]),
            ),
          ]),
        )),
        if (_stale) ...[
          const SizedBox(height: 12),
          stagger(Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PandaColors.warnBg,
              borderRadius: BorderRadius.circular(PandaRadius.card),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(PhosphorIcons.warning(), color: PandaColors.warn),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('توقف تحديث موقع المندوب',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      SizedBox(height: 4),
                      Text('العلامة عند آخر موقع معروف، مع وقت آخر تحديث.'),
                    ]),
              ),
            ]),
          )),
        ],
        const SizedBox(height: 12),
        stagger(PandaMap(
            height: 300, stale: _stale, moving: _pickedUp && !_noCourier)),
        const SizedBox(height: 8),
        stagger(Row(children: [
          for (final (label, color) in [
            ('سلسة', PandaColors.success),
            ('بطيئة', PandaColors.amber),
            ('زحمة', PandaColors.badgeRed),
          ]) ...[
            Container(
                width: 22,
                height: 5,
                decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 12.5)),
            const SizedBox(width: 14),
          ],
          const Spacer(),
          const Text('المرور', style: TextStyle(fontSize: 12.5)),
        ])),
        const SizedBox(height: 12),
        stagger(Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const CircleAvatar(
                  backgroundColor: PandaColors.ink,
                  child: Text('ي',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w900)),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('يوسف بن عمر · مندوبك',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        Text('تقييم 4.9 · دراجة توصيل زرقاء · '
                            'في الطريق إليك'),
                      ]),
                ),
                Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                    color: PandaColors.amber),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _pickedUp && !_noCourier
                        ? () => openChat(context, 'يوسف بن عمر')
                        : null,
                    icon: Icon(PhosphorIcons.chatCircle()),
                    label: const Text('راسل المندوب'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickedUp && !_noCourier
                        ? () =>
                            openCall(context, 'يوسف بن عمر', 'مندوب التوصيل')
                        : null,
                    icon: Icon(PhosphorIcons.phone()),
                    label: Text(tr('اتصل')),
                  ),
                ),
              ]),
              if (!_pickedUp || _noCourier)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text('يتاح التواصل مع المندوب بعد تأكيد '
                      'الطلب والدفع واستلامه الطلبية من المتجر.'),
                ),
            ]),
          ),
        )),
        const SizedBox(height: 12),
        const SizedBox(height: 14),
        stagger(Card(
          child: ListTile(
            leading: Icon(PhosphorIcons.moped(PhosphorIconsStyle.duotone),
                color: PandaColors.deep, size: 30),
            title: const Text('تعيّن مندوبك: يوسف بن عمر',
                style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text(
                'استلم من متجر النور ودار الأناقة في مشوار واحد، ووافق على مشاركة موقعه أثناء التوصيل.'),
            trailing: const Chip(label: Text('تعيّن')),
          ),
        )),
        const SizedBox(height: 12),
        stagger(Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (icon, label, done) in [
              (PhosphorIcons.storefront(), 'المتجر يجهّز', true),
              (PhosphorIcons.magnifyingGlass(), 'نبحث عن مندوب قريب', true),
              (PhosphorIcons.moped(), 'تعيّن المندوب', !_noCourier),
              (
                PhosphorIcons.package(),
                'استلم وطلع ليك',
                _pickedUp && !_noCourier
              ),
            ])
              Column(children: [
                CircleAvatar(
                  backgroundColor:
                      done ? PandaColors.deep : PandaColors.grey100,
                  child: Icon(icon,
                      color: done ? Colors.white : PandaColors.grey500,
                      size: 20),
                ),
                const SizedBox(height: 6),
                SizedBox(
                    width: 76,
                    child: Text(label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11.5))),
              ]),
          ],
        )),
        if (_noCourier) ...[
          const SizedBox(height: 14),
          stagger(Card(
            color: PandaColors.warnBg,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ما لقيناش مندوب قريب توا',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    const Text(
                        'نكملوا البحث عن مندوب متاح ونعلموك أول ما يتعيّن. تقدر تلغي توا ويسترجعلك مبلغك كامل.'),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => setState(() => _noCourier = false),
                          child: const Text('كمّل البحث عن مندوب'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                  builder: (_) => const ComplaintScreen())),
                          child: const Text('إلغاء واسترجاع كامل'),
                        ),
                      ),
                    ]),
                  ]),
            ),
          )),
        ],
        const SizedBox(height: 14),
        stagger(const Text(
            'نافذة التوصيل المجمّع: بكرة بين 5 و8 مساءً برسوم واحدة 15 د.ل · يوصلك إشعار عند كل خطوة، والخريطة الحية تفتح لما المندوب يتجه إليك.')),
        const SizedBox(height: 14),
        stagger(Card(
          child: ListTile(
            leading: Icon(PhosphorIcons.key(PhosphorIconsStyle.duotone),
                color: PandaColors.deep, size: 30),
            title: const Text(
                'رمز التسليم: 4821 · كاش عند الاستلام: جهّز 584 د.ل للمندوب',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            subtitle: const Text(
                'نفس المبلغ ظاهر عنده في تطبيقه «حصّل 584 د.ل»، ورمز التسليم 4821 واحد عندك وعنده — أعطيه له عند الاستلام بس.'),
          ),
        )),
        const SizedBox(height: 14),
        stagger(Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              for (final (icon, title, sub, done) in [
                (
                  PhosphorIcons.receipt(),
                  'استلمنا طلبك',
                  'تأكد الطلب · كاش عند الاستلام 584 د.ل · رمز التسليم 4821',
                  true
                ),
                (
                  PhosphorIcons.storefront(),
                  'المتجران جهّزا وغلّفا',
                  'النور جهّز السماعات ودار الأناقة جهّزت الحقيبة، كل واحد من مخزونه',
                  true
                ),
                (
                  PhosphorIcons.package(),
                  'المندوب استلم من المتجرين',
                  'استلم الطردين في جولة مجمّعة وصوّرهما، ووصلك إشعار بذلك',
                  _pickedUp && !_noCourier
                ),
                (
                  PhosphorIcons.moped(),
                  'في الطريق إليك',
                  'أنت الوقفة الجاية في الجولة — الخريطة الحية مفتوحة وتقدر تراسله وتكلمه',
                  _pickedUp && !_noCourier
                ),
                (
                  PhosphorIcons.house(),
                  'وصل وتم التسليم',
                  'ادفع كاش 584 د.ل وأعطِ المندوب رمز التسليم 4821',
                  false
                ),
                (
                  PhosphorIcons.star(),
                  'اكتمل الطلب',
                  'قيّم طلبك بعد الاستلام',
                  false
                ),
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor:
                        done ? PandaColors.deep : PandaColors.grey100,
                    child: Icon(icon,
                        color: done ? Colors.white : PandaColors.grey500,
                        size: 20),
                  ),
                  title: Text(title,
                      style: TextStyle(
                          fontWeight:
                              done ? FontWeight.w800 : FontWeight.w500)),
                  subtitle: Text(sub),
                ),
            ]),
          ),
        )),
        const SizedBox(height: 14),
        stagger(Wrap(spacing: 8, runSpacing: 8, children: [
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ReturnsScreen())),
            icon: Icon(PhosphorIcons.arrowCounterClockwise()),
            label: const Text('إلغاء أو إرجاع أو استرجاع'),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const ComplaintScreen())),
            icon: Icon(PhosphorIcons.warning()),
            label: const Text('عندي مشكلة في الطلب'),
          ),
          FilledButton.icon(
            onPressed: () => openChat(context, tr('دعم ATLAS')),
            icon: Icon(PhosphorIcons.chatCircle()),
            label: const Text('كلّم دعم ATLAS'),
          ),
        ])),
      ],
    );
  }
}

class _TourStat extends StatelessWidget {
  const _TourStat(this.value, this.label);
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .07),
            borderRadius: BorderRadius.circular(13)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w900)),
          Text(label,
              style: const TextStyle(
                  color: Color(0xFFB9CBD8), fontSize: 11.5, height: 1.6)),
        ]),
      );
}
