import 'dart:ui';

import 'package:flutter/material.dart';
import '../l10n.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import 'cart_screen.dart';
import 'messages_screen.dart';
import 'search_screen.dart';

/// Product details — element-for-element match with the approved ATLAS
/// preview (`#v-product`): back header, big thumb with discount/heart/
/// «ابحث عن المشابه», name, verified store line, rating/sold/tags,
/// description, quantity price tiers, store coupon row, colour and
/// wrapping chips, engraving field, quantity + total, add-to-cart,
/// ask-the-store, compare-across-stores row, price-watch row and the
/// order-protection box. Normal actions are one tap (Hamza, 2026-12-30).
/// TODO(codex): pricing_rules / quantity_price_tiers computed server-side;
/// the client only displays the returned snapshot. Demo data labelled.
class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.product, this.heroTag});

  final Product product;

  /// Shared-element tag from the tapped card, when it had one.
  final String? heroTag;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  int _colorIdx = 0;
  int _wrapIdx = 0;
  static const _colorAdds = [0, 0, 15];
  static const _wrapAdds = [0, 10];
  int get _colorAdd => _colorAdds[_colorIdx];
  int get _wrapAdd => _wrapAdds[_wrapIdx];
  int _quantity = 1;
  bool _wish = false;
  bool _priceWatch = false;
  final _engrave = TextEditingController();

  // Preview tiers: 349 (1–2) / 319 (3–9) / 289 (10+, wholesale), scaled
  // to the product's demo price so every product keeps the same pattern.
  int get _tier1 => widget.product.price.round();
  int get _tier2 => (widget.product.price * 319 / 349).round();
  int get _tier3 => (widget.product.price * 289 / 349).round();
  int get _unit => _quantity >= 10
      ? _tier3
      : _quantity >= 3
          ? _tier2
          : _tier1;
  int get _total => (_unit + _colorAdd + _wrapAdd) * _quantity;

  @override
  void dispose() {
    _engrave.dispose();
    super.dispose();
  }

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
      );

  void _openSimilar() => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SimilarScreen()),
      );

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final store = DemoData.stores.firstWhere(
      (s) => s.name == p.storeName,
      orElse: () => DemoData.stores.first,
    );
    var i = 0;
    Widget step(Widget child) => StaggeredEntrance(index: i++, child: child);

    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 122),
          children: [
            // vhead: back circle + «تفاصيل المنتج»
            step(Row(
              children: [
                _CircleButton(
                  icon: backArrowIcon(),
                  tooltip: tr('رجوع'),
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 10),
                Text(tr('تفاصيل المنتج'),
                    style:
                        TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
              ],
            )),
            const SizedBox(height: 12),
            // bigthumb 238, radius 22, soft gradient, duotone icon 112.
            // Not staggered: the hero flight is this block's entrance.
            Container(
              height: 238,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [PandaColors.softBlue, Colors.white],
                ),
                boxShadow: _sh1,
              ),
              child: Stack(
                children: [
                  Center(
                    child: widget.heroTag == null
                        ? Image.network(
                            p.imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 238,
                            errorBuilder: (a, b, c) => Icon(p.icon,
                                size: 112, color: PandaColors.deep),
                          )
                        : Hero(
                            tag: widget.heroTag!,
                            child: Image.network(
                              p.imageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 238,
                              errorBuilder: (a, b, c) => Icon(p.icon,
                                  size: 112, color: PandaColors.deep),
                            ),
                          ),
                  ),
                  if (p.discountPercent > 0)
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: PandaColors.badgeRed,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('-${p.discountPercent}%',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800)),
                      ),
                    ),
                  PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: _GlassCircle(
                      icon: _wish
                          ? PhosphorIcons.heart(PhosphorIconsStyle.fill)
                          : PhosphorIcons.heart(),
                      color: _wish ? PandaColors.badgeRed : PandaColors.grey700,
                      tooltip: tr('المفضلة'),
                      onTap: () => setState(() => _wish = !_wish),
                    ),
                  ),
                  PositionedDirectional(
                    bottom: 12,
                    end: 12,
                    child: _GlassPill(
                      icon: PhosphorIcons.scan(),
                      label: tr('ابحث عن المشابه'),
                      onTap: _openSimilar,
                    ),
                  ),
                ],
              ),
            ),
            step(Text(p.name,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w900, height: 1.5))),
            step(Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'من '),
                  TextSpan(
                      text: store.name,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  TextSpan(
                      text:
                          ' · موثّق · تقييم ${store.rating} (${store.ratingCount})'),
                ]),
                style: const TextStyle(
                    fontSize: 12.5, color: PandaColors.grey500, height: 1.75),
              ),
            )),
            step(Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Wrap(
                spacing: 4,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                      size: 13, color: PandaColors.amber),
                  Text('${p.rating}',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800)),
                  Text('(${store.ratingCount} تقييم) · انباع ${p.sold}+',
                      style: const TextStyle(
                          fontSize: 13, color: PandaColors.grey500)),
                  const SizedBox(width: 4),
                  _Tag(tr('اختيار ATLAS'),
                      bg: PandaColors.ink, fg: PandaColors.sky),
                  if (p.freeShipping)
                    const _Tag('توصيل مجاني',
                        bg: PandaColors.okBg, fg: PandaColors.success),
                ],
              ),
            )),
            step(Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text:
                          'بطارية تدوم 40 ساعة، بلوتوث 5.3، ومقاومة لرذاذ الماء. '
                          'اختر اللون والتغليف والسعر يتحدث فوراً. '),
                ]),
                style: const TextStyle(
                    fontSize: 14, height: 1.85, color: PandaColors.grey700),
              ),
            )),
            step(const _OptLabel('أسعار الكمية — كل ما زادت نقص السعر')),
            step(Row(
              children: [
                _Tier(price: _tier1, label: 'قطعة – قطعتان'),
                const SizedBox(width: 8),
                _Tier(price: _tier2, label: '3 – 9 قطع'),
                const SizedBox(width: 8),
                _Tier(price: _tier3, label: '10 قطع فأكثر · جملة'),
              ],
            )),
            step(const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'السعر النهائي يبان قبل الدفع، بلا أي زيادة بعد التأكيد.',
                style: TextStyle(
                    fontSize: 12.5, color: PandaColors.grey500, height: 1.75),
              ),
            )),
            SizedBox(height: 14),
            step(_RowCard(
              icon: PhosphorIcons.ticket(PhosphorIconsStyle.duotone),
              title: tr('كوبون المتجر'),
              subtitle: 'يُخصم من طلبك الجاي',
              pill: tr('اجمعه'),
              onTap: () => _toast('انضاف كوبون المتجر لحسابك.'),
            )),
            step(_OptLabel(tr('اللون'))),
            step(_Chips(
              options: [
                (tr('أسود'), 0),
                (tr('أبيض'), 0),
                ('أزرق سماوي +15', 15)
              ],
              selectedIndex: _colorIdx,
              onPick: (idx) => setState(() => _colorIdx = idx),
            )),
            step(_OptLabel(tr('التغليف'))),
            step(_Chips(
              options: const [('عادي', 0), ('هدية مع بطاقة +10', 10)],
              selectedIndex: _wrapIdx,
              onPick: (idx) => setState(() => _wrapIdx = idx),
            )),
            const SizedBox(height: 16),
            step(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 7),
                  child: Text('نقش اسم على العلبة (اختياري)',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: PandaColors.grey700)),
                ),
                TextField(
                  controller: _engrave,
                  decoration: InputDecoration(
                    hintText: 'مثال: هدية لحمزة',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                          color: PandaColors.border, width: 1.5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                          color: PandaColors.border, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide:
                          const BorderSide(color: PandaColors.deep, width: 2),
                    ),
                  ),
                ),
              ],
            )),
            const SizedBox(height: 18),
            step(Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: PandaColors.border, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _QtyButton(
                        icon: PhosphorIcons.minus(),
                        tooltip: 'نقص الكمية',
                        onTap: () => setState(
                            () => _quantity = (_quantity - 1).clamp(1, 99)),
                      ),
                      SizedBox(
                        width: 30,
                        child: Text('$_quantity',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800)),
                      ),
                      _QtyButton(
                        icon: PhosphorIcons.plus(),
                        tooltip: 'زيد الكمية',
                        onTap: () => setState(
                            () => _quantity = (_quantity + 1).clamp(1, 99)),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(tr('المجموع'),
                        style: TextStyle(
                            fontSize: 11.5, color: PandaColors.grey500)),
                    Text('$_total د.ل',
                        style: const TextStyle(
                            fontSize: 21, fontWeight: FontWeight.w900)),
                  ],
                ),
              ],
            )),
            const SizedBox(height: 16),
            step(_Btn(
              icon: PhosphorIcons.shoppingCart(),
              label: tr('زيد للعربة'),
              filled: true,
              onTap: () {
                _toast('انضافت للعربة.');
                Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const CartScreen()));
              },
            )),
            const SizedBox(height: 9),
            step(_Btn(
              icon: PhosphorIcons.chatCircle(),
              label: 'اسأل فريق المتجر أو فاوض على السعر',
              filled: false,
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => ChatScreen(store: store.name))),
            )),
            const SizedBox(height: 11),
            step(_RowCard(
              icon: PhosphorIcons.scan(PhosphorIconsStyle.duotone),
              title: tr('نفس المنتج عند متاجر ثانية'),
              subtitle: '4 متاجر موثقة · يبدأ من 329 د.ل · قارن السعر والتوصيل',
              pill: tr('قارن'),
              onTap: _openSimilar,
            )),
            step(_RowCard(
              icon: PhosphorIcons.bell(PhosphorIconsStyle.duotone),
              title: _priceWatch
                  ? 'تنبيه انخفاض السعر مفعّل'
                  : tr('نبّهني لو نقص السعر'),
              subtitle: _priceWatch
                  ? 'بنبعثولك تنبيه أول ما ينقص عن $_tier1 د.ل — اضغط للإلغاء'
                  : 'نبعثولك تنبيه أول ما ينقص عن $_tier1 د.ل',
              pill: _priceWatch ? 'مفعّل' : 'فعّل التنبيه',
              pillOk: _priceWatch,
              onTap: () {
                setState(() => _priceWatch = !_priceWatch);
                _toast(_priceWatch
                    ? 'تمام، بننبهك أول ما ينقص سعر السماعات.'
                    : 'انلغى تنبيه انخفاض السعر.');
              },
            )),
            step(Container(
              margin: const EdgeInsets.only(top: 7),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: PandaColors.softBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
                      size: 24, color: PandaColors.deep),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        const TextSpan(
                            text: 'حماية طلب: ',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        const TextSpan(
                            text:
                                'لو وصلك غير اللي طلبته، تقدر تفتح شكوى وتسترجع حقك. '),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: GestureDetector(
                            onTap: () => _toast('حقك محفوظ داخل التطبيق.'),
                            child: Text(tr('اعرف حمايتك بالتفصيل'),
                                style: TextStyle(
                                    color: PandaColors.deep,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5)),
                          ),
                        ),
                      ]),
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.75,
                          color: PandaColors.grey700),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}

