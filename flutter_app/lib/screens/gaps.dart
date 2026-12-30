import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'cart_screen.dart';
import 'final_pages.dart';
import 'messages_screen.dart';
import 'product_screen.dart';
import 'search_screen.dart';
import 'store_screen.dart';

/// Real demo flows for every previously dead / toast-only control
/// (Hamza page-by-page review 2026-12-30). All state is local demo
/// state labelled «بيانات معاينة»; backend wiring stays TODO(codex).
/// HoldToConfirmButton only for important/dangerous actions (1.8s;
/// account deletion 3.0s) — Hamza correction 2026-12-30. Ordinary
/// actions use PandaTapButton (one tap); cancel/back stay taps too.
/// No internal money vocabulary reaches customer/courier surfaces.

void openProduct(BuildContext context, Product p) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => ProductScreen(product: p)));

Future<void> demoSheet(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(
            12, 12, 12, 12 + MediaQuery.viewInsetsOf(sheet).bottom),
        child: GlassSurface(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(child: child),
        ),
      ),
    );

Widget sheetTitle(BuildContext context, String title, [String? sub]) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      if (sub != null) ...[
        const SizedBox(height: 6),
        Text(sub,
            style: const TextStyle(fontSize: 13, color: PandaColors.mutedText)),
      ],
      const SizedBox(height: 14),
    ]);

Widget demoField(TextEditingController c, String label,
        {String? hint,
        TextInputType? keyboard,
        int maxLines = 1,
        String? error}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          errorText: error,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(PandaRadius.md)),
        ),
      ),
    );

Widget choiceChips(
        List<String> options, String? selected, ValueChanged<String> onPick) =>
    Wrap(spacing: 8, runSpacing: 8, children: [
      for (final o in options)
        ChoiceChip(
            label: Text(o),
            selected: selected == o,
            onSelected: (_) => onPick(o)),
    ]);

/// Pick-one sheet (city, deadline, reason...). Returns the choice.
Future<String?> pickSheet(
    BuildContext context, String title, List<String> options) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheet) => Padding(
      padding: const EdgeInsets.all(12),
      child: GlassSurface(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          sheetTitle(sheet, title),
          for (final o in options)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(PhosphorIcons.circle(), color: PandaColors.deep),
              title: Text(o),
              onTap: () => Navigator.of(sheet).pop(o),
            ),
          TextButton(
              onPressed: () => Navigator.of(sheet).pop(),
              child: const Text('إلغاء')),
        ]),
      ),
    ),
  );
}

/// Photo attach demo: camera/gallery choices set an attached sample
/// image state (no real picker/backend yet — labelled demo).
Future<bool> attachPhotoSheet(BuildContext context, String title) async {
  var attached = false;
  await demoSheet(
    context,
    StatefulBuilder(builder: (sheet, setSheet) {
      return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sheetTitle(
                sheet, title, 'صورتك خاصة وتُحذف تلقائياً — بيانات معاينة'),
            if (attached)
              ClipRRect(
                borderRadius: BorderRadius.circular(PandaRadius.md),
                child: Image.network(DemoData.products.first.imageUrl,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (a, b, c) => Container(
                        height: 150,
                        color: PandaColors.softBlue,
                        child: Icon(PhosphorIcons.images(),
                            size: 48, color: PandaColors.deep))),
              ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: OutlinedButton.icon(
                      onPressed: () => setSheet(() => attached = true),
                      icon: Icon(PhosphorIcons.camera()),
                      label: const Text('صوّر توا'))),
              const SizedBox(width: 10),
              Expanded(
                  child: OutlinedButton.icon(
                      onPressed: () => setSheet(() => attached = true),
                      icon: Icon(PhosphorIcons.images()),
                      label: const Text('من المعرض'))),
            ]),
            const SizedBox(height: 12),
            SizedBox(
                width: double.infinity,
                child: FilledButton(
                    onPressed:
                        attached ? () => Navigator.of(sheet).pop() : null,
                    child:
                        Text(attached ? 'تمام، ارفقها' : 'اختر صورة أولاً'))),
            SizedBox(
                width: double.infinity,
                child: TextButton(
                    onPressed: () {
                      attached = false;
                      Navigator.of(sheet).pop();
                    },
                    child: const Text('إلغاء'))),
          ]);
    }),
  );
  return attached;
}

class DemoSuccessScreen extends StatelessWidget {
  const DemoSuccessScreen(
      {super.key,
      required this.title,
      required this.message,
      this.actionLabel,
      this.onAction});
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                size: 72, color: PandaColors.success),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Chip(label: Text('بيانات معاينة')),
            const SizedBox(height: 24),
            if (actionLabel != null)
              SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                      onPressed: onAction, child: Text(actionLabel!))),
            SizedBox(
                width: double.infinity,
                child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('رجوع'))),
          ]),
        ),
      );
}

void openSuccess(BuildContext context, String title, String message,
        {String? actionLabel, VoidCallback? onAction}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => DemoSuccessScreen(
            title: title,
            message: message,
            actionLabel: actionLabel,
            onAction: onAction)));

Widget productGrid(BuildContext context, List<Product> products) =>
    GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.62),
      itemCount: products.length,
      itemBuilder: (context, i) => ProductCard(
          product: products[i], onTap: () => openProduct(context, products[i])),
    );

/// Generic product-list screen: similar, category tile, trending,
/// deals, search results — real sort state, honest empty state.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen(
      {super.key, required this.title, required this.products, this.note});
  final String title;
  final List<Product> products;
  final String? note;
  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  int _sort = 0;
  List<Product> get _sorted {
    final list = [...widget.products];
    switch (_sort) {
      case 1:
        list.sort((a, b) => a.price.compareTo(b.price));
      case 2:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case 3:
        list.sort((a, b) => b.sold.compareTo(a.sold));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: widget.products.isEmpty
            ? EmptyState(
                icon: PhosphorIcons.magnifyingGlass(),
                title: 'ما لقينا شي مطابق',
                message:
                    'جرّب كلمة ثانية، ولا اطلبها من السوق العكسي وخلي المتاجر تبعتلك عروض.',
                actionLabel: 'رجوع',
                onAction: () => Navigator.of(context).pop())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                children: [
                    if (widget.note != null) ...[
                      Text(widget.note!,
                          style: const TextStyle(
                              color: PandaColors.mutedText, fontSize: 13)),
                      const SizedBox(height: 12),
                    ],
                    Wrap(spacing: 8, children: [
                      for (final (i, label) in [
                        'الأقرب شكلاً',
                        'الأرخص',
                        'الأعلى تقييماً',
                        'الأكثر مبيعاً'
                      ].indexed)
                        ChoiceChip(
                            label: Text(label),
                            selected: _sort == i,
                            onSelected: (_) => setState(() => _sort = i)),
                    ]),
                    const SizedBox(height: 16),
                    productGrid(context, _sorted),
                  ]),
      );
}

