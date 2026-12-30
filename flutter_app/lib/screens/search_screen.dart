import 'dart:async';

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import 'cart_screen.dart';
import 'product_screen.dart';
import 'rfq_screen.dart';
import 'store_screen.dart';

/// Search + filters + image search + similar/compare — element-for-element
/// match with the approved ATLAS preview (`#v-search`, `#v-image-search`,
/// `#v-similar`, including the review-pass type sizes): back header, pill
/// search bar with camera + «ابحث», hot row, quick tabs, filter panel
/// (sort/store selects, price chips, rating/delivery chips, clear), result
/// note, product grid, honest empty state; image search camera/upload
/// gradient cards, idle/loading/results/error states; similar compare
/// cards across verified stores + similar grid. Every action is one tap
/// (Hamza, 2026-12-30) — no hold here. Demo data labelled «معاينة».
/// TODO(codex): server search/filters (same rules for every store,
/// sponsored slots labelled «إعلان» and never inside natural ranking),
/// image search + similar on the platform's own model, customer photo
/// private and auto-deleted, never sent to a third party.

const _g700 = Color(0xFF22313E); // review-pass --g700
const _g500 = Color(0xFF3F5566); // review-pass --g500
const _note = Color(0xFF405767);
const _sh1 = [
  BoxShadow(color: Color(0x0D0C0E12), blurRadius: 2, offset: Offset(0, 1)),
  BoxShadow(color: Color(0x0F0A6C8F), blurRadius: 14, offset: Offset(0, 4)),
];

void _toast(BuildContext context, String msg) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(
    content: Text(msg,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.7)),
    behavior: SnackBarBehavior.floating,
    backgroundColor: const Color(0xEB0C0E12),
    margin: const EdgeInsets.fromLTRB(22, 0, 22, 104),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ));

// ---------------------------------------------------------------------------
// Preview demo data (PRODUCTS / COMPARE in the approved preview, verbatim)
// ---------------------------------------------------------------------------

class _P {
  const _P(this.name, this.store, this.price, this.old, this.icon,
      {this.ad = false,
      required this.rating,
      required this.sold,
      this.choice = false,
      this.ship = false,
      this.isNew = false,
      this.thumb = 1,
      this.tall = false,
      this.short = false});
  final String name;
  final String store;
  final int price;
  final int old;
  final IconData icon;
  final bool ad;
  final String rating;
  final String sold;
  final bool choice;
  final bool ship;
  final bool isNew;
  final int thumb; // preview .thumb.t1..t5
  final bool tall; // .thumb.tall 146
  final bool short; // .thumb.short 98
  int get off => ((1 - price / old) * 100).round();
  double get thumbHeight => tall ? 146 : (short ? 98 : 118);
}

final _products = <_P>[
  _P('سماعات لاسلكية بعزل ضوضاء وبطارية 40 ساعة', 'متجر النور', 349, 560,
      PhosphorIcons.headphones(PhosphorIconsStyle.duotone),
      ad: true,
      rating: '4.8',
      sold: '2,300+',
      choice: true,
      ship: true,
      tall: true),
  _P('حقيبة جلد طبيعي صناعة يدوية', 'دار الأناقة', 220, 320,
      PhosphorIcons.handbag(PhosphorIconsStyle.duotone),
      rating: '4.7', sold: '860+', ship: true, thumb: 3),
  _P('ساعة ذكية بشاشة أموليد ومكالمات بلوتوث', 'متجر النور', 540, 890,
      PhosphorIcons.watch(PhosphorIconsStyle.duotone),
      rating: '4.9', sold: '1,900+', choice: true, thumb: 2, short: true),
  _P('مصباح مكتب ذكي بإضاءة دافئة قابلة للتعديل', 'بيت النور', 95, 150,
      PhosphorIcons.lamp(PhosphorIconsStyle.duotone),
      rating: '4.6', sold: '430+', thumb: 4, tall: true),
  _P('باور بانك 20000 بشحن سريع', 'سوق المدينة', 130, 210,
      PhosphorIcons.batteryCharging(PhosphorIconsStyle.duotone),
      rating: '4.7', sold: '3,100+', ship: true, choice: true, thumb: 5),
  _P('ماكينة إسبريسو منزلية بضغط 15 بار', 'بيت النور', 780, 990,
      PhosphorIcons.coffee(PhosphorIconsStyle.duotone),
      rating: '4.8', sold: '210+', short: true),
  _P('حذاء رياضي خفيف للجري اليومي', 'دار الأناقة', 265, 430,
      PhosphorIcons.sneaker(PhosphorIconsStyle.duotone),
      rating: '4.5', sold: '1,200+', isNew: true, thumb: 3, tall: true),
  _P('عطر شرقي فاخر ثبات طويل', 'متجر الواحة', 180, 260,
      PhosphorIcons.drop(PhosphorIconsStyle.duotone),
      rating: '4.9', sold: '670+', isNew: true, ship: true, thumb: 4),
  _P('لوحة مفاتيح ميكانيكية بإضاءة ملونة', 'متجر النور', 310, 470,
      PhosphorIcons.keyboard(PhosphorIconsStyle.duotone),
      rating: '4.8', sold: '540+', choice: true, thumb: 2, tall: true),
  _P('كرسي مكتب مريح بدعم قطني', 'بيت النور', 620, 840,
      PhosphorIcons.armchair(PhosphorIconsStyle.duotone),
      rating: '4.6', sold: '180+', thumb: 5, short: true),
];