const _sh1 = [
  BoxShadow(color: Color(0x0D0C0E12), blurRadius: 2, offset: Offset(0, 1)),
  BoxShadow(color: Color(0x0F0A6C8F), blurRadius: 14, offset: Offset(0, 4)),
];

class _CircleButton extends StatelessWidget {
  const _CircleButton(
      {required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 0,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Container(
              width: 44,
              height: 44,
              decoration:
                  const BoxDecoration(shape: BoxShape.circle, boxShadow: _sh1),
              child: Icon(icon, size: 20),
            ),
          ),
        ),
      );
}

class _GlassCircle extends StatelessWidget {
  const _GlassCircle(
      {required this.icon,
      required this.color,
      required this.tooltip,
      required this.onTap});
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Material(
              color: Colors.white.withValues(alpha: .85),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(icon, size: 19, color: color)),
              ),
            ),
          ),
        ),
      );
}

class _GlassPill extends StatelessWidget {
  const _GlassPill(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Material(
            color: Colors.white.withValues(alpha: .62),
            child: InkWell(
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 17, color: PandaColors.deep),
                    const SizedBox(width: 7),
                    Text(label,
                        style: const TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {required this.bg, required this.fg});
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
        child: Text(label,
            style: TextStyle(
                fontSize: 10.5, fontWeight: FontWeight.w700, color: fg)),
      );
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, {this.ok = false});
  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
        decoration: BoxDecoration(
          color: ok ? PandaColors.okBg : PandaColors.softBlue,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: ok ? PandaColors.success : PandaColors.deep)),
      );
}