/// Home image search: opens the preview image-search screen
/// (camera/upload cards -> closest-shape results, demo labelled).
Future<void> imageSearchSheet(BuildContext context) async {
  await Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const ImageSearchScreen()));
}

class SuppliersScreen extends StatelessWidget {
  const SuppliersScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('مورّدون موثّقون')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('سبب الترشيح ظاهر لكل متجر — بيانات معاينة'),
          const SizedBox(height: 12),
          for (final s in DemoData.stores)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Icon(
                    PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
                    size: 36,
                    color: PandaColors.deep),
                title: Text(s.name,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(s.isNew
                    ? 'متجر جديد · ${s.city}\nعلاش نرشحوه: ${s.recommendationReason}'
                    : '${s.city} · تقييم ${s.rating} · ${s.completedOrders} طلب مكتمل\nعلاش نرشحوه: ${s.recommendationReason}'),
                isThreeLine: true,
                trailing: const VerifiedBadge(compact: true),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => StoreScreen(store: s))),
              ),
            ),
        ]),
      );
}

/// Coupons / points / daily check-in (hold) — home strip + account row.
class CouponsScreen extends StatefulWidget {
  const CouponsScreen({super.key});
  @override
  State<CouponsScreen> createState() => _CouponsScreenState();
}

class _CouponsScreenState extends State<CouponsScreen> {
  bool _checkedIn = false;
  final _claimed = <String>{};
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الكوبونات والرصيد والنقاط')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Card(
              child: ListTile(
            leading: Icon(PhosphorIcons.coins(PhosphorIconsStyle.duotone),
                size: 36, color: PandaColors.deep),
            title: const Text('رصيد 125 د.ل · نقاطي: 240 · 2 كوبون'),
            subtitle: const Text(
                'بيانات تجربة: النقاط تتحول لخصم على طلبك، والقيم مش ثابتة قبل قرار الإدارة'),
          )),
          const SizedBox(height: 12),
          PandaTapButton(
            label: _checkedIn
                ? 'سجلت اليوم — ارجع غدوة'
                : 'سجّل اليوم واجمع نقاطك',
            icon: PhosphorIcons.calendarCheck(),
            onPressed:
                _checkedIn ? null : () => setState(() => _checkedIn = true),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
                'تسجيلك اليومي: ادخل كل يوم واجمع نقاطاً وكوبونات — النقاط والكوبونات بيانات تجربة، وقيمها مش ثابتة قبل قرار الإدارة.'),
          ),
          const SectionHeader(title: 'كوبوناتك'),
          for (final (code, label) in [
            (
              'ATLAS10',
              'خصم تجريبي — القيمة تجريبية ومش ثابتة، اضغط للجمع والتفعيل'
            ),
            (
              'TRIPOLI',
              'كوبونك التجريبي يقرب ينتهي — قيمة تجريبية، استعمله قبل نهاية الأسبوع'
            ),
          ])
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(PhosphorIcons.ticket(PhosphorIconsStyle.fill),
                    color: PandaColors.deep),
                title: Text(code, textDirection: TextDirection.ltr),
                subtitle: Text('$label — بيانات معاينة'),
                trailing: _claimed.contains(code)
                    ? const Chip(label: Text('مفعّل في العربة'))
                    : FilledButton.tonal(
                        onPressed: () => setState(() => _claimed.add(code)),
                        child: const Text('فعّل')),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CartScreen())),
            icon: Icon(PhosphorIcons.shoppingCart()),
            label: const Text('افتح العربة واستخدم الكوبون'),
          ),
        ]),
      );
}

/// Product add-to-cart sheet: summary + hold -> added state + cart.
Future<void> addToCartSheet(BuildContext context, Product p,
    {required int quantity, required String color, required double total}) {
  var added = false;
  return demoSheet(
    context,
    StatefulBuilder(builder: (sheet, setSheet) {
      return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sheetTitle(sheet, added ? 'انضافت للعربة' : 'ضيف للعربة',
                '${p.name} · اللون $color · الكمية $quantity — بيانات معاينة'),
            Row(children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(PandaRadius.md),
                  child: Image.network(p.imageUrl,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (a, b, c) =>
                          Icon(p.icon, size: 48, color: PandaColors.deep))),
              const SizedBox(width: 12),
              Expanded(child: Text('من ${p.storeName}')),
              Text('${total.toStringAsFixed(0)} د.ل',
                  style: priceStyle(size: 20)),
            ]),
            const SizedBox(height: 16),
            if (!added)
              PandaTapButton(
                label: 'أكد الإضافة',
                icon: PhosphorIcons.shoppingCart(),
                onPressed: () => setSheet(() => added = true),
              )
            else ...[
              SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(sheet).pop();
                        Navigator.of(context).push(MaterialPageRoute<void>(
                            builder: (_) => const CartScreen()));
                      },
                      icon: Icon(PhosphorIcons.shoppingCart()),
                      label: const Text('افتح العربة'))),
              SizedBox(
                  width: double.infinity,
                  child: TextButton(
                      onPressed: () => Navigator.of(sheet).pop(),
                      child: const Text('كمّل التصفح'))),
            ],
          ]);
    }),
  );
}