class _Compare {
  const _Compare(
      this.store, this.initial, this.price, this.ship, this.rating, this.meta,
      {this.best = false});
  final String store;
  final String initial;
  final int price;
  final String ship;
  final String rating;
  final String meta;
  final bool best;
}

const _compare = <_Compare>[
  _Compare('سوق المدينة', 'س', 329, 'توصيل 15 د.ل · يوصل خلال 3 أيام', '4.6',
      'موثّق منذ يناير 2025 · 940 طلب مكتمل · تسليم في الوقت 93%',
      best: true),
  _Compare(
      'متجر النور للإلكترونيات',
      'ن',
      349,
      'توصيل مجاني تجريبي · يوصل خلال يومين',
      '4.8',
      'موثّق منذ مارس 2025 · 1,284 طلب مكتمل · تسليم في الوقت 96%'),
  _Compare('بيت النور', 'ب', 365, 'توصيل 10 د.ل · يوصل خلال 4 أيام', '4.6',
      'متجر جديد موثّق · 64 طلب مكتمل · تسليم في الوقت 78%'),
  _Compare('دار الأناقة', 'د', 379, 'توصيل مجاني تجريبي · يوصل خلال يومين',
      '4.7', 'موثّقة منذ يونيو 2025 · 860 طلب مكتمل · تسليم في الوقت 91%'),
];

Store _storeFor(_Compare c) => Store(
      id: c.store,
      name: c.store,
      city: 'طرابلس',
      rating: double.parse(c.rating),
      ratingCount: 0,
      completedOrders: 0,
      onTimePercent: 0,
      responseLabel: 'بيانات معاينة',
      yearsLabel: c.meta,
      recommendationReason: 'بيانات معاينة',
    );

void _openProduct(BuildContext context, _P p) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ProductScreen(
                product: Product(
              id: p.name,
              name: p.name,
              storeName: p.store,
              price: p.price.toDouble(),
              oldPrice: p.old.toDouble(),
              rating: double.parse(p.rating),
              sold: int.parse(p.sold.replaceAll(RegExp(r'[^0-9]'), '')),
              icon: p.icon,
              tint: PandaColors.softBlue,
              imageUrl: '',
              sponsored: p.ad,
              freeShipping: p.ship,
            ))));

// ---------------------------------------------------------------------------
// Shared preview pieces: .vhead / .btn / .chips / .empty / .errbox / .card
// ---------------------------------------------------------------------------

Widget _vhead(BuildContext context, String title, String sub) => Padding(
      padding: const EdgeInsets.fromLTRB(0, 2, 0, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            label: 'رجوع',
            child: InkWell(
              onTap: () => Navigator.of(context).maybePop(),
              customBorder: const CircleBorder(),
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: _sh1),
                child: Icon(PhosphorIcons.arrowRight(),
                    size: 20, color: PandaColors.ink),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        height: 1.35)),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(sub,
                      style: const TextStyle(
                          fontSize: 14, color: _g700, height: 1.75)),
                ),
              ],
            ),
          ),
        ],
      ),
    );

