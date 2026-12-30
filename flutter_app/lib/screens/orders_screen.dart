import 'package:flutter/material.dart';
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
/// with the أطلس logo, delivery code shown to the customer only.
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
  String _filter = 'الكل';

  @override
  Widget build(BuildContext context) {
    final orders = <(String, String, String, String, VoidCallback)>[
      (
        'جارية',
        'طلب #A-1042 — متجر النور',
        'في الطريق إليك · سماعات لاسلكية',
        'تتبع',
        () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const TrackingScreen())),
      ),
      (
        'اكتملت',
        'طلب #P-0987 — متجر النور للإلكترونيات',
        'اكتمل طلبك · قيّم المتجر واكتب تعليقك عليه',
        'قيّم المتجر',
        () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RateStoreScreen())),
      ),
      (
        'استرجاع',
        'طلب #P-0910 — سوق المدينة',
        'اكتمل · عندك مشكلة؟ افتح شكوى',
        'شكوى',
        () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ComplaintScreen())),
      ),
    ];
    final visible =
        orders.where((o) => _filter == 'الكل' || o.$1 == _filter).toList();
    var i = 0;
    Widget stagger(Widget child) => StaggeredEntrance(index: i++, child: child);
    return Scaffold(
      appBar: AppBar(title: const Text('طلباتي')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          stagger(const Text('كل طلبية بفاتورتها وحالتها، خطوة بخطوة.',
              style: TextStyle(color: PandaColors.grey500, fontSize: 13.5))),
          const SizedBox(height: 14),
          stagger(Wrap(spacing: 8, children: [
            for (final f in ['الكل', 'جارية', 'اكتملت', 'استرجاع'])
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
                trailing: Icon(PhosphorIcons.caretLeft()),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const ReturnsScreen())),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(PhosphorIcons.repeat(), color: PandaColors.deep),
                title: const Text('إعادة طلب سابقة'),
                trailing: Icon(PhosphorIcons.caretLeft()),
                onTap: () => addToCartSheet(context, reorderProduct,
                    quantity: 1, color: 'أسود', total: 349),
              ),
            ]),
          )),
          const SizedBox(height: 14),
          stagger(const Text(
            'يوصلك إشعار عند كل حالة: تأكيد الطلب، الدفع، تجهيز المتجر، '
            'تعيين المندوب، استلامه، خروجه للتوصيل، قربه منك، وصوله، والتسليم.',
            style: TextStyle(color: PandaColors.grey500, fontSize: 13),
          )),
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
            'المندوب في الطريق إليك · الوقت المتوقع يتحدث على الخريطة.',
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
                      Text('المندوب استلم طلبيتك من المتجر ومتوجه بها ليك',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      SizedBox(height: 4),
                      Text('يوسف استلمها من متجر النور بعد تأكيد طلبك '
                          'ودفعك، وتقدر تراسله أو تكلمه طول من هنا.'),
                    ]),
              ),
              const Chip(
                  label: Text('جديد'),
                  backgroundColor: PandaColors.sky,
                  visualDensity: VisualDensity.compact),
            ]),
          )),
        const SizedBox(height: 12),
        // Kraft packaging strip: أطلس logo on kraft, as approved.
        stagger(Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFC8A165), // kraft
            borderRadius: BorderRadius.circular(PandaRadius.card),
          ),
          child: Row(children: [
            const Text('أطلس',
                style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: PandaColors.ink)),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('طلبك يوصلك بتغليف أطلس',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: PandaColors.ink)),
                    Text(
                        'شعار أطلس على بوكس الكرافت وشريط التغليف — '
                        'تأكد إن الشريط سليم قبل ما تستلم.',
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
                      Text('آخر تحديث قبل لحظات. العلامة عند آخر موقع '
                          'معروف، وما نحرّكوهاش من عندنا — أول ما يرجع '
                          'المندوب متاحاً يكمل التحديث.'),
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
                    label: const Text('اتصل'),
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
        stagger(const Text(
          'خريطة حقيقية لشوارع طرابلس: البلاطات من OpenStreetMap والمسار '
          'محسوب بـ OSRM، APIs مجانية بلا مفتاح من قائمتك — وحركة المندوب '
          'وبياناته هنا للمعاينة. حرّك الخريطة وكبّرها، واضغط على علامة '
          'المندوب. موقع المندوب يظهر بموافقته وهو متاح وفي توصيل جارٍ '
          'بس — لو سكّر التطبيق نهائياً أو طلع غير متاح يوقف التحديث '
          'فوراً وتشوف آخر موقع معروف ووقت آخر تحديث، بلا حركة وهمية.',
          style: TextStyle(color: PandaColors.grey500, fontSize: 12.5),
        )),
        const SizedBox(height: 14),
        stagger(Card(
          child: ListTile(
            leading: Icon(PhosphorIcons.moped(PhosphorIconsStyle.duotone),
                color: PandaColors.deep, size: 30),
            title: const Text('تعيّن مندوبك: يوسف بن عمر',
                style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('أقرب مندوب متاح لمتجر النور، وافق على '
                'مشاركة موقعه أثناء التوصيل. المتجر يجهّز من مخزونه '
                'والمندوب يستلم منه طول — بلا مخازن منصة.'),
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
                    const Text('طلبك جاهز عند متجر النور ومحفوظ عنده، '
                        'ونكملوا البحث عن مندوب متاح قريب ونعلموك أول ما '
                        'يتعيّن. لو ما تبيش تستنى، تقدر تلغي توا '
                        'ويسترجعلك مبلغك كامل لأن المندوب ما استلمش '
                        'الطرد بعد.'),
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
            'موعد التوصيل المتوقع: اليوم بين 6 و9 مساءً · يوصلك إشعار عند '
            'كل خطوة من التأكيد لين التسليم.')),
        const SizedBox(height: 14),
        stagger(Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: PandaColors.grey100,
            borderRadius: BorderRadius.circular(PandaRadius.card),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('خطوة للمعاينة بس — الزبون ما يشوفهاش',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('الطلب مؤكد ومدفوع والمندوب استلم من المتجر. ارجع '
                'بالمحاكاة لما قبل الاستلام باش تشوف أزرار التواصل '
                'مقفولة، وبعدها عاود الاستلام وشوف الإشعار يوصل '
                'ويتفتح التواصل.'),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              OutlinedButton(
                onPressed: () => setState(() {
                  _pickedUp = !_pickedUp;
                  _stale = false;
                }),
                child: Text(_pickedUp
                    ? 'ارجع لما قبل استلام المندوب'
                    : 'حاكي استلام المندوب'),
              ),
              OutlinedButton(
                onPressed:
                    _pickedUp ? () => setState(() => _stale = !_stale) : null,
                child: const Text('حاكي إغلاق المندوب للتطبيق نهائياً'),
              ),
              OutlinedButton(
                onPressed: () => setState(() => _noCourier = !_noCourier),
                child: const Text('حاكي ما فيش مندوب قريب'),
              ),
            ]),
            const SizedBox(height: 8),
            const Text('محاكاة الخصوصية: سكّر تطبيق المندوب نهائياً وشوف '
                'علامته توقف عند آخر موقع معروف مع وقت آخر تحديث — '
                'التتبع يوقف فوراً وما فيش حركة وهمية.'),
          ]),
        )),
        const SizedBox(height: 14),
        stagger(Card(
          child: ListTile(
            leading: Icon(PhosphorIcons.key(PhosphorIconsStyle.duotone),
                color: PandaColors.deep, size: 30),
            title: const Text('رمز تأكيد الاستلام: 4821',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            subtitle: const Text('المندوب بيتصل بيك من داخل التطبيق عند '
                'الوصول، ورمز تأكيد الاستلام يظهر ليك انت بس.'),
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
                  'تأكد الطلب والدفع داخل التطبيق',
                  true
                ),
                (
                  PhosphorIcons.storefront(),
                  'المتجر جهّز وغلّف الطلب',
                  'متجر النور جهّز المنتج من مخزونه هو وغلّفه',
                  true
                ),
                (
                  PhosphorIcons.package(),
                  'المندوب استلم من المتجر',
                  'استلم الطرد وصوّره وأكّده برمز المتجر، ووصلك إشعار بذلك',
                  _pickedUp && !_noCourier
                ),
                (
                  PhosphorIcons.moped(),
                  'في الطريق إليك',
                  'المندوب طلع من متجر النور طول لعنوانك، وتقدر تراسله وتكلمه',
                  _pickedUp && !_noCourier
                ),
                (
                  PhosphorIcons.house(),
                  'وصل وتم التسليم',
                  'أعطِ المندوب رمز التأكيد',
                  false
                ),
                (
                  PhosphorIcons.star(),
                  'اكتمل الطلب',
                  'قيّم تجربتك بعد الاستلام',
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
            onPressed: () => openChat(context, 'دعم ATLAS'),
            icon: Icon(PhosphorIcons.chatCircle()),
            label: const Text('كلّم دعم ATLAS'),
          ),
        ])),
      ],
    );
  }
}