/// Buy-now checkout sheet: address/delivery/total/payment choice,
/// hold to pay -> order-placed screen with invoice entry.
Future<void> buyNowSheet(BuildContext context, Product p,
    {required int quantity, required double total}) {
  var method = 'بطاقة معاملات';
  return demoSheet(
    context,
    StatefulBuilder(builder: (sheet, setSheet) {
      const delivery = 15.0;
      return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sheetTitle(
                sheet,
                'اشري توا',
                'الدفع والكلام داخل التطبيق بس، باش طلبك يقعد محمي. '
                    'التوصيل وطريقة الدفع والمجموع أرقام معاينة ومش ثابتة.'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(PhosphorIcons.mapPin(), color: PandaColors.deep),
              title: const Text('التوصيل إلى: حي الأندلس، طرابلس'),
              subtitle: const Text('الوقت المتوقع: اليوم'),
            ),
            _moneyRow('المنتج × $quantity', total),
            _moneyRow('التوصيل (معاينة، مش ثابت)', delivery),
            const Divider(),
            _moneyRow('المجموع النهائي (معاينة، مش ثابت)', total + delivery,
                bold: true),
            const SizedBox(height: 12),
            const Text('طريقة الدفع',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            choiceChips(
                ['بطاقة معاملات', 'سداد', 'إدفعلي', 'موبي كاش', 'محفظة ATLAS'],
                method,
                (v) => setSheet(() => method = v)),
            const SizedBox(height: 16),
            HoldToConfirmButton(
              label: 'تأكيد الطلب والدفع — اضغط مطولاً',
              icon: PhosphorIcons.lock(),
              onConfirmed: () {
                Navigator.of(sheet).pop();
                openSuccess(
                    context,
                    'تم استلام طلبك',
                    'المتجر يجهز طلبيتك ويغلفها عنده، والمندوب يستلمها منه طول. '
                        'دفعت بـ$method داخل التطبيق.',
                    actionLabel: 'شوف الفاتورة',
                    onAction: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => InvoiceScreen(
                                orderId: '#PND-4822',
                                store: p.storeName,
                                lines: [(p.name, quantity, total)],
                                delivery: delivery))));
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

Widget _moneyRow(String label, double value, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(
            child: Text(label,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
        Text('${value.toStringAsFixed(0)} د.ل',
            maxLines: 1,
            softWrap: false,
            style: priceStyle(size: bold ? 19 : 15)),
      ]),
    );

class InvoiceScreen extends StatelessWidget {
  const InvoiceScreen(
      {super.key,
      required this.orderId,
      required this.store,
      required this.lines,
      this.delivery = 15});
  final String orderId;
  final String store;
  final List<(String, int, double)> lines;
  final double delivery;
  @override
  Widget build(BuildContext context) {
    final subtotal = lines.fold(0.0, (s, l) => s + l.$3);
    return Scaffold(
      appBar: AppBar(title: const Text('الفاتورة')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
            child: Padding(
          padding: const EdgeInsets.all(18),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(PhosphorIcons.shoppingBag(PhosphorIconsStyle.fill),
                  size: 30, color: PandaColors.ink),
              const SizedBox(width: 8),
              Text('ATLAS', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              const Chip(label: Text('بيانات معاينة')),
            ]),
            const SizedBox(height: 12),
            Text('فاتورة طلب $orderId',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            Text('المتجر: $store · الدفع داخل التطبيق'),
            const Divider(height: 28),
            for (final (name, qty, amount) in lines)
              _moneyRow('$name × $qty', amount),
            _moneyRow('التوصيل', delivery),
            const Divider(),
            _moneyRow('المجموع المدفوع', subtotal + delivery, bold: true),
            const SizedBox(height: 10),
            const Text(
                'عندك حق الشكوى والاسترجاع لو صارت مشكلة في طلبك، من شاشة طلباتي.',
                style: TextStyle(fontSize: 13, color: PandaColors.mutedText)),
          ]),
        )),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => demoSheet(
              context,
              Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sheetTitle(context, 'حفظ الفاتورة',
                        'في النسخة الحقيقية تنحفظ PDF في جهازك — بيانات معاينة'),
                    SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('تمام'))),
                  ])),
          icon: Icon(PhosphorIcons.clipboardText()),
          label: const Text('احفظ نسخة من الفاتورة'),
        ),
      ]),
    );
  }
}

class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الفواتير والإيصالات')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
                '3 إيصالات للطلبات — فاتورة كل طلبية توصلك منفصلة، والمنتج والتوصيل موضحين فيها. بيانات معاينة'),
          ),
          for (final (id, store, amount) in [
            ('#A-1042', 'متجر النور', 364.0),
            ('#P-0987', 'متجر النور', 349.0),
            ('#P-0910', 'سوق المدينة', 85.0),
          ])
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(PhosphorIcons.clipboardText(),
                    color: PandaColors.deep),
                title: Text('طلب $id — $store'),
                subtitle: const Text(
                    'المنتج والتوصيل موضحين في الفاتورة — بيانات معاينة'),
                trailing: Text('${amount.toStringAsFixed(0)} د.ل',
                    style: priceStyle(size: 15)),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => InvoiceScreen(
                        orderId: id,
                        store: store,
                        lines: [('منتج من $store', 1, amount - 15)]))),
              ),
            ),
        ]),
      );
}

/// Interactive rating form: product/store/delivery stars + tags +
/// comment + optional photo, hold to publish -> published state.
Future<void> ratingFormSheet(BuildContext context, {String subject = 'طلبك'}) {
  final stars = {'المنتج': 0, 'المتجر': 0, 'التوصيل': 0};
  final tags = <String>{};
  final comment = TextEditingController();
  var photo = false;
  var published = false;
  String? error;
  return demoSheet(
    context,
    StatefulBuilder(builder: (sheet, setSheet) {
      if (published) {
        return Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
              size: 56, color: PandaColors.success),
          const SizedBox(height: 12),
          sheetTitle(sheet, 'اننشر تقييمك',
              'شكراً — تقييمك يساعد زبائن ثانيين. بيانات معاينة'),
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
            sheetTitle(sheet, 'قيّم $subject',
                'تقييم منفصل للمنتج والمتجر والتوصيل، مرة وحدة لكل طلب مكتمل وتقدر تعدّله'),
            for (final label in stars.keys)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  SizedBox(width: 64, child: Text(label)),
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      tooltip: '$label $i نجوم',
                      onPressed: () => setSheet(() {
                        stars[label] = i;
                        error = null;
                      }),
                      icon: Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                          size: 30,
                          color: i <= stars[label]!
                              ? PandaColors.amber
                              : PandaColors.border),
                    ),
                ]),
              ),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final t in [
                'تعامل راقي',
                'تغليف ممتاز',
                'رد سريع',
                'مطابق للوصف'
              ])
                FilterChip(
                    label: Text(t),
                    selected: tags.contains(t),
                    onSelected: (v) =>
                        setSheet(() => v ? tags.add(t) : tags.remove(t))),
            ]),
            const SizedBox(height: 12),
            demoField(comment, 'تعليقك (اختياري)', maxLines: 3),
            OutlinedButton.icon(
              onPressed: () async {
                final ok = await attachPhotoSheet(sheet, 'صورة للتقييم');
                if (ok) setSheet(() => photo = true);
              },
              icon: Icon(PhosphorIcons.camera()),
              label: Text(photo ? 'الصورة مرفقة' : 'صورة اختيارية'),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error!, style: const TextStyle(color: PandaColors.badgeRed)),
            ],
            const SizedBox(height: 14),
            PandaTapButton(
              label: 'انشر التقييم',
              icon: PhosphorIcons.star(PhosphorIconsStyle.fill),
              onPressed: () {
                if (stars.values.any((v) => v == 0)) {
                  setSheet(
                      () => error = 'قيّم المنتج والمتجر والتوصيل قبل النشر');
                  return;
                }
                setSheet(() => published = true);
              },
            ),
          ]);
    }),
  );
}