/// Preview .btn (ink) / .btn.sky (deep) / .btn.ghost, .sm variant.
Widget _btn({
  required String label,
  required VoidCallback onTap,
  IconData? icon,
  bool sky = false,
  bool ghost = false,
  bool sm = false,
  bool full = true,
}) {
  final bg = ghost
      ? Colors.white
      : sky
          ? PandaColors.deep
          : PandaColors.ink;
  final fg = ghost ? PandaColors.ink : Colors.white;
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(PandaRadius.pill),
    child: Container(
      width: full ? double.infinity : null,
      constraints: BoxConstraints(minHeight: sm ? 46 : 48),
      padding: EdgeInsets.symmetric(horizontal: sm ? 17 : 22),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        border:
            ghost ? Border.all(color: PandaColors.border, width: 1.5) : null,
        boxShadow: ghost ? null : _sh1,
      ),
      child: Row(
        mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: fg,
                    fontSize: sm ? 14 : 15.5,
                    fontWeight: FontWeight.w800,
                    height: 1.45)),
          ),
        ],
      ),
    ),
  );
}

/// Preview .chips button inside .filterpanel (12.5 / min 38 / pad 8 13),
/// or the larger feed-tab size (14 / min 44 / pad 9 15) when [big].
Widget _chip(String label, bool on, VoidCallback onTap,
    {IconData? icon, bool big = false}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(PandaRadius.pill),
    child: Container(
      constraints: BoxConstraints(minHeight: big ? 44 : 38),
      padding: big
          ? const EdgeInsets.symmetric(horizontal: 15, vertical: 9)
          : const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: on ? PandaColors.ink : Colors.white,
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        border: on ? null : Border.all(color: PandaColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: big ? 17 : 15, color: on ? Colors.white : _g700),
            const SizedBox(width: 6),
          ],
          Text(label,
              style: TextStyle(
                  fontSize: big ? 14 : 12.5,
                  fontWeight: FontWeight.w700,
                  height: 1.45,
                  color: on ? Colors.white : _g700)),
        ],
      ),
    ),
  );
}

/// Preview .empty (white, radius 22, pad 34 20, duotone icon 52 g300).
Widget _emptyBox({
  required IconData icon,
  required String title,
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: _sh1,
    ),
    child: Column(
      children: [
        Icon(icon, size: 52, color: PandaColors.grey300),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 5),
          child: Text(title,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: _g500, height: 1.75)),
        ),
        if (actionLabel != null && onAction != null)
          _btn(label: actionLabel, sky: true, full: false, onTap: onAction),
      ],
    ),
  );
}

/// Preview .errbox (#FFF5F5, radius 22, pad 30 20, red duotone icon 48).
Widget _errBox({
  required String title,
  required String message,
  required VoidCallback onRetry,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF5F5),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xFFF6D5D5)),
    ),
    child: Column(
      children: [
        Icon(PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
            size: 48, color: PandaColors.badgeRed),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 11, 0, 5),
          child: Text(title,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: _g700, height: 1.75)),
        ),
        _btn(label: 'إعادة المحاولة', full: false, onTap: onRetry),
      ],
    ),
  );
}

const _thumbGradients = <int, (List<Color>, Color)>{
  1: ([PandaColors.softBlue, Colors.white], PandaColors.deep),
  2: ([PandaColors.ink, Color(0xFF14425C)], PandaColors.sky),
  3: ([Color(0xFFFFE9E9), Colors.white], Color(0xFFC62828)),
  4: ([Color(0xFFFFF3D6), Colors.white], PandaColors.warn),
  5: ([PandaColors.okBg, Colors.white], PandaColors.success),
};

