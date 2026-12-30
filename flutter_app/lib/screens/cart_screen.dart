import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'additions.dart';
import 'gaps.dart';

/// Cart grouped by store + unified checkout (one payment creates one
/// order per store) + free-shipping progress (Temu pattern).
/// TODO(codex): cart/checkout against Supabase; NO real payment until the
/// provider is decided in writing and legal review is done.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final Map<String, int> _quantities = {'p1': 1, 'p4': 1, 'p6': 2};
  final _coupon = TextEditingController();
  double _discount = 0;
  String? _couponMsg;

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  static const _freeShippingThreshold = 200.0;

  List<Product> get _items => DemoData.products
      .where((p) => (_quantities[p.id] ?? 0) > 0)
      .toList();

  double get _subtotal => _items.fold(
        0,
        (sum, p) => sum + p.price * (_quantities[p.id] ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return EmptyState(
        icon: PhosphorIcons.shoppingCart(),
        title: 'عربتك فاضية',
        message: 'تصفح العروض وضيف اللي يعجبك.',
      );
    }
    final byStore = <String, List<Product>>{};
    for (final p in _items) {
      byStore.putIfAbsent(p.storeName, () => []).add(p);
    }
    final remaining = (_freeShippingThreshold - _subtotal).clamp(0, 99999);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      children: [
        Text('العربة', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(PhosphorIcons.truck(PhosphorIconsStyle.duotone),
                        color: PandaColors.deep),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        remaining > 0
                            ? 'زيد ${remaining.toStringAsFixed(0)} د.ل ويصير الشحن مجاني'
                            : 'مبروك — شحنك مجاني',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: (_subtotal / _freeShippingThreshold).clamp(0, 1),
                  color: PandaColors.deep,
                  backgroundColor: PandaColors.softBlue,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                ),
              ],
            ),
          ),
        ),
        for (final entry in byStore.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
            child: Row(
              children: [
                Icon(PhosphorIcons.storefront(), color: PandaColors.deep),
                const SizedBox(width: 8),
                Text(entry.key,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                const VerifiedBadge(compact: true),
              ],
            ),
          ),
          ...entry.value.map((p) => _cartRow(context, p)),
        ],
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _row('المجموع الفرعي', '${_subtotal.toStringAsFixed(0)} د.ل'),
                if (_discount > 0)
                  _row('خصم الكوبون', '-${_discount.toStringAsFixed(0)} د.ل'),
                _row('التوصيل',
                    remaining > 0 ? 'يظهر قبل التأكيد' : 'مجاني'),
                const Divider(),
                _row('المجموع',
                    '${(_subtotal - _discount).toStringAsFixed(0)} د.ل',
                    bold: true),
                const SizedBox(height: 8),
                const Text(
                  'دفعة وحدة، وطلبية منفصلة لكل متجر يجهزها ويغلفها عنده، '
                  'والمندوب يستلمها من المتجر طول قبل التوصيل.',
                  style: TextStyle(fontSize: 12, color: PandaColors.mutedText),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('عندك كوبون؟',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                        child: TextField(
                      controller: _coupon,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(
                          hintText: 'PANDA10',
                          border: OutlineInputBorder()),
                    )),
                    const SizedBox(width: 10),
                    FilledButton.tonal(
                        onPressed: () => setState(() {
                              final code =
                                  _coupon.text.trim().toUpperCase();
                              if (code == 'PANDA10') {
                                _discount =
                                    (_subtotal * 0.10).clamp(0, 30);
                                _couponMsg =
                                    'تفعّل الكوبون: خصم ${_discount.toStringAsFixed(0)} د.ل';
                              } else if (code == 'TRIPOLI') {
                                _discount = 15;
                                _couponMsg =
                                    'تفعّل الكوبون: توصيل مجاني داخل طرابلس';
                              } else {
                                _discount = 0;
                                _couponMsg =
                                    'الكوبون مش صحيح — جرّب PANDA10 (بيانات معاينة)';
                              }
                            }),
                        child: const Text('فعّل')),
                  ]),
                  if (_couponMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(_couponMsg!,
                        style: TextStyle(
                            color: _discount > 0
                                ? PandaColors.success
                                : PandaColors.badgeRed)),
                  ],
                ]),
          ),
        ),
        const SizedBox(height: 16),
        const CheckoutExtrasSection(),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => _checkoutSheet(context),
          icon: Icon(PhosphorIcons.lock()),
          label: const Text('إتمام الشراء داخل التطبيق'),
        ),
      ],
    );
  }

  Widget _cartRow(BuildContext context, Product p) {
    final qty = _quantities[p.id] ?? 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(p.imageUrl, width: 52, height: 52, fit: BoxFit.cover, errorBuilder: (a, b, c) => Icon(p.icon, size: 38, color: PandaColors.deep))),
        title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${p.price.toStringAsFixed(0)} د.ل',
            style: priceStyle(size: 14)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'احذف من العربة',
              onPressed: () =>
                  setState(() => _quantities[p.id] = 0),
              icon: Icon(PhosphorIcons.trash()),
            ),
            IconButton(
              tooltip: 'نقص',
              onPressed: () =>
                  setState(() => _quantities[p.id] = qty - 1),
              icon: Icon(PhosphorIcons.minus()),
            ),
            Text('$qty', style: priceStyle(size: 15)),
            IconButton(
              tooltip: 'زيد',
              onPressed: () =>
                  setState(() => _quantities[p.id] = qty + 1),
              icon: Icon(PhosphorIcons.plus()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
          const Spacer(),
          Flexible(child: Text(value, maxLines: 1, softWrap: false, style: priceStyle(size: bold ? 19 : 15))),
        ],
      ),
    );
  }

  void _checkoutSheet(BuildContext context) {
    // Payment methods are design only until provider + legal review.
    const methods = ['بطاقة معاملات', 'سداد', 'إدفعلي', 'موبي كاش', 'محفظة PANDA'];
    var method = methods.first;
    final total = _subtotal - _discount;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => Padding(
          padding: const EdgeInsets.all(12),
          child: GlassSurface(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الدفع داخل التطبيق',
                      style: Theme.of(sheet).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  const Text(
                    'الدفع والكلام داخل التطبيق بس، باش طلبك يقعد محمي '
                    'وتقدر تشتكي وتسترجع لو صارت مشكلة. — بيانات معاينة',
                  ),
                  const SizedBox(height: 8),
                  Text('المجموع: ${total.toStringAsFixed(0)} د.ل',
                      style: priceStyle(size: 20)),
                  const SizedBox(height: 10),
                  for (final m in methods)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(PhosphorIcons.creditCard()),
                      title: Text(m),
                      trailing: Icon(method == m
                          ? PhosphorIcons.checkCircle(
                              PhosphorIconsStyle.fill)
                          : PhosphorIcons.circle()),
                      onTap: () => setSheet(() => method = m),
                    ),
                  const SizedBox(height: 12),
                  // Every confirmation is hold-to-confirm (Hamza 2026-12-30).
                  // TODO(codex): real payment only after provider in writing
                  // + legal review; signed webhook before marking paid.
                  HoldToConfirmButton(
                    label: 'تأكيد الدفع — اضغط مطولاً',
                    icon: PhosphorIcons.lock(),
                    onConfirmed: () {
                      Navigator.of(sheet).pop();
                      openSuccess(context, 'تم استلام طلبك',
                          'دفعت بـ$method داخل التطبيق. دفعة وحدة وطلبية '
                          'منفصلة لكل متجر يجهزها ويغلفها عنده.',
                          actionLabel: 'شوف الفاتورة',
                          onAction: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                  builder: (_) => InvoiceScreen(
                                      orderId: '#PND-4822',
                                      store: 'متاجر العربة',
                                      lines: [
                                        for (final p in _items)
                                          (
                                            p.name,
                                            _quantities[p.id] ?? 0,
                                            p.price *
                                                (_quantities[p.id] ?? 0)
                                          )
                                      ],
                                      delivery: 0))));
                    },
                  ),
                  SizedBox(
                      width: double.infinity,
                      child: TextButton(
                          onPressed: () => Navigator.of(sheet).pop(),
                          child: const Text('إلغاء'))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