/// Complaint form: reason chips + details + evidence photo + hold.
Future<void> complaintFormSheet(BuildContext context,
    {String orderId = '#P-1057'}) {
  String? reason;
  final details = TextEditingController();
  var evidence = false;
  var sent = false;
  String? error;
  return demoSheet(
    context,
    StatefulBuilder(builder: (sheet, setSheet) {
      if (sent) {
        return Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(PhosphorIcons.shieldCheck(PhosphorIconsStyle.fill),
              size: 56, color: PandaColors.deep),
          const SizedBox(height: 12),
          sheetTitle(sheet, 'وصلت شكواك',
              'فريق ATLAS يراجع الأدلة ويرد عليك هنا. حقك في الاسترجاع محفوظ لو ثبتت المشكلة — بيانات معاينة'),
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
            sheetTitle(sheet, 'افتح شكوى على طلب $orderId',
                'احكيلنا شن صار وارفع صورة لو تقدر — حماية طلبك'),
            choiceChips(
                [
                  'وصلني شي غلط',
                  'فيه عيب',
                  'ناقص من الطلب',
                  'تأخير كبير',
                  'شي ثاني'
                ],
                reason,
                (v) => setSheet(() {
                      reason = v;
                      error = null;
                    })),
            const SizedBox(height: 12),
            demoField(details, 'شن المشكلة بالتفصيل؟', maxLines: 3),
            OutlinedButton.icon(
              onPressed: () async {
                final ok = await attachPhotoSheet(sheet, 'صورة كدليل');
                if (ok) setSheet(() => evidence = true);
              },
              icon: Icon(PhosphorIcons.camera()),
              label: Text(evidence ? 'الدليل مرفق' : 'ارفع صورة كدليل'),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error!, style: const TextStyle(color: PandaColors.badgeRed)),
            ],
            const SizedBox(height: 14),
            HoldToConfirmButton(
              label: 'ابعت الشكوى — اضغط مطولاً',
              icon: PhosphorIcons.warning(),
              onConfirmed: () {
                if (reason == null || details.text.trim().isEmpty) {
                  setSheet(
                      () => error = 'اختر السبب واكتب التفاصيل قبل الإرسال');
                  return;
                }
                setSheet(() => sent = true);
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

/// In-app call screen (no personal numbers): mute/speaker state.
class InAppCallScreen extends StatefulWidget {
  const InAppCallScreen({super.key, required this.name, this.role = ''});
  final String name;
  final String role;
  @override
  State<InAppCallScreen> createState() => _InAppCallScreenState();
}

class _InAppCallScreenState extends State<InAppCallScreen> {
  bool _muted = false;
  bool _speaker = false;
  bool _ended = false;
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: PandaColors.ink,
        appBar: AppBar(
            backgroundColor: PandaColors.ink,
            foregroundColor: Colors.white,
            title: const Text('مكالمة داخل التطبيق')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            CircleAvatar(
                radius: 52,
                backgroundColor: PandaColors.darkSurface2,
                child: Icon(PhosphorIcons.userCircle(PhosphorIconsStyle.fill),
                    size: 56, color: PandaColors.sky)),
            const SizedBox(height: 16),
            Text(widget.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
            Text(
                _ended
                    ? 'انتهت المكالمة — بيانات معاينة'
                    : '${widget.role} · بلا أرقام شخصية — بيانات معاينة',
                style: const TextStyle(color: PandaColors.sky)),
            const SizedBox(height: 32),
            if (!_ended)
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _callToggle(
                    icon: PhosphorIcons.microphone(),
                    label: _muted ? 'الصوت مقفل' : 'اقفل الصوت',
                    active: _muted,
                    onTap: () => setState(() => _muted = !_muted)),
                const SizedBox(width: 18),
                _callToggle(
                    icon: PhosphorIcons.megaphone(),
                    label: _speaker ? 'المكبر شغال' : 'المكبر',
                    active: _speaker,
                    onTap: () => setState(() => _speaker = !_speaker)),
                const SizedBox(width: 18),
                Column(children: [
                  IconButton.filled(
                    tooltip: 'انهي المكالمة',
                    style: IconButton.styleFrom(
                        backgroundColor: PandaColors.badgeRed,
                        minimumSize: const Size(56, 56)),
                    onPressed: () => setState(() => _ended = true),
                    icon: Icon(PhosphorIcons.phone(), color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  const Text('إنهاء',
                      style: TextStyle(color: Colors.white, fontSize: 13.5)),
                ]),
              ])
            else
              FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('رجوع')),
          ]),
        ),
      );

  Widget _callToggle(
          {required IconData icon,
          required String label,
          required bool active,
          required VoidCallback onTap}) =>
      Column(children: [
        IconButton.filled(
          tooltip: label,
          style: IconButton.styleFrom(
              backgroundColor:
                  active ? PandaColors.sky : PandaColors.darkSurface2,
              minimumSize: const Size(56, 56)),
          onPressed: onTap,
          icon: Icon(icon, color: active ? PandaColors.ink : Colors.white),
        ),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 13.5)),
      ]);
}

void openCall(BuildContext context, String name, [String role = '']) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => InAppCallScreen(name: name, role: role)));

void openChat(BuildContext context, String store) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => ChatScreen(store: store)));

/// Edit profile form; returns (name, city) via callback, hold to save.
Future<void> editProfileSheet(BuildContext context,
    {required String name,
    required String city,
    required void Function(String, String) onSave}) {
  final nameC = TextEditingController(text: name);
  var pickedCity = city;
  String? error;
  return demoSheet(
    context,
    StatefulBuilder(builder: (sheet, setSheet) {
      return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sheetTitle(sheet, 'تعديل الملف', 'بيانات معاينة'),
            demoField(nameC, 'الاسم', error: error),
            const Text('المدينة',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            choiceChips(['طرابلس', 'بنغازي', 'مصراتة', 'الزاوية', 'سبها'],
                pickedCity, (v) => setSheet(() => pickedCity = v)),
            const SizedBox(height: 16),
            PandaTapButton(
              label: 'احفظ التعديل',
              icon: PhosphorIcons.check(),
              onPressed: () {
                if (nameC.text.trim().isEmpty) {
                  setSheet(() => error = 'الاسم مطلوب');
                  return;
                }
                onSave(nameC.text.trim(), pickedCity);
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

class WalletsScreen extends StatefulWidget {
  const WalletsScreen({super.key});
  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  String _default = 'سداد';
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('بطاقاتي ومحافظي')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(PhosphorIcons.wallet(PhosphorIconsStyle.duotone),
                  size: 32, color: PandaColors.deep),
              title: const Text('محفظتي — الرصيد المتاح 125 د.ل'),
              subtitle: const Text(
                  'يُستخدم في طلباتك الجاية داخل التطبيق · بيانات تجربة، القيمة مش ثابتة'),
              trailing: Icon(PhosphorIcons.caretLeft()),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const WalletScreen())),
            ),
          ),
          const Text('اختر وسيلة الدفع الافتراضية — الدفع داخل التطبيق بس. '
              'طرق الدفع معاينة ومش ثابتة، بلا ربط حقيقي بعد.'),
          const SizedBox(height: 12),
          for (final m in [
            'بطاقة معاملات',
            'سداد',
            'إدفعلي',
            'موبي كاش',
            'محفظة ATLAS'
          ])
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading:
                    Icon(PhosphorIcons.creditCard(), color: PandaColors.deep),
                title: Text(m),
                subtitle: Text(
                    _default == m ? 'الافتراضية' : 'اضغط باش تخليها افتراضية'),
                trailing: Icon(_default == m
                    ? PhosphorIcons.checkCircle(PhosphorIconsStyle.fill)
                    : PhosphorIcons.circle()),
                onTap: () => setState(() => _default = m),
              ),
            ),
        ]),
      );
}