class _Card extends StatefulWidget {
  const _Card(this.p);
  final _P p;
  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  bool _wish = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final (colors, iconColor) = _thumbGradients[p.thumb]!;
    return Semantics(
      button: true,
      label: p.name,
      child: InkWell(
        onTap: () => _openProduct(context, p),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: _sh1,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: p.thumbHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: colors,
                  ),
                ),
                child: Stack(
                  children: [
                    Center(child: Icon(p.icon, size: 54, color: iconColor)),
                    if (p.off > 0)
                      PositionedDirectional(
                        start: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: PandaColors.badgeRed,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('-${p.off}%',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800)),
                        ),
                      ),
                    if (p.ad)
                      PositionedDirectional(
                        start: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xB80C0E12),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: const Text('إعلان',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                    PositionedDirectional(
                      end: 6,
                      top: 6,
                      child: Semantics(
                        button: true,
                        label: 'المفضلة',
                        child: InkWell(
                          onTap: () {
                            setState(() => _wish = !_wish);
                            _toast(
                                context,
                                _wish
                                    ? 'انضاف للمفضلة، وننبهك لو نقص سعره.'
                                    : 'انشال من المفضلة.');
                          },
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              color: Color(0xD9FFFFFF),
                              shape: BoxShape.circle,
                              boxShadow: _sh1,
                            ),
                            child: Icon(
                              _wish
                                  ? PhosphorIcons.heart(PhosphorIconsStyle.fill)
                                  : PhosphorIcons.heart(),
                              size: 19,
                              color: _wish
                                  ? PandaColors.badgeRed
                                  : PandaColors.grey700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 10, 11, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 46),
                      child: Text(p.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              height: 1.65)),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Wrap(
                        spacing: 7,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('${p.price} د.ل',
                              style: priceStyle(size: 17)
                                  .copyWith(fontWeight: FontWeight.w900)),
                          Text('${p.old} د.ل',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: _g500,
                                  decoration: TextDecoration.lineThrough)),
                        ],
                      ),
                    ),
                    if (p.choice || p.ship || p.isNew)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(spacing: 5, runSpacing: 5, children: [
                          if (p.choice)
                            _mtag('اختيار ATLAS', PandaColors.ink,
                                PandaColors.sky),
                          if (p.ship)
                            _mtag('توصيل مجاني · تجربة', PandaColors.okBg,
                                PandaColors.success),
                          if (p.isNew)
                            _mtag('جديد', PandaColors.warnBg, PandaColors.warn),
                        ]),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Row(children: [
                        Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                            size: 13, color: PandaColors.amber),
                        const SizedBox(width: 4),
                        Text(p.rating,
                            style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                height: 1.55)),
                        Text(' · انباع ${p.sold}',
                            style: const TextStyle(
                                fontSize: 12.5, color: _g500, height: 1.55)),
                      ]),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Row(children: [
                        Flexible(
                          child: Text(p.store,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12.5, color: _g500, height: 1.55)),
                        ),
                        const Text(' · ',
                            style: TextStyle(
                                fontSize: 12.5, color: _g500, height: 1.55)),
                        Icon(PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
                            size: 13, color: PandaColors.success),
                        const Text(' موثّق',
                            style: TextStyle(
                                fontSize: 12.5, color: _g500, height: 1.55)),
                      ]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _mtag(String label, Color bg, Color fg) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(label,
          style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              height: 1.5,
              color: fg)),
    );

/// Preview .grid: two columns, gap 11, margin-top 11.
Widget _grid(List<_P> list) => Padding(
      padding: const EdgeInsets.only(top: 11),
      child: LayoutBuilder(builder: (context, c) {
        final w = (c.maxWidth - 11) / 2;
        return Wrap(
          spacing: 11,
          runSpacing: 11,
          children: [
            for (var i = 0; i < list.length; i++)
              SizedBox(
                  width: w,
                  child: StaggeredEntrance(index: i, child: _Card(list[i]))),
          ],
        );
      }),
    );

// ---------------------------------------------------------------------------
// #v-search — البحث + الفلاتر
// ---------------------------------------------------------------------------

class SearchFiltersScreen extends StatefulWidget {
  const SearchFiltersScreen({super.key, this.initialQuery = ''});
  final String initialQuery;
  @override
  State<SearchFiltersScreen> createState() => _SearchFiltersScreenState();
}

class _SearchFiltersScreenState extends State<SearchFiltersScreen> {
  late final _q = TextEditingController(text: widget.initialQuery);
  String _quick = 'all';
  String _price = 'all';
  String _rate = '0';
  String _sort = 'rel';
  String _store = '';

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  // Preview filterSearch(), rule for rule.
  List<_P> get _results {
    final q = _q.text.trim();
    final list = _products.where((p) {
      if (q.isNotEmpty && !p.name.contains(q) && !p.store.contains(q)) {
        return false;
      }
      if (_store.isNotEmpty && p.store != _store) return false;
      if (_quick == 'fast' && !(p.ship || p.choice)) return false;
      if (_quick == 'offers' && p.off == 0) return false;
      if (_price == 'lt250' && p.price >= 250) return false;
      if (_price == '250-500' && (p.price < 250 || p.price > 500)) {
        return false;
      }
      if (_price == 'gt500' && p.price <= 500) return false;
      if (_rate == 'ship' && !p.ship) return false;
      final r = double.tryParse(_rate) ?? 0;
      if (r > 0 && double.parse(p.rating) < r) return false;
      return true;
    }).toList();
    int sold(_P p) => int.parse(p.sold.replaceAll(RegExp(r'[^0-9]'), ''));
    switch (_sort) {
      case 'plo':
        list.sort((a, b) => a.price.compareTo(b.price));
      case 'phi':
        list.sort((a, b) => b.price.compareTo(a.price));
      case 'rate':
        list.sort(
            (a, b) => double.parse(b.rating).compareTo(double.parse(a.rating)));
      case 'sold':
        list.sort((a, b) => sold(b).compareTo(sold(a)));
      default:
        if (_sort == 'near' || _quick == 'near') {
          list.sort((a, b) {
            final s = (b.ship ? 1 : 0).compareTo(a.ship ? 1 : 0);
            return s != 0
                ? s
                : double.parse(b.rating).compareTo(double.parse(a.rating));
          });
        }
    }
    return list;
  }