class _OptLabel extends StatelessWidget {
  const _OptLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 9),
        child: Text(label,
            style:
                const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
      );
}

class _Tier extends StatelessWidget {
  const _Tier({required this.price, required this.label});
  final int price;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
          decoration: BoxDecoration(
            color: PandaColors.softBlue,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Column(
            children: [
              Text('$price د.ل',
                  style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: PandaColors.deep)),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 11, color: PandaColors.grey700)),
            ],
          ),
        ),
      );
}

class _RowCard extends StatelessWidget {
  const _RowCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.pill,
    required this.onTap,
    this.pillOk = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String pill;
  final VoidCallback onTap;
  final bool pillOk;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: _sh1,
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: PandaColors.softBlue,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, size: 22, color: PandaColors.deep),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(children: [
                            TextSpan(text: title),
                          ]),
                          style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              height: 1.55),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(subtitle,
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  color: PandaColors.grey500,
                                  height: 1.6)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _Pill(pill, ok: pillOk),
                ],
              ),
            ),
          ),
        ),
      );
}

class _Chips extends StatelessWidget {
  const _Chips(
      {required this.options,
      required this.selectedIndex,
      required this.onPick});
  final List<(String, int)> options;
  final int selectedIndex;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var idx = 0; idx < options.length; idx++)
            Material(
              color: idx == selectedIndex ? PandaColors.ink : Colors.white,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => onPick(idx),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: idx == selectedIndex
                        ? null
                        : Border.all(color: PandaColors.border, width: 1),
                  ),
                  child: Text(options[idx].$1,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: idx == selectedIndex
                              ? Colors.white
                              : PandaColors.grey700)),
                ),
              ),
            ),
        ],
      );
}

class _QtyButton extends StatelessWidget {
  const _QtyButton(
      {required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 40, height: 40, child: Icon(icon, size: 18)),
        ),
      );
}

class _Btn extends StatelessWidget {
  const _Btn(
      {required this.icon,
      required this.label,
      required this.filled,
      required this.onTap});
  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: filled ? PandaColors.deep : Colors.white,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: filled
                  ? null
                  : Border.all(color: PandaColors.border, width: 1.5),
              boxShadow: _sh1,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon,
                    size: 20, color: filled ? Colors.white : PandaColors.ink),
                const SizedBox(width: 8),
                Text(label,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: filled ? Colors.white : PandaColors.ink)),
              ],
            ),
          ),
        ),
      );
}