class FollowedStoresScreen extends StatefulWidget {
  const FollowedStoresScreen({super.key});
  @override
  State<FollowedStoresScreen> createState() => _FollowedStoresScreenState();
}

class _FollowedStoresScreenState extends State<FollowedStoresScreen> {
  final _following = <String>{};
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('المتاجر اللي نتابعها')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(_following.isEmpty
              ? '0 متجر متابع — ما تتابع حتى متجر توا. تابع متجر وبنعلموك بجديده وعروضه. بيانات معاينة'
              : 'تتابع ${_following.length} متجر — بيانات معاينة'),
          const SizedBox(height: 12),
          const SectionHeader(title: 'متاجر موثقة تقدر تتابعها'),
          for (final s in DemoData.stores)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading:
                    Icon(PhosphorIcons.storefront(), color: PandaColors.deep),
                title: Text(s.name),
                subtitle: Text(s.isNew
                    ? 'متجر جديد · ${s.city}'
                    : '${s.city} · تقييم ${s.rating}'),
                trailing: FilledButton.tonal(
                  onPressed: () => setState(() => _following.contains(s.id)
                      ? _following.remove(s.id)
                      : _following.add(s.id)),
                  child: Text(_following.contains(s.id) ? 'تتابع فيه' : 'تابع'),
                ),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => StoreScreen(store: s))),
              ),
            ),
        ]),
      );
}

/// المفضلة — preview account stat (0) + price-drop alert card.
/// No standalone preview page exists; built only from those approved
/// account elements, demo-labelled, nothing invented as final.
class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});
  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final _saved = <String>{};
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('المفضلة')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(_saved.isEmpty
              ? '0 في المفضلة — مفضلتك فاضية توا. اضغط القلب على أي منتج وبننبهك لو نقص سعره. بيانات معاينة'
              : '${_saved.length} في مفضلتك — بننبهك لو نقص سعر أي منتج محفوظ. بيانات معاينة'),
          const SizedBox(height: 12),
          Card(
            color: PandaColors.softBlue,
            child: ListTile(
              leading: Icon(PhosphorIcons.tag(PhosphorIconsStyle.duotone),
                  color: PandaColors.deep),
              title: const Text('تنبيه انخفاض سعر منتج محفوظ · اليوم'),
              subtitle: const Text(
                  'سماعة لاسلكية عازلة للضوضاء — الآن 215 د.ل بدل 260 د.ل'),
              onTap: () => openProduct(context, DemoData.products.first),
            ),
          ),
          const SectionHeader(title: 'منتجات تقدر تحفظها'),
          for (final p in DemoData.products.take(4))
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(p.icon, color: PandaColors.deep),
                title: Text(p.name),
                subtitle:
                    Text('${p.storeName} · ${p.price.toStringAsFixed(0)} د.ل'),
                trailing: IconButton(
                  tooltip: 'المفضلة',
                  onPressed: () => setState(() => _saved.contains(p.id)
                      ? _saved.remove(p.id)
                      : _saved.add(p.id)),
                  icon: Icon(
                      PhosphorIcons.heart(_saved.contains(p.id)
                          ? PhosphorIconsStyle.fill
                          : PhosphorIconsStyle.regular),
                      color: PandaColors.badgeRed),
                ),
                onTap: () => openProduct(context, p),
              ),
            ),
        ]),
      );
}

/// Generic labelled demo list screen for account/admin rows that had
/// no destination (identity/prints, settings, ads review...). Each
/// row is a real toggle/action state, never a dead tap.
class DemoListScreen extends StatefulWidget {
  const DemoListScreen(
      {super.key,
      required this.title,
      required this.intro,
      required this.rows});
  final String title;
  final String intro;
  final List<(IconData, String, String)> rows;
  @override
  State<DemoListScreen> createState() => _DemoListScreenState();
}

class _DemoListScreenState extends State<DemoListScreen> {
  final _on = <int>{};
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(widget.intro),
          const SizedBox(height: 12),
          for (var i = 0; i < widget.rows.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: SwitchListTile(
                secondary: Icon(widget.rows[i].$1, color: PandaColors.deep),
                title: Text(widget.rows[i].$2),
                subtitle: Text(widget.rows[i].$3),
                value: _on.contains(i),
                onChanged: (v) =>
                    setState(() => v ? _on.add(i) : _on.remove(i)),
              ),
            ),
          const Chip(label: Text('بيانات معاينة')),
        ]),
      );
}

// ---------------------------------------------------------------------------
// Store role: orders, wallet, product add/edit form
// ---------------------------------------------------------------------------

class StoreOrdersScreen extends StatefulWidget {
  const StoreOrdersScreen({super.key});
  @override
  State<StoreOrdersScreen> createState() => _StoreOrdersScreenState();
}

class _StoreOrdersScreenState extends State<StoreOrdersScreen> {
  // orderId -> stage: 0 تجهيز, 1 جاهز بصورة, 2 سلّم للمندوب
  final _stage = {'#P-1057': 0, '#P-1058': 1, '#P-1051': 2};
  final _photo = <String>{};
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('طلبات متجري')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('جهّز وغلّف عندك في متجرك، وأكد الجاهزية بصورة، '
              'وسلّم للمندوب بالرمز — بيانات معاينة'),
          const SizedBox(height: 12),
          for (final entry in _stage.entries)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                            child: Text('طلب ${entry.key}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16))),
                        Chip(
                            label: Text([
                          'قيد التجهيز عندك',
                          'جاهز — بانتظار المندوب',
                          'سلّمته للمندوب'
                        ][entry.value])),
                      ]),
                      const SizedBox(height: 6),
                      const Text('سماعات لاسلكية × 1 · حي الأندلس'),
                      const SizedBox(height: 12),
                      if (entry.value == 0) ...[
                        OutlinedButton.icon(
                          onPressed: () async {
                            final ok = await attachPhotoSheet(
                                context, 'صورة الطرد الجاهز');
                            if (ok) setState(() => _photo.add(entry.key));
                          },
                          icon: Icon(PhosphorIcons.camera()),
                          label: Text(_photo.contains(entry.key)
                              ? 'صورة الجاهزية مرفقة'
                              : 'صوّر الطرد الجاهز'),
                        ),
                        const SizedBox(height: 10),
                        PandaTapButton(
                          label: _photo.contains(entry.key)
                              ? 'أكد الجاهزية'
                              : 'صوّر الطرد قبل تأكيد الجاهزية',
                          onPressed: _photo.contains(entry.key)
                              ? () => setState(() => _stage[entry.key] = 1)
                              : null,
                        ),
                      ] else if (entry.value == 1) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: PandaColors.softBlue,
                              borderRadius:
                                  BorderRadius.circular(PandaRadius.md)),
                          child: const Text(
                              'رمز تسليم المندوب: 7315 — قارنه برمز المندوب قبل التسليم',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(height: 10),
                        HoldToConfirmButton(
                          label: 'سلّمت للمندوب — اضغط مطولاً',
                          onConfirmed: () =>
                              setState(() => _stage[entry.key] = 2),
                        ),
                      ] else
                        const Text('المندوب استلم ومتوجه للزبون.'),
                    ]),
              ),
            ),
        ]),
      );
}