  void _clearFilters() {
    setState(() {
      _quick = 'all';
      _price = 'all';
      _rate = '0';
      _q.clear();
      _sort = 'rel';
      _store = '';
    });
    _toast(context, 'انمسحت الفلاتر — كل منتجات المتاجر الموثقة قدامك.');
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final q = _q.text.trim();
    var i = 0;
    Widget step(Widget child) => StaggeredEntrance(index: i++, child: child);
    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 128),
          children: [
            step(_vhead(context, 'البحث',
                'نتائج مرتبة بقواعد وحدة، وسبب الترشيح مكتوب تحت كل متجر.')),
            step(_searchBar()),
            step(_hotRow()),
            step(_quickTabs()),
            step(_filterPanel()),
            step(Padding(
              padding: const EdgeInsets.fromLTRB(2, 10, 2, 0),
              child: Text(
                results.isNotEmpty
                    ? 'لقينا ${results.length} نتيجة${q.isNotEmpty ? ' لـ «$q»' : ''} من متاجر موثقة — الترتيب والفلاتر بقواعد وحدة على الكل، والمواضع الممولة موسومة «إعلان».'
                    : 'ما فيش نتائج تطابق بحثك وفلاترك — جرّب توسع السعر أو امسح الفلاتر.',
                style:
                    const TextStyle(fontSize: 13.5, color: _note, height: 1.85),
              ),
            )),
            if (results.isNotEmpty)
              _grid(results)
            else
              step(Padding(
                padding: const EdgeInsets.only(top: 14),
                child: _emptyBox(
                  icon:
                      PhosphorIcons.magnifyingGlass(PhosphorIconsStyle.duotone),
                  title: 'ما لقيناش منتجات تطابق البحث',
                  message:
                      'جرّب كلمة ثانية، أو ابعث طلبك للمتاجر وخليهم يردوا عليك بعروض.',
                  actionLabel: 'انشر طلب في السوق العكسي',
                  onAction: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const RfqScreen())),
                ),
              )),
          ],
        ),
      ),
    );
  }

  // .searchbar pill, padding 5, border 1.5 g150, cam circle 40 soft,
  // go ink pill min-height 40 padding 0 18.
  Widget _searchBar() => Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(PandaRadius.pill),
          border: Border.all(color: PandaColors.border, width: 1.5),
          boxShadow: _sh1,
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: Row(
                  children: [
                    Icon(PhosphorIcons.magnifyingGlass(),
                        size: 20, color: _g500),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _q,
                        textInputAction: TextInputAction.search,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => setState(() {}),
                        style: const TextStyle(
                            fontSize: 14.5, color: PandaColors.ink),
                        decoration: const InputDecoration(
                          hintText: 'شنو تدوّر عليه؟',
                          hintStyle: TextStyle(fontSize: 14.5, color: _g500),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            Semantics(
              button: true,
              label: 'البحث بالصورة',
              child: InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const ImageSearchScreen())),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                      color: PandaColors.softBlue, shape: BoxShape.circle),
                  child: Icon(PhosphorIcons.camera(),
                      size: 21, color: PandaColors.deep),
                ),
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              onTap: () => setState(() {}),
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: PandaColors.ink,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                ),
                child: const Text('ابحث',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      );

  // .hotrow margin-top 11, fire fill red 15, chips pad 6 12 / 12.5 w600.
  Widget _hotRow() {
    const hot = [
      ('سماعات', 'سماعات'),
      ('ساعة ذكية', 'ساعة'),
      ('حقيبة جلد', 'حقيبة'),
      ('إضاءة البيت', 'مصباح'),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 11),
      child: Wrap(
        spacing: 7,
        runSpacing: 7,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(PhosphorIcons.fire(PhosphorIconsStyle.fill),
                size: 15, color: PandaColors.badgeRed),
            const SizedBox(width: 7),
            const Text('الأكثر بحثاً:',
                style: TextStyle(fontSize: 12.5, color: _g500)),
          ]),
          for (final (label, query) in hot)
            InkWell(
              onTap: () => setState(() => _q.text = query),
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              child: Container(
                constraints: const BoxConstraints(minHeight: 32),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                  border: Border.all(color: PandaColors.border),
                ),
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _g700)),
              ),
            ),
        ],
      ),
    );
  }

  // .feedtabs margin-top 14, horizontal, gap 7.
  Widget _quickTabs() {
    final tabs = <(String, String, IconData?)>[
      ('all', 'الكل', null),
      (
        'verified',
        'متاجر موثقة',
        PhosphorIcons.sealCheck(PhosphorIconsStyle.fill)
      ),
      ('fast', 'توصيل سريع', PhosphorIcons.lightning()),
      ('offers', 'عروض', PhosphorIcons.tag()),
      ('near', 'الأقرب', PhosphorIcons.mapPin()),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: SizedBox(
        height: 48,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(vertical: 2),
          itemCount: tabs.length,
          separatorBuilder: (a, b) => const SizedBox(width: 7),
          itemBuilder: (context, idx) {
            final (value, label, icon) = tabs[idx];
            return _chip(
                label, _quick == value, () => setState(() => _quick = value),
                icon: icon, big: true);
          },
        ),
      ),
    );
  }

  // .filterpanel white radius 22 padding 15 margin-top 13.
  Widget _filterPanel() => Container(
        margin: const EdgeInsets.only(top: 13),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: _sh1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _select(
                    label: 'الترتيب',
                    value: _sort,
                    options: const [
                      ('rel', 'الأقرب لبحثك'),
                      ('near', 'الأقرب ليك'),
                      ('plo', 'السعر: من الأقل'),
                      ('phi', 'السعر: من الأعلى'),
                      ('rate', 'الأعلى تقييماً'),
                      ('sold', 'الأكثر مبيعاً'),
                    ],
                    onChanged: (v) => setState(() => _sort = v),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _select(
                    label: 'المتجر',
                    value: _store,
                    options: const [
                      ('', 'كل المتاجر الموثقة'),
                      ('متجر النور', 'متجر النور'),
                      ('دار الأناقة', 'دار الأناقة'),
                      ('بيت النور', 'بيت النور'),
                      ('سوق المدينة', 'سوق المدينة'),
                      ('متجر الواحة', 'متجر الواحة'),
                    ],
                    onChanged: (v) => setState(() => _store = v),
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(0, 2, 0, 9),
              child: Text('السعر',
                  style:
                      TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            ),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final (value, label) in const [
                ('all', 'الكل'),
                ('lt250', 'أقل من 250 د.ل'),
                ('250-500', '250 – 500 د.ل'),
                ('gt500', 'أكثر من 500 د.ل'),
              ])
                _chip(label, _price == value,
                    () => setState(() => _price = value)),
            ]),
            const Padding(
              padding: EdgeInsets.fromLTRB(0, 16, 0, 9),
              child: Text('التقييم والتوصيل',
                  style:
                      TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            ),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final (value, label) in const [
                ('0', 'أي تقييم'),
                ('4.7', '4.7 فأعلى'),
                ('4.8', '4.8 فأعلى'),
                ('ship', 'توصيل مجاني (تجربة)'),
              ])
                _chip(
                    label, _rate == value, () => setState(() => _rate = value)),
            ]),
            Padding(
              padding: const EdgeInsets.only(top: 13),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _btn(
                    label: 'امسح كل الفلاتر',
                    ghost: true,
                    sm: true,
                    full: false,
                    onTap: _clearFilters),
              ),
            ),
          ],
        ),
      );

  // .field label 14 w700 g700 mb 8; select white radius 16 pad 14,
  // border 1.5 g150, 15.5.
  Widget _select({
    required String label,
    required String value,
    required List<(String, String)> options,
    required ValueChanged<String> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(label,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: _g700)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PandaColors.border, width: 1.5),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                isDense: true,
                icon: Icon(PhosphorIcons.caretDown(), size: 18, color: _g500),
                style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 15.5,
                    color: PandaColors.ink,
                    height: 1.6),
                items: [
                  for (final (v, l) in options)
                    DropdownMenuItem(value: v, child: Text(l)),
                ],
                onChanged: (v) {
                  if (v != null) onChanged(v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// #v-image-search — البحث بالصورة
// ---------------------------------------------------------------------------

enum _ImgState { idle, loading, results, error }

class ImageSearchScreen extends StatefulWidget {
  const ImageSearchScreen({super.key});
  @override
  State<ImageSearchScreen> createState() => _ImageSearchScreenState();
}

class _ImageSearchScreenState extends State<ImageSearchScreen> {
  _ImgState _state = _ImgState.idle;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Preview runImageSearch(): skeletons + note, results after 1100ms.
  // Tapping a source again while loading interrupts it -> honest error
  // state with retry (preview .errbox), never a silent dead end.
  void _run() {
    if (_state == _ImgState.loading) {
      _timer?.cancel();
      setState(() => _state = _ImgState.error);
      return;
    }
    setState(() => _state = _ImgState.loading);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _state = _ImgState.results);
    });
  }

  @override
  Widget build(BuildContext context) {
    var i = 0;
    Widget step(Widget child) => StaggeredEntrance(index: i++, child: child);
    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 128),
          children: [
            step(_vhead(context, 'البحث بالصورة',
                'نقارن الشكل ونعرض الأقرب شكلاً من متاجر موثقة. لو ما لقينا قريب، نقولولك بصراحة.')),
            step(Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _rewardCard(
                    colors: const [PandaColors.deep, Color(0xFF0C2B3D)],
                    icon: PhosphorIcons.camera(PhosphorIconsStyle.duotone),
                    title: 'صوّر المنتج',
                    sub: 'افتح الكاميرا وصوّر اللي عجبك',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _rewardCard(
                    colors: const [Color(0xFF123A52), PandaColors.ink],
                    icon: PhosphorIcons.image(PhosphorIconsStyle.duotone),
                    title: 'ارفع صورة',
                    sub: 'من معرض هاتفك',
                  ),
                ),
              ],
            )),
            step(Padding(
              padding: const EdgeInsets.only(top: 16),
              child: switch (_state) {
                _ImgState.idle => _emptyBox(
                    icon: PhosphorIcons.scan(PhosphorIconsStyle.duotone),
                    title: 'جرّبها توا',
                    message:
                        'اضغط صوّر أو ارفع، وبنعرضولك الأقرب شكلاً (معاينة).',
                  ),
                _ImgState.loading => const Column(children: [
                    _Skel(height: 104),
                    _Skel(height: 72),
                    Padding(
                      padding: EdgeInsets.fromLTRB(2, 10, 2, 0),
                      child: Text('نقارنوا الشكل بمنتجات المتاجر الموثقة...',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 13.5, color: _note, height: 1.85)),
                    ),
                  ]),
                _ImgState.results => const Padding(
                    padding: EdgeInsets.fromLTRB(2, 10, 2, 0),
                    child: Text(
                        'هذي الأقرب شكلاً لصورتك، من متاجر موثقة (معاينة):',
                        style: TextStyle(
                            fontSize: 13.5, color: _note, height: 1.85)),
                  ),
                _ImgState.error => _errBox(
                    title: 'توقفت المقارنة',
                    message:
                        'ما كملناش مقارنة صورتك بمنتجات المتاجر الموثقة. صورتك خاصة وتنحذف تلقائياً — جرّب مرة ثانية.',
                    onRetry: _run,
                  ),
              },
            )),
            if (_state == _ImgState.results) _grid(_products.sublist(0, 4)),
            step(Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _btn(
                label: 'قارن نفس المنتج عند متاجر مختلفة',
                icon: PhosphorIcons.scan(),
                ghost: true,
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const SimilarScreen())),
              ),
            )),
          ],
        ),
      ),
    );
  }

  // .reward button: gradient, radius 16, pad 14, min-height 86,
  // duotone icon 24 sky, h4 14.5 w800, p 11.5 #CFE4F0.
  Widget _rewardCard({
    required List<Color> colors,
    required IconData icon,
    required String title,
    required String sub,
  }) {
    return InkWell(
      onTap: _run,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        constraints: const BoxConstraints(minHeight: 86),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: _sh1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 24, color: PandaColors.sky),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 7, 0, 2),
              child: Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800)),
            ),
            Text(sub,
                style: const TextStyle(
                    color: Color(0xFFCFE4F0), fontSize: 11.5, height: 1.6)),
          ],
        ),
      ),
    );
  }
}

