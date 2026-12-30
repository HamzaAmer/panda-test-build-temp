import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'gaps.dart';
import 'store_screen.dart';

/// Product details: customization, quantity price tiers (Alibaba pattern),
/// instant total, similar products («ابحث عن المشابه»), store entry.
/// TODO(codex): pricing_rules / quantity_price_tiers computed server-side;
/// the client only displays the returned snapshot.
class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  String _color = 'أسود';
  int _quantity = 1;
  bool _giftWrap = false;
  bool _priceAlert = false;
  bool _couponClaimed = false;

  static const _tiers = <(int, double)>[
    (1, 1.0),
    (10, 0.92),
    (50, 0.85),
    (100, 0.78),
  ];

  double get _unitPrice {
    var factor = 1.0;
    for (final (minQty, f) in _tiers) {
      if (_quantity >= minQty) factor = f;
    }
    return widget.product.price * factor;
  }

  double get _total => _unitPrice * _quantity + (_giftWrap ? 10 : 0);

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final store = DemoData.stores.firstWhere(
      (s) => s.name == p.storeName,
      orElse: () => DemoData.stores.first,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل المنتج'),
        actions: [
          IconButton(
            tooltip: 'ابحث عن المشابه',
            // TODO(codex): similar products from the same image index.
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => ProductListScreen(
                        title: 'ابحث عن المشابه',
                        note: 'الأقرب شكلاً لـ«${p.name}» — بيانات معاينة',
                        products: DemoData.products
                            .where((o) => o.id != p.id)
                            .toList()))),
            icon: Icon(PhosphorIcons.images()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Container(
            height: 280,
            color: p.tint,
            child: Image.network(p.imageUrl, fit: BoxFit.cover, width: double.infinity, errorBuilder: (a, b, c) => Icon(p.icon, size: 130, color: PandaColors.deep)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (p.sponsored)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Chip(label: Text('إعلان')),
                  ),
                Text(p.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                        size: 17, color: PandaColors.amber),
                    const SizedBox(width: 4),
                    Text('${p.rating} · انباع ${p.sold}'),
                    const SizedBox(width: 12),
                    if (p.freeShipping)
                      const Text('شحن مجاني',
                          style: TextStyle(color: PandaColors.success)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('${_unitPrice.toStringAsFixed(0)} د.ل',
                        style: priceStyle(size: 28)),
                    const SizedBox(width: 8),
                    Text('${p.oldPrice.toStringAsFixed(0)} د.ل',
                        style: const TextStyle(
                          color: PandaColors.mutedText,
                          decoration: TextDecoration.lineThrough,
                        )),
                    const SizedBox(width: 8),
                    Text('-${p.discountPercent}%',
                        style: const TextStyle(
                            color: PandaColors.badgeRed,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 18),
                const Text('اللون',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['أسود', 'أبيض', 'أزرق']
                      .map(
                        (c) => ChoiceChip(
                          label: Text(c),
                          selected: _color == c,
                          onSelected: (_) => setState(() => _color = c),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 18),
                const Text('أسعار الكمية',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: _tiers.map((tier) {
                      final (minQty, factor) = tier;
                      final active = _quantity >= minQty &&
                          (_tiers.last == tier ||
                              _quantity <
                                  _tiers[_tiers.indexOf(tier) + 1].$1);
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          active
                              ? PhosphorIcons.checkCircle(
                                  PhosphorIconsStyle.fill)
                              : PhosphorIcons.circle(),
                          color: PandaColors.deep,
                        ),
                        title: Text('$minQty+ قطعة'),
                        trailing: Text(
                          '${(p.price * factor).toStringAsFixed(0)} د.ل / قطعة',
                          style: priceStyle(size: 14),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text('الكمية',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    const Spacer(),
                    IconButton(
                      tooltip: 'نقص',
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                      icon: Icon(PhosphorIcons.minus()),
                    ),
                    Text('$_quantity', style: priceStyle(size: 18)),
                    IconButton(
                      tooltip: 'زيد',
                      onPressed: () => setState(() => _quantity++),
                      icon: Icon(PhosphorIcons.plus()),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تغليف هدية (+10 د.ل)'),
                  value: _giftWrap,
                  onChanged: (v) => setState(() => _giftWrap = v),
                ),
                const Divider(),
                Row(
                  children: [
                    const Text('المجموع',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    const Spacer(),
                    Text('${_total.toStringAsFixed(0)} د.ل',
                        style: priceStyle(size: 22)),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'السعر النهائي يتأكد عند الدفع داخل التطبيق. '
                  'كل طلبية يجهزها المتجر ويغلفها عنده والمندوب يستلمها منه مباشرة، وعندك حق '
                  'الشكوى والاسترجاع لو صارت مشكلة.',
                  style: TextStyle(fontSize: 13, color: PandaColors.mutedText),
                ),
                const SizedBox(height: 18),
                Card(
                  child: ListTile(
                    leading: Icon(
                        PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
                        size: 32,
                        color: PandaColors.deep),
                    title: Text(store.name),
                    subtitle: Text(store.isNew
                        ? 'متجر جديد'
                        : 'تقييم ${store.rating} · ${store.responseLabel}'),
                    trailing: const VerifiedBadge(compact: true),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => StoreScreen(store: store),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  FilterChip(
                    avatar: Icon(PhosphorIcons.bell(), size: 16),
                    label: Text(_priceAlert
                        ? 'تنبيه انخفاض السعر مفعّل'
                        : 'نبّهني لو انخفض السعر'),
                    selected: _priceAlert,
                    onSelected: (v) => setState(() => _priceAlert = v),
                  ),
                  FilterChip(
                    avatar: Icon(PhosphorIcons.ticket(), size: 16),
                    label: Text(_couponClaimed
                        ? 'كوبون المتجر مفعّل في العربة'
                        : 'كوبون متجر: PANDA10'),
                    selected: _couponClaimed,
                    onSelected: (v) =>
                        setState(() => _couponClaimed = v),
                  ),
                ]),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        // TODO(codex): add to grouped cart (per-store orders).
                        onPressed: () => addToCartSheet(context, p,
                            quantity: _quantity,
                            color: _color,
                            total: _total),
                        icon: Icon(PhosphorIcons.shoppingCart()),
                        label: const Text('ضيف للعربة'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: HoldToConfirmButton(
                        label: 'اشري توا — اضغط مطولاً',
                        icon: PhosphorIcons.lightning(
                            PhosphorIconsStyle.fill),
                        // TODO(codex): checkout — no real payment until the
                        // provider is decided in writing + legal review.
                        onConfirmed: () => buyNowSheet(context, p,
                            quantity: _quantity, total: _total),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'منتجات مشابهة'),
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: DemoData.products.length,
              separatorBuilder: (a, b) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final other = DemoData.products[i];
                return SizedBox(
                  width: 160,
                  child: ProductCard(
                    product: other,
                    onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => ProductScreen(product: other),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