class StoreWalletScreen extends StatefulWidget {
  const StoreWalletScreen({super.key});
  @override
  State<StoreWalletScreen> createState() => _StoreWalletScreenState();
}

class _StoreWalletScreenState extends State<StoreWalletScreen> {
  final _amount = TextEditingController();
  bool _requested = false;
  String? _error;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('محفظة المتجر والسحب')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                color: PandaColors.ink,
                borderRadius: BorderRadius.circular(PandaRadius.lg)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('رصيد متجرك — بيانات معاينة',
                  style: TextStyle(color: PandaColors.sky)),
              Text('1,240 د.ل',
                  style: priceStyle(size: 30, color: Colors.white)),
              const Text('طلبات مكتملة وصلت لحسابك',
                  style: TextStyle(color: Colors.white)),
            ]),
          ),
          const SectionHeader(title: 'آخر الحركات'),
          for (final (label, amount) in [
            ('طلب #P-1042 — تم التسليم', '+289 د.ل'),
            ('طلب #P-1038 — تم التسليم', '+95 د.ل'),
            ('سحب سابق', '-500 د.ل'),
          ])
            Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                    title: Text(label),
                    trailing: Text(amount, style: priceStyle(size: 15)))),
          const SizedBox(height: 12),
          if (_requested)
            Card(
                child: ListTile(
              leading: Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                  color: PandaColors.success),
              title: Text('انبعت طلب السحب'),
              subtitle: Text('بيانات معاينة — بلا تحويل حقيقي بعد'),
            ))
          else ...[
            demoField(_amount, 'مبلغ السحب (د.ل)',
                keyboard: TextInputType.number, error: _error),
            HoldToConfirmButton(
              label: 'اطلب السحب — اضغط مطولاً',
              icon: PhosphorIcons.wallet(),
              onConfirmed: () {
                final v = double.tryParse(_amount.text.trim());
                if (v == null || v <= 0 || v > 1240) {
                  setState(() => _error = 'اكتب مبلغ صحيح ما يفوتش رصيدك');
                  return;
                }
                setState(() => _requested = true);
              },
            ),
          ],
        ]),
      );
}

/// Store product add/edit form. Returns the edited values map.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen(
      {super.key, this.initialName, this.initialPrice, this.initialStock});
  final String? initialName;
  final double? initialPrice;
  final int? initialStock;
  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  late final _name = TextEditingController(text: widget.initialName ?? '');
  late final _price = TextEditingController(
      text: widget.initialPrice?.toStringAsFixed(0) ?? '');
  late final _stock =
      TextEditingController(text: widget.initialStock?.toString() ?? '');
  final _desc = TextEditingController();
  String _category = 'هواتف';
  String? _imageUrl;
  String? _error;
  bool get _editing => widget.initialName != null;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_editing ? 'تعديل منتج' : 'ضيف منتج جديد')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('المخزون والسعر عندك أنت في متجرك — بيانات معاينة'),
          const SizedBox(height: 14),
          if (_imageUrl != null)
            ClipRRect(
                borderRadius: BorderRadius.circular(PandaRadius.md),
                child: Image.network(_imageUrl!,
                    height: 170,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (a, b, c) =>
                        Container(height: 170, color: PandaColors.softBlue))),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await attachPhotoSheet(context, 'صور المنتج');
              if (ok) {
                setState(() => _imageUrl = DemoData.products.first.imageUrl);
              }
            },
            icon: Icon(PhosphorIcons.images()),
            label: Text(_imageUrl == null ? 'ضيف صور المنتج' : 'بدّل الصورة'),
          ),
          const SizedBox(height: 14),
          demoField(_name, 'اسم المنتج'),
          demoField(_price, 'السعر (د.ل)', keyboard: TextInputType.number),
          demoField(_stock, 'المخزون عندك', keyboard: TextInputType.number),
          const Text('الفئة', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          choiceChips(DemoData.categories.take(6).map((c) => c.name).toList(),
              _category, (v) => setState(() => _category = v)),
          const SizedBox(height: 12),
          demoField(_desc, 'وصف المنتج وخيارات التخصيص', maxLines: 3),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: PandaColors.badgeRed)),
          const SizedBox(height: 12),
          PandaTapButton(
            label: _editing ? 'احفظ التعديل' : 'انشر المنتج',
            icon: PhosphorIcons.check(),
            onPressed: () {
              final price = double.tryParse(_price.text.trim());
              final stock = int.tryParse(_stock.text.trim());
              if (_name.text.trim().isEmpty ||
                  price == null ||
                  price <= 0 ||
                  stock == null ||
                  stock < 0) {
                setState(
                    () => _error = 'عبّي الاسم والسعر والمخزون بأرقام صحيحة');
                return;
              }
              Navigator.of(context).pop(<String, Object?>{
                'name': _name.text.trim(),
                'price': price,
                'stock': stock,
                'category': _category,
                'imageUrl': _imageUrl,
              });
            },
          ),
        ]),
      );
}

// ---------------------------------------------------------------------------
// Admin: document viewer, complaints, suspend store — preview match
// (doc sheet / v-admin complaint + performance cards). Production admin
// is a separate web dashboard; these Flutter screens are
// preview/inspection only. Important decisions hold 1.8s.
// TODO(codex): private document storage, complaint mediation and store
// suspension wired to the admin web + audit log server-side.
// ---------------------------------------------------------------------------