/// Preview .skel shimmer (radius 16, margin-bottom 11).
class _Skel extends StatefulWidget {
  const _Skel({required this.height});
  final double height;
  @override
  State<_Skel> createState() => _SkelState();
}

class _SkelState extends State<_Skel> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1300));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Container(
          height: widget.height,
          margin: const EdgeInsets.only(bottom: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment(1 - _c.value * 2, 0),
              end: Alignment(2 - _c.value * 2, 0),
              colors: const [
                Color(0xFFE4F1F8),
                Colors.white,
                Color(0xFFE4F1F8)
              ],
              stops: const [0.4, 0.5, 0.6],
            ),
          ),
        ),
      );
}

// ---------------------------------------------------------------------------
// #v-similar — ابحث عن المشابه وقارن
// ---------------------------------------------------------------------------

class SimilarScreen extends StatelessWidget {
  const SimilarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var i = 0;
    Widget step(Widget child) => StaggeredEntrance(index: i++, child: child);
    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 128),
          children: [
            step(_vhead(context, 'ابحث عن المشابه وقارن',
                'نفس السماعات عند متاجر موثقة مختلفة — قارن السعر والتوصيل والتقييم، واختر براحتك. بيانات معاينة.')),
            for (var idx = 0; idx < _compare.length; idx++)
              step(_cmpCard(context, _compare[idx], idx)),
            step(const Padding(
              padding: EdgeInsets.fromLTRB(2, 10, 2, 0),
              child: Text(
                  'كل متجر يجهّز من مخزونه هو ويغلّف بنفسه، والمندوب يستلم منه ويوصّل ليك طول. السعر النهائي والتوصيل يبانوا قبل الدفع.',
                  style: TextStyle(fontSize: 13.5, color: _note, height: 1.85)),
            )),
            step(Padding(
              padding: const EdgeInsets.fromLTRB(0, 26, 0, 13),
              child: Row(children: [
                Icon(PhosphorIcons.sparkle(PhosphorIconsStyle.duotone),
                    size: 20, color: PandaColors.deep),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('مشابهة في الشكل والمواصفات',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          height: 1.45)),
                ),
              ]),
            )),
            _grid(_products.sublist(2, 8)),
          ],
        ),
      ),
    );
  }

  // .cmpcard white radius 16 pad 13 14 margin-bottom 9; .best ok ring 2.
  Widget _cmpCard(BuildContext context, _Compare c, int idx) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border:
              c.best ? Border.all(color: PandaColors.success, width: 2) : null,
          boxShadow: _sh1,
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: idx == 0 ? PandaColors.ink : PandaColors.softBlue,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(c.initial,
                      style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color:
                              idx == 0 ? PandaColors.sky : PandaColors.deep)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(c.store,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w800)),
                          Icon(PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
                              size: 16, color: PandaColors.success),
                          if (c.best)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: PandaColors.okBg,
                                borderRadius:
                                    BorderRadius.circular(PandaRadius.pill),
                              ),
                              child: const Text('الأرخص',
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.45,
                                      color: PandaColors.success)),
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text('تقييم ${c.rating} · ${c.ship}\n${c.meta}',
                            style: const TextStyle(
                                fontSize: 13, color: _note, height: 1.7)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${c.price} د.ل',
                        style: priceStyle(size: 19)
                            .copyWith(fontWeight: FontWeight.w900)),
                    const Text('نفس المنتج',
                        style: TextStyle(fontSize: 11, color: _g500)),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Row(children: [
                Expanded(
                  child: _btn(
                    label: 'اختر هذا المتجر',
                    sky: true,
                    sm: true,
                    onTap: () {
                      _toast(context,
                          'اخترت نفس المنتج من ${c.store} (معاينة) — انضاف لعربتك والدفع داخل التطبيق.');
                      Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => const CartScreen()));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _btn(
                    label: 'صفحة المتجر',
                    ghost: true,
                    sm: true,
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => StoreScreen(store: _storeFor(c)))),
                  ),
                ),
              ]),
            ),
          ],
        ),
      );
}