void _adminToast(BuildContext context, String msg) {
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

Widget _adminPill(String label, String kind) {
  final (bg, fg) = switch (kind) {
    'ok' => (PandaColors.okBg, PandaColors.success),
    'warn' => (PandaColors.warnBg, PandaColors.warn),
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

/// Preview document sheet as a screen: the uploaded paper with masked
/// rows and stamp, or the missing-document empty state. Asking the
/// store about the document opens the admin-store chat prefilled.
class DocumentViewerScreen extends StatelessWidget {
  const DocumentViewerScreen({
    super.key,
    required this.storeName,
    required this.docTitle,
    this.fileName = '',
    this.rows = const [],
    this.missing = false,
    this.icon,
    this.onAskAboutDoc,
  });
  final String storeName;
  final String docTitle;
  final String fileName;
  final List<(String, String)> rows;
  final bool missing;
  final IconData? icon;
  final VoidCallback? onAskAboutDoc;

  @override
  Widget build(BuildContext context) {
    final docIcon = icon ?? PhosphorIcons.briefcase(PhosphorIconsStyle.duotone);
    return Scaffold(
      backgroundColor: PandaColors.background,
      appBar: AppBar(
        backgroundColor: PandaColors.ink,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Icon(docIcon, size: 22, color: PandaColors.sky),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                docTitle,
                style: const TextStyle(
                  fontFamily: 'Thmanyah',
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
        children:
            missing ? _missingBody(context) : _paperBody(context, docIcon),
      ),
    );
  }

  List<Widget> _paperBody(BuildContext context, IconData docIcon) {
    return [
      Text(
        'مستند مرفوع من $storeName — راجعه بنفسك قبل الاعتماد. بيانات معاينة، والمستند الحقيقي يظهر هنا في النسخة الفعلية.',
        style: const TextStyle(
            fontSize: 13.5, height: 1.75, color: PandaColors.grey700),
      ),
      const SizedBox(height: 14),
      Container(
        decoration: BoxDecoration(
          color: PandaColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PandaColors.grey100, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: PandaColors.ink.withValues(alpha: 0.08),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 6,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [PandaColors.sky, PandaColors.deep]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: PandaColors.softBlue,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child:
                              Icon(docIcon, size: 23, color: PandaColors.deep),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                docTitle,
                                style: const TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 15.5,
                                  height: 1.45,
                                  fontWeight: FontWeight.w900,
                                  color: PandaColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$fileName · $storeName',
                                style: const TextStyle(
                                    fontSize: 12.5, color: PandaColors.grey500),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _adminPill('مكتمل', 'ok'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (var i = 0; i < rows.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: PandaColors.grey100),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rows[i].$1,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: PandaColors.grey500),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                rows[i].$2,
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.6,
                                    fontWeight: FontWeight.w700,
                                    color: PandaColors.ink),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 13),
                    Transform.rotate(
                      angle: -0.035,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: PandaColors.okBg,
                          borderRadius: BorderRadius.circular(PandaRadius.pill),
                          border: Border.all(
                              color:
                                  PandaColors.success.withValues(alpha: 0.45),
                              width: 1.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                                PhosphorIcons.checkCircle(
                                    PhosphorIconsStyle.fill),
                                size: 16,
                                color: PandaColors.success),
                            const SizedBox(width: 7),
                            const Text(
                              'انرفع وانراجع مبدئياً',
                              style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                  color: PandaColors.success),
                            ),
                          ],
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
      const SizedBox(height: 14),
      PandaTapButton(
        label: 'راسل المتجر على هذا المستند',
        icon: PhosphorIcons.chatCircle(PhosphorIconsStyle.duotone),
        backgroundColor: PandaColors.grey100,
        foregroundColor: PandaColors.ink,
        onPressed: onAskAboutDoc ?? () => Navigator.of(context).pop(),
      ),
      const SizedBox(height: 10),
      PandaTapButton(
        label: 'تمام، شفته',
        icon: PhosphorIcons.check(PhosphorIconsStyle.fill),
        backgroundColor: PandaColors.deep,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }

  List<Widget> _missingBody(BuildContext context) {
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 26, 16, 8),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: PandaColors.warnBg,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                  PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
                  size: 36,
                  color: PandaColors.warn),
            ),
            const SizedBox(height: 14),
            const Text(
              'المستند هذا ما انرفعش بعد',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: PandaColors.ink,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '$storeName ما رفعش «$docTitle» لين توا، وبلا بيه الاعتماد يقعد مقفل. راسله واسأله وين وصل، أو اطلب استكمال الأوراق من ملف المتجر.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13.5, height: 1.8, color: PandaColors.grey500),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      PandaTapButton(
        label: 'راسل المتجر واسأله على الورقة الناقصة',
        icon: PhosphorIcons.chatCircle(PhosphorIconsStyle.duotone),
        backgroundColor: PandaColors.deep,
        onPressed: onAskAboutDoc ?? () => Navigator.of(context).pop(),
      ),
      const SizedBox(height: 10),
      PandaTapButton(
        label: 'إغلاق',
        icon: PhosphorIcons.x(PhosphorIconsStyle.duotone),
        backgroundColor: PandaColors.grey100,
        foregroundColor: PandaColors.ink,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }
}

/// Open complaints (preview v-admin): #P-0910 سوق المدينة, refund or
/// reject by hold 1.8s. [onDecision] syncs the dashboard card/audit.
class AdminComplaintsScreen extends StatefulWidget {
  const AdminComplaintsScreen(
      {super.key, this.initialDecision, this.onDecision});
  final String? initialDecision;
  final void Function(String label, String msg)? onDecision;
  @override
  State<AdminComplaintsScreen> createState() => _AdminComplaintsScreenState();
}

class _AdminComplaintsScreenState extends State<AdminComplaintsScreen> {
  late String? _decision = widget.initialDecision;

  void _decide(String label, String msg) {
    if (_decision != null) return;
    setState(() => _decision = label);
    widget.onDecision?.call(label, msg);
    _adminToast(context, msg);
  }

  @override
  Widget build(BuildContext context) {
    final decided = _decision != null;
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
              'الشكاوى المفتوحة',
              style: TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              'مراجعة بالأدلة وقرار موضح للطرفين — بيانات معاينة',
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
          Row(
            children: [
              Icon(PhosphorIcons.scales(PhosphorIconsStyle.duotone),
                  size: 20, color: PandaColors.deep),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'الشكاوى المفتوحة',
                  style: TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 18,
                    height: 1.45,
                    fontWeight: FontWeight.w800,
                    color: PandaColors.ink,
                  ),
                ),
              ),
              _adminPill(
                  decided ? 'نقص العدد بعد قرارك (معاينة)' : '4 شكاوى', 'warn'),
            ],
          ),
          const SizedBox(height: 13),
          Opacity(
            opacity: decided ? 0.72 : 1,
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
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
                              PhosphorIcons.warningCircle(
                                  PhosphorIconsStyle.duotone),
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
                        _adminPill(_decision ?? 'تنتظر قرارك',
                            _decision == 'استرجع حق الزبون' ? 'ok' : 'warn'),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Row(
                      children: [
                        Expanded(
                          child: HoldToConfirmButton(
                            label: 'استرجع حق الزبون',
                            icon: PhosphorIcons.arrowCounterClockwise(
                                PhosphorIconsStyle.duotone),
                            height: 46,
                            backgroundColor: PandaColors.deep,
                            fillColor: PandaColors.sky,
                            onConfirmed: decided
                                ? null
                                : () => _decide(
                                      'استرجع حق الزبون',
                                      'استرجعت حق الزبون في طلب #P-0910 (معاينة) — المبلغ رجع لمحفظته والمنتج يرجع لمتجره.',
                                    ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: HoldToConfirmButton(
                            label: 'ارفض الشكوى',
                            icon: PhosphorIcons.x(PhosphorIconsStyle.duotone),
                            height: 46,
                            backgroundColor: PandaColors.grey100,
                            foregroundColor: PandaColors.ink,
                            fillColor: PandaColors.softBlue,
                            onConfirmed: decided
                                ? null
                                : () => _decide(
                                      'قرارك: رفض / إبقاء',
                                      'سجلنا قرارك على الشكوى (معاينة) — القرار يوصل للطرفين بكلام واضح.',
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'كل اعتماد أو رفض أو إيقاف أو استرجاع يتأكد بالضغط المطوّل وينسجل في سجل تدقيق الإدارة بوقته وسببه الظاهر. إدارة الإنتاج على لوحة ويب منفصلة — هذي الشاشة في Flutter للمعاينة والفحص بس.',
            style:
                TextStyle(fontSize: 13, height: 1.75, color: Color(0xFF405767)),
          ),
        ],
      ),
    );
  }
}

/// Suspend a store (preview performance cards): the three preview
/// stores, hold 1.8s to suspend temporarily, state shown on the card.
class SuspendStoreScreen extends StatefulWidget {
  const SuspendStoreScreen({super.key, this.initialStore});
  final String? initialStore;
  @override
  State<SuspendStoreScreen> createState() => _SuspendStoreScreenState();
}

class _SuspendStoreScreenState extends State<SuspendStoreScreen> {
  static const _stores = <(String, String, String, String)>[
    (
      'متجر النور للإلكترونيات',
      'موثّق منذ مارس 2025 · 1,284 طلب مكتمل · تقييم 4.8',
      'تسليم في الوقت 96%',
      'نشط'
    ),
    (
      'دار الأناقة',
      'موثّقة منذ يونيو 2025 · 860 طلب مكتمل · تقييم 4.7',
      'تسليم في الوقت 91%',
      'نشط'
    ),
    (
      'بيت النور',
      'متجر جديد موثّق · 64 طلب مكتمل · تقييم 4.6',
      'تسليم في الوقت 78%',
      'تحت المتابعة'
    ),
  ];
  late String _store = widget.initialStore ?? _stores.first.$1;
  final _suspended = <String>{};

  @override
  Widget build(BuildContext context) {
    final selected = _stores.firstWhere((s) => s.$1 == _store);
    final suspended = _suspended.contains(_store);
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
              'إيقاف متجر',
              style: TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              'إيقاف مؤقت بالضغط المطوّل — بيانات معاينة',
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
          const Text(
            'أداء كل متجر',
            style: TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 18,
              height: 1.45,
              fontWeight: FontWeight.w800,
              color: PandaColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          choiceChips(_stores.map((s) => s.$1).toList(), _store,
              (v) => setState(() => _store = v)),
          const SizedBox(height: 16),
          Opacity(
            opacity: suspended ? 0.72 : 1,
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 5,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    selected.$1,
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
                                selected.$2,
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    height: 1.7,
                                    color: PandaColors.grey500),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _adminPill(
                          suspended ? 'موقوف مؤقتاً' : selected.$4,
                          suspended || selected.$4 == 'تحت المتابعة'
                              ? 'warn'
                              : 'ok',
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    _adminPill(selected.$3,
                        selected.$4 == 'تحت المتابعة' ? 'warn' : 'sky'),
                    const SizedBox(height: 11),
                    HoldToConfirmButton(
                      label: 'إيقاف المتجر مؤقتاً',
                      icon:
                          PhosphorIcons.pauseCircle(PhosphorIconsStyle.duotone),
                      height: 46,
                      backgroundColor: const Color(0xFFFFE9E9),
                      foregroundColor: PandaColors.badgeRed,
                      fillColor: const Color(0xFFFFC9C9),
                      onConfirmed: suspended
                          ? null
                          : () {
                              setState(() => _suspended.add(_store));
                              _adminToast(context,
                                  'أوقفت $_store مؤقتاً (معاينة) — منتجاته ما تظهرش لين يتصلح وضعه.');
                            },
                    ),
                    if (suspended) ...[
                      const SizedBox(height: 10),
                      Text(
                        'أوقفت $_store مؤقتاً (معاينة) — منتجاته ما تظهرش لين يتصلح وضعه.',
                        style: const TextStyle(
                            fontSize: 13,
                            height: 1.7,
                            color: PandaColors.grey700),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'كل اعتماد أو رفض أو إيقاف أو استرجاع يتأكد بالضغط المطوّل وينسجل في سجل تدقيق الإدارة بوقته وسببه الظاهر. إدارة الإنتاج على لوحة ويب منفصلة — هذي الشاشة في Flutter للمعاينة والفحص بس.',
            style:
                TextStyle(fontSize: 13, height: 1.75, color: Color(0xFF405767)),
          ),
        ],
      ),
    );
  }
}

/// Courier delivery-failure form: reason + photo + note, hold ->
/// parcel returns to the same store (state shown to courier).
Future<void> deliveryFailureSheet(BuildContext context,
    {required VoidCallback onConfirmed}) {
  String? reason;
  final note = TextEditingController();
  var photo = false;
  var done = false;
  String? error;
  return demoSheet(
    context,
    StatefulBuilder(builder: (sheet, setSheet) {
      if (done) {
        return Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(PhosphorIcons.arrowCounterClockwise(),
              size: 52, color: PandaColors.deep),
          const SizedBox(height: 12),
          sheetTitle(sheet, 'الطرد يرجع للمتجر نفسه',
              'سجلنا سبب تعذّر التسليم، ورجّع الطرد لمتجر التقنية — بيانات معاينة'),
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
            sheetTitle(
                sheet, 'تعذّر التسليم', 'اختر السبب، والطرد يرجع للمتجر نفسه'),
            choiceChips(
                [
                  'الزبون ما ردش',
                  'العنوان غلط',
                  'الزبون رفض الاستلام',
                  'مكان مقفل'
                ],
                reason,
                (v) => setSheet(() {
                      reason = v;
                      error = null;
                    })),
            const SizedBox(height: 12),
            demoField(note, 'ملاحظة (اختيارية)', maxLines: 2),
            OutlinedButton.icon(
              onPressed: () async {
                final ok = await attachPhotoSheet(sheet, 'صورة مكان التسليم');
                if (ok) setSheet(() => photo = true);
              },
              icon: Icon(PhosphorIcons.camera()),
              label: Text(photo ? 'الصورة مرفقة' : 'صوّر مكان التسليم'),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error!, style: const TextStyle(color: PandaColors.badgeRed)),
            ],
            const SizedBox(height: 14),
            HoldToConfirmButton(
              label: 'أكد تعذّر التسليم — اضغط مطولاً',
              icon: PhosphorIcons.warning(),
              backgroundColor: PandaColors.badgeRed,
              onConfirmed: () {
                if (reason == null) {
                  setSheet(() => error = 'اختر سبب تعذّر التسليم');
                  return;
                }
                onConfirmed();
                setSheet(() => done = true);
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
