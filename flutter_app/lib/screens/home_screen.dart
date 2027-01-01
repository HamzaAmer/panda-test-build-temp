import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import '../l10n.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import 'additions.dart';
import 'final_pages.dart';
import 'product_screen.dart';
import 'search_screen.dart';
import 'store_screen.dart';

/// Customer home — element-for-element vs the approved ATLAS preview
/// (panda-platform-ui-preview #v-home, final effective CSS incl. the
/// readable-text review pass and the <=520px / <=360px rules):
/// glass header, pill search, trending chips, 3-slide sponsored promo,
/// trust strip, flash sale (3 stock cards), coupons/points, daily
/// check-in, RFQ banner, order strip, verified suppliers, feed tabs +
/// 10-product grid, protection strip. No categories on home.
/// All names/prices/stores below are the preview's demo data, labelled
/// معاينة /  / إعلان where the preview labels them.
/// TODO(codex): feed, flash sale, coupons and suppliers come from the
/// backend; sponsored slots stay labelled إعلان and never mix into
/// natural ranking.

// Preview final greys (review pass overrides --g700/--g500).
const _g700 = Color(0xFF22313E);
const _g500 = Color(0xFF3F5566);
const _g300 = Color(0xFFB9CBD8);
const _g150 = Color(0xFFDCE9F2);
const _g100 = Color(0xFFEAF2F8);

const _shadow1 = [
  BoxShadow(color: Color(0x0D0C0E12), blurRadius: 2, offset: Offset(0, 1)),
  BoxShadow(color: Color(0x0F0A6C8F), blurRadius: 14, offset: Offset(0, 4)),
];
const _shadow2 = [
  BoxShadow(color: Color(0x0F0C0E12), blurRadius: 6, offset: Offset(0, 2)),
  BoxShadow(color: Color(0x1F0A6C8F), blurRadius: 34, offset: Offset(0, 14)),
];

/// Preview .view.on>* riseIn: .36s ease, translateY(12px), delays
/// 0/30/60/90/120/150/180/200/210ms then capped at 210ms.
class _Rise extends StatefulWidget {
  const _Rise({required this.index, required this.child, this.small = false});
  final int index;
  final Widget child;

  /// riseInSm: translateY(8px), .34s (promo slide children, suppliers).
  final bool small;

  @override
  State<_Rise> createState() => _RiseState();
}

class _RiseState extends State<_Rise> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.small ? 340 : 360),
  );
  Timer? _t;

  static const _delays = [0, 30, 60, 90, 120, 150, 180, 200, 210];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_t != null || _c.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
      return;
    }
    final d = _delays[widget.index.clamp(0, _delays.length - 1)];
    _t = Timer(Duration(milliseconds: d), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _c, curve: AtlasMotion.ease);
    return FadeTransition(
      opacity: curved,
      child: AnimatedBuilder(
        animation: curved,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, (widget.small ? 8 : 12) * (1 - curved.value)),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Preview toast: ink .92, r16, inset 22, above the bottom bar, 3.4s.
void _toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg,
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontFamily: 'Thmanyah', fontSize: 13, height: 1.7)),
      backgroundColor: const Color(0xEB0C0E12),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(22, 0, 22, 104),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      duration: const Duration(milliseconds: 3400),
    ));
}

/// InkWell without the Material ripple (preview buttons only scale .97,
/// via PressScale) but keeping button semantics.
Widget _tap({
  required VoidCallback onTap,
  required Widget child,
  BorderRadius? radius,
}) =>
    PressScale(
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        child: child,
      ),
    );

// ---------------------------------------------------------------------------
// Preview demo data (PRODUCTS / STORES in the preview script), verbatim.
// ---------------------------------------------------------------------------

class _HP {
  const _HP({
    required this.name,
    required this.store,
    required this.price,
    required this.old,
    required this.icon,
    required this.rating,
    required this.sold,
    required this.tint,
    this.ad = false,
    this.choice = false,
    this.ship = false,
    this.isNew = false,
    this.thumbH = 118,
    this.stock,
  });

  final String name;
  final String store;
  final int price;
  final int old;
  final IconData icon;
  final String rating;
  final String sold;
  final int tint; // .thumb t1..t5
  final bool ad;
  final bool choice;
  final bool ship;
  final bool isNew;
  final double thumbH; // 146 tall / 118 / 98 short
  final int? stock; // flash-sale sold percent

  int get off => old == 0 ? 0 : ((1 - price / old) * 100).round();
  int get soldNum => int.parse(sold.replaceAll(RegExp(r'[^0-9]'), ''));

  Product toProduct(int i) => Product(
        id: 'home-p${i + 1}',
        name: name,
        storeName: store,
        price: price.toDouble(),
        oldPrice: old.toDouble(),
        rating: double.parse(rating),
        sold: soldNum,
        icon: icon,
        tint: PandaColors.softBlue,
        // Preview thumbs are icon-on-tint, no photo; the product screen
        // falls back to the same duotone icon on error.
        imageUrl: '',
        sponsored: ad,
        freeShipping: ship,
      );
}

final _products = <_HP>[
  _HP(
      name: 'سماعات لاسلكية بعزل ضوضاء وبطارية 40 ساعة',
      store: 'متجر النور',
      price: 349,
      old: 560,
      icon: PhosphorIcons.headphones(PhosphorIconsStyle.duotone),
      rating: '4.8',
      sold: '2,300+',
      tint: 1,
      ad: true,
      choice: true,
      ship: true,
      thumbH: 146,
      stock: 78),
  _HP(
      name: 'حقيبة جلد طبيعي صناعة يدوية',
      store: 'دار الأناقة',
      price: 220,
      old: 320,
      icon: PhosphorIcons.handbag(PhosphorIconsStyle.duotone),
      rating: '4.7',
      sold: '860+',
      tint: 3,
      ship: true),
  _HP(
      name: 'ساعة ذكية بشاشة أموليد ومكالمات بلوتوث',
      store: 'متجر النور',
      price: 540,
      old: 890,
      icon: PhosphorIcons.watch(PhosphorIconsStyle.duotone),
      rating: '4.9',
      sold: '1,900+',
      tint: 2,
      choice: true,
      thumbH: 98,
      stock: 42),
  _HP(
      name: 'مصباح مكتب ذكي بإضاءة دافئة قابلة للتعديل',
      store: 'بيت النور',
      price: 95,
      old: 150,
      icon: PhosphorIcons.lamp(PhosphorIconsStyle.duotone),
      rating: '4.6',
      sold: '430+',
      tint: 4,
      thumbH: 146),
  _HP(
      name: 'باور بانك 20000 بشحن سريع',
      store: 'سوق المدينة',
      price: 130,
      old: 210,
      icon: PhosphorIcons.batteryCharging(PhosphorIconsStyle.duotone),
      rating: '4.7',
      sold: '3,100+',
      tint: 5,
      choice: true,
      ship: true,
      stock: 91),
  _HP(
      name: 'ماكينة إسبريسو منزلية بضغط 15 بار',
      store: 'بيت النور',
      price: 780,
      old: 990,
      icon: PhosphorIcons.coffee(PhosphorIconsStyle.duotone),
      rating: '4.8',
      sold: '210+',
      tint: 1,
      thumbH: 98),
  _HP(
      name: 'حذاء رياضي خفيف للجري اليومي',
      store: 'دار الأناقة',
      price: 265,
      old: 430,
      icon: PhosphorIcons.sneaker(PhosphorIconsStyle.duotone),
      rating: '4.5',
      sold: '1,200+',
      tint: 3,
      isNew: true,
      thumbH: 146),
  _HP(
      name: 'عطر شرقي فاخر ثبات طويل',
      store: 'متجر الواحة',
      price: 180,
      old: 260,
      icon: PhosphorIcons.drop(PhosphorIconsStyle.duotone),
      rating: '4.9',
      sold: '670+',
      tint: 4,
      ship: true,
      isNew: true),
  _HP(
      name: 'لوحة مفاتيح ميكانيكية بإضاءة ملونة',
      store: 'متجر النور',
      price: 310,
      old: 470,
      icon: PhosphorIcons.keyboard(PhosphorIconsStyle.duotone),
      rating: '4.8',
      sold: '540+',
      tint: 2,
      choice: true,
      thumbH: 146),
  _HP(
      name: 'كرسي مكتب مريح بدعم قطني',
      store: 'بيت النور',
      price: 620,
      old: 840,
      icon: PhosphorIcons.armchair(PhosphorIconsStyle.duotone),
      rating: '4.6',
      sold: '180+',
      tint: 5,
      thumbH: 98),
];

class _HS {
  const _HS(this.name, this.avatar, this.rating, this.meta, this.why);
  final String name;
  final String avatar;
  final String rating;
  final String meta;
  final String why;
}

const _stores = <_HS>[
  _HS(
      'متجر النور للإلكترونيات',
      'ن',
      '4.8',
      'طرابلس · 1,284 طلب مكتمل · يرد خلال ساعة',
      'سبب الترشيح: تقييم عالٍ وتسليم في الوقت 96%'),
  _HS('دار الأناقة', 'د', '4.7', 'طرابلس · 860 طلب مكتمل · يرد خلال ساعتين',
      'سبب الترشيح: منتجات مطابقة لبحثك الأخير'),
  _HS('بيت النور', 'ب', '4.6', 'مصراتة · متجر جديد موثّق',
      'سبب الترشيح: قريب منك وشحن سريع'),
];

/// .thumb t1..t5 gradient (150deg, physical — CSS angles do not mirror)
/// + icon colour.
(List<Color>, Color) _tint(int t) => switch (t) {
      2 => (const [PandaColors.ink, Color(0xFF14425C)], PandaColors.sky),
      3 => (const [Color(0xFFFFE9E9), Colors.white], const Color(0xFFC62828)),
      4 => (const [Color(0xFFFFF3D6), Colors.white], PandaColors.warn),
      5 => (const [PandaColors.okBg, Colors.white], PandaColors.success),
      _ => (const [PandaColors.softBlue, Colors.white], PandaColors.deep),
    };

BoxDecoration _thumbDeco(int t, {double? radius}) {
  final (colors, _) = _tint(t);
  return BoxDecoration(
    gradient: LinearGradient(
      begin: const Alignment(-0.5, -1),
      end: const Alignment(0.5, 1),
      colors: colors,
    ),
    borderRadius: radius == null ? null : BorderRadius.circular(radius),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenMessages});

  final VoidCallback onOpenMessages;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _feedTab = 0;
  int _promo = 0;
  bool _checkedIn = false;
  final _query = TextEditingController();
  Timer? _timer;
  Timer? _promoTimer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    // Preview promo carousel: 4200ms, dots jump to a slide.
    _promoTimer = Timer.periodic(const Duration(milliseconds: 4200), (_) {
      if (mounted) setState(() => _promo = (_promo + 1) % 3);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _promoTimer?.cancel();
    _query.dispose();
    super.dispose();
  }

  /// Preview countdown runs to midnight.
  (String, String, String) get _countdown {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final d = end.difference(now);
    String two(int n) => n.toString().padLeft(2, '0');
    return (two(d.inHours), two(d.inMinutes % 60), two(d.inSeconds % 60));
  }

  /// Preview renderFeed(): new/choice put flagged first, then the rest
  /// in original order; sold/off sort descending.
  List<_HP> get _feed {
    final list = [..._products];
    switch (_feedTab) {
      case 1:
        return [...list.where((p) => p.isNew), ...list.where((p) => !p.isNew)];
      case 2:
        list.sort((a, b) => b.soldNum.compareTo(a.soldNum));
      case 3:
        list.sort((a, b) => b.off.compareTo(a.off));
      case 4:
        return [
          ...list.where((p) => p.choice),
          ...list.where((p) => !p.choice)
        ];
    }
    return list;
  }

  void _search(String q) => Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SearchFiltersScreen(initialQuery: q.trim())));

  void _openProduct(_HP p) {
    final i = _products.indexOf(p);
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ProductScreen(product: p.toProduct(i))));
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    // .screen final: padding 16px 16px 128px; <=360px inline 13px.
    final inline = w <= 360 ? 13.0 : 16.0;
    return Column(
      children: [
        _header(context),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(inline, 16, inline, 128),
            children: [
              _Rise(index: 0, child: _searchBar(context)),
              _Rise(index: 1, child: _trendingRow(context)),
              _Rise(index: 2, child: _promoCarousel(context)),
              _Rise(index: 3, child: _trustStrip(context)),
              _Rise(index: 4, child: _flashSale(context, w)),
              // Preview children: sec / reward / checkin are separate
              // view children, each with its own rise delay.
              _Rise(
                  index: 5,
                  child: _sectionHead(
                      context,
                      PhosphorIcons.ticket(PhosphorIconsStyle.duotone),
                      tr('كوبونات ونقاط'))),
              _Rise(index: 6, child: _rewardCards(context)),
              _Rise(index: 7, child: _checkin(context)),
              _Rise(index: 8, child: _orderBanner(context)),
              _Rise(
                  index: 9,
                  child: _sectionHead(
                    context,
                    PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
                    'متاجر موثقة قريبة منك',
                    action: tr('شوف الكل'),
                    // Preview: data-go="search".
                    onAction: () => _search(''),
                  )),
              _Rise(index: 10, child: _suppliers(context)),
              _Rise(
                  index: 11,
                  child: _sectionHead(
                    context,
                    PhosphorIcons.sparkle(PhosphorIconsStyle.duotone),
                    tr('مختار ليك'),
                    action: tr('بحث وفلاتر'),
                    onAction: () => _search(''),
                  )),
              _Rise(index: 12, child: _feedTabs(context, w)),
              _Rise(index: 13, child: _feedGrid(context)),
              _Rise(index: 14, child: _protect(context)),
            ],
          ),
        ),
      ],
    );
  }

  // .glassbar blur(22px) saturate(1.7) white .62; .topbar padding
  // 6px 16px 8px gap10; .logo icon 38 r11 gap9 word h36; .demo pill;
  // .iconbtn 44 circle white .8 icon21, .badge 3 top2/end2 min18 h18.
  Widget _header(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0x9EFFFFFF),
            border: Border(bottom: BorderSide(color: Color(0xBFFFFFFF))),
            boxShadow: [
              BoxShadow(
                  color: Color(0x140A6C8F),
                  blurRadius: 26,
                  offset: Offset(0, 10)),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: _shadow1,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Image.asset('assets/images/atlas-app-icon-bag.png',
                      width: 38,
                      height: 38,
                      fit: BoxFit.cover,
                      errorBuilder: (a, b, c) => Icon(
                          PhosphorIcons.shoppingBag(PhosphorIconsStyle.fill),
                          size: 34,
                          color: PandaColors.ink)),
                ),
              ),
              const SizedBox(width: 9),
              // أطـــلـــس wordmark h36: ink اطلس + sky hamza (approved logo;
              // no SVG renderer in the app, same construction as entry).
              const SizedBox(
                height: 36,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Text('اطلس',
                        style: TextStyle(
                            fontSize: 30,
                            height: 1.55,
                            fontWeight: FontWeight.w900,
                            color: PandaColors.ink)),
                    Positioned(
                      top: -9,
                      right: 1,
                      child: Text('ء',
                          style: TextStyle(
                              fontSize: 14,
                              height: 1,
                              fontWeight: FontWeight.w900,
                              color: PandaColors.sky)),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Semantics(
                button: true,
                label: tr('الإشعارات'),
                child: _tap(
                  radius: BorderRadius.circular(PandaRadius.pill),
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => NotificationsScreen())),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xCCFFFFFF),
                      shape: BoxShape.circle,
                      boxShadow: _shadow1,
                    ),
                    child: Stack(
                      children: [
                        Center(child: Icon(PhosphorIcons.bell(), size: 21)),
                        PositionedDirectional(
                          top: 2,
                          end: 2,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 18),
                            height: 18,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: PandaColors.badgeRed,
                              borderRadius:
                                  BorderRadius.circular(PandaRadius.pill),
                            ),
                            child: const Text('3',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    height: 1)),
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

  // .searchbar pill padding5 gap6, inset border 1.5 g150, .q start12
  // gap8 icon20, input 14.5, .cam 40 soft icon21, .go ink min40 pad18.
  Widget _searchBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        border: Border.all(color: _g150, width: 1.5),
        boxShadow: _shadow1,
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: Row(
                children: [
                  Icon(PhosphorIcons.magnifyingGlass(), size: 20, color: _g500),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _query,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _search,
                      style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 14.5,
                          color: PandaColors.ink),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'دوّر على منتج أو متجر...',
                        hintStyle: TextStyle(fontSize: 14.5, color: _g500),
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
            child: _tap(
              radius: BorderRadius.circular(PandaRadius.pill),
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ImageSearchScreen())),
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
          _tap(
            radius: BorderRadius.circular(PandaRadius.pill),
            onTap: () => _search(_query.text),
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: PandaColors.ink,
                borderRadius: BorderRadius.circular(PandaRadius.pill),
              ),
              child: Text(tr('ابحث'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  // .hotrow margin-top11 gap7 wrap, fire15 red, chips pad6/12 min32.
  // Preview hotQ queries are the short terms.
  Widget _trendingRow(BuildContext context) {
    final chips = <(String, VoidCallback)>[
      (tr('سماعات عزل ضوضاء'), () => _search('سماعات')),
      (tr('ساعة ذكية'), () => _search('ساعة')),
      (tr('باور بانك'), () => _search('باور')),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 11),
      child: Wrap(
        spacing: 7,
        runSpacing: 7,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(PhosphorIcons.fire(PhosphorIconsStyle.fill),
                  size: 15, color: PandaColors.badgeRed),
              const SizedBox(width: 4),
              Text(tr('رائج توا:'),
                  style: const TextStyle(fontSize: 12.5, color: _g500)),
            ],
          ),
          for (final (label, onTap) in chips)
            _tap(
              radius: BorderRadius.circular(PandaRadius.pill),
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 32),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                  border: Border.all(color: _g150),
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

  // .promo margin-top16 r22 shadow2; slide padding20/18/26 min-h128,
  // tag glass إعلان, h3 22 w900 margin10/4, p 13 #D6E7F2 max-w88%,
  // dots bottom10 start18 (tappable). Slides are not tappable.
  Widget _promoCarousel(BuildContext context) {
    final slides = <(String, String, List<Color>, List<double>)>[
      (
        'تخفيضات كبرى حتى ‎-60%‎',
        'من متاجر ليبية موثقة.',
        const [Color(0xFF0A6C8F), PandaColors.ink],
        const [0.0, 0.78]
      ),
      (
        'اختيار ATLAS: عروض مختارة ليك',
        'منتجات مفحوصة من متاجر عالية التقييم وتسليم في الوقت.',
        const [Color(0xFF123A52), PandaColors.ink],
        const [0.0, 0.78]
      ),
      (
        tr('جديد الموسم وصل توا'),
        'أحدث ما نزل عند متاجر الملابس والعناية والبيت.',
        const [PandaColors.sky, PandaColors.deep, PandaColors.ink],
        const [0.0, 0.55, 1.1]
      ),
    ];
    final (title, body, colors, stops) = slides[_promo];
    final still = MediaQuery.disableAnimationsOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(PandaRadius.lg),
          boxShadow: _shadow2,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(PandaRadius.lg),
          child: Stack(
            children: [
              AnimatedSwitcher(
                duration: Duration(milliseconds: still ? 0 : 300),
                switchInCurve: AtlasMotion.ease,
                switchOutCurve: AtlasMotion.ease,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: AnimatedBuilder(
                    animation: anim,
                    builder: (_, c) => Transform.translate(
                        offset: Offset(0, 7 * (1 - anim.value)), child: c),
                    child: child,
                  ),
                ),
                child: Container(
                  key: ValueKey(_promo),
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 128),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      // 120deg physical.
                      begin: const Alignment(-1, -0.58),
                      end: const Alignment(1, 0.58),
                      colors: colors,
                      stops: stops,
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(PandaRadius.pill),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0x29FFFFFF),
                              borderRadius:
                                  BorderRadius.circular(PandaRadius.pill),
                            ),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(
                                  PhosphorIcons.megaphone(
                                      PhosphorIconsStyle.fill),
                                  size: 13,
                                  color: Colors.white),
                              const SizedBox(width: 5),
                              Text(tr('إعلان'),
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                            ]),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _Rise(
                        index: 1,
                        small: true,
                        child: Text(title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                height: 1.55,
                                fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(height: 4),
                      _Rise(
                        index: 2,
                        small: true,
                        child: FractionallySizedBox(
                          widthFactor: 0.88,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(body,
                              style: const TextStyle(
                                  color: Color(0xFFD6E7F2),
                                  fontSize: 13,
                                  height: 1.7)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                start: 18,
                bottom: 10,
                child: Row(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Semantics(
                        button: true,
                        label: 'شريحة ${i + 1}',
                        child: GestureDetector(
                          onTap: () => setState(() => _promo = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: AtlasMotion.ease,
                            margin:
                                EdgeInsetsDirectional.only(end: i < 2 ? 5 : 0),
                            width: i == _promo ? 20 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: i == _promo
                                  ? PandaColors.sky
                                  : const Color(0x66FFFFFF),
                              borderRadius:
                                  BorderRadius.circular(PandaRadius.pill),
                            ),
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
    );
  }

  // .trust grid4 gap8 margin-top14; final card padding13/5/11,
  // icon23 deep margin-bottom5, label12.5/1.55 w700. Non-interactive.
  Widget _trustStrip(BuildContext context) {
    final items = [
      (PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone), tr('حماية طلب')),
      (PhosphorIcons.mapPin(PhosphorIconsStyle.duotone), tr('توصيل متتبع')),
      (
        PhosphorIcons.creditCard(PhosphorIconsStyle.duotone),
        tr('دفع داخل التطبيق')
      ),
      (
        PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.duotone),
        'استرجاع حقك'
      ),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(5, 13, 5, 11),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(PandaRadius.md),
                    boxShadow: _shadow1,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(items[i].$1, size: 23, color: PandaColors.deep),
                      const SizedBox(height: 5),
                      Text(items[i].$2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.55,
                              fontWeight: FontWeight.w700,
                              color: _g700)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // .sec final margin26/13; h3 18/1.45 w800 icon20 gap8;
  // .more 13 w700 deep min-h32 gap3 caret13.
  Widget _sectionHead(BuildContext context, IconData icon, String title,
      {String? action, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Icon(icon, size: 20, color: PandaColors.deep),
          const SizedBox(width: 8),
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 18, height: 1.55, fontWeight: FontWeight.w800)),
          ),
          if (action != null)
            _tap(
              onTap: onAction ?? () {},
              child: Container(
                constraints: const BoxConstraints(minHeight: 32),
                alignment: Alignment.center,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(action,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: PandaColors.deep)),
                  const SizedBox(width: 3),
                  Icon(forwardCaretIcon(), size: 13, color: PandaColors.deep),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  // .flashhead margin22/11 gap9; h3 17 icon21 red gap7; .pill.warn
  // final 12.5 pad5/12; .cd LTR gap3 boxes min30 pad3/6 r7 font13.
  // .flashrow <=520px: 3-col grid gap10; wider: 128px columns scroll
  // with -16 bleed. Only stock products (3), .mini padding8.
  Widget _flashSale(BuildContext context, double width) {
    final (h, m, s) = _countdown;
    Widget cdBox(String v) => Container(
          constraints: const BoxConstraints(minWidth: 30),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: PandaColors.ink,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(v,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()])),
        );
    Widget colon() => const Text(':',
        style: TextStyle(fontWeight: FontWeight.w800, color: _g500));
    final flash = _products.where((p) => p.stock != null).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 11),
          child: Row(
            children: [
              Icon(PhosphorIcons.lightning(PhosphorIconsStyle.fill),
                  size: 21, color: PandaColors.badgeRed),
              const SizedBox(width: 7),
              Text(tr('فلاش سيل'),
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(width: 9),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: PandaColors.warnBg,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                ),
                child: Text(tr('ينتهي قريباً'),
                    style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.55,
                        fontWeight: FontWeight.w700,
                        color: PandaColors.warn)),
              ),
              const Spacer(),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  cdBox(h),
                  const SizedBox(width: 3),
                  colon(),
                  const SizedBox(width: 3),
                  cdBox(m),
                  const SizedBox(width: 3),
                  colon(),
                  const SizedBox(width: 3),
                  cdBox(s),
                ]),
              ),
            ],
          ),
        ),
        if (width <= 520)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < flash.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: _miniCard(context, flash[i])),
                  ],
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 232,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              padding: const EdgeInsets.only(bottom: 6),
              itemCount: flash.length,
              separatorBuilder: (a, b) => const SizedBox(width: 10),
              itemBuilder: (context, i) =>
                  SizedBox(width: 128, child: _miniCard(context, flash[i])),
            ),
          ),
      ],
    );
  }

  Widget _miniCard(BuildContext context, _HP p) {
    final (_, iconColor) = _tint(p.tint);
    return _tap(
      radius: BorderRadius.circular(PandaRadius.md),
      onTap: () => _openProduct(p),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(PandaRadius.md),
          boxShadow: _shadow1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 86,
                  width: double.infinity,
                  decoration: _thumbDeco(p.tint, radius: 11),
                  child: Icon(p.icon, size: 54, color: iconColor),
                ),
                PositionedDirectional(
                  start: 8,
                  top: 8,
                  child: _offTag(p.off),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 8, 2, 4),
              child: SizedBox(
                height: 42,
                child: Text(p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        fontWeight: FontWeight.w600)),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text('${p.price} د.ل',
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w900)),
                ),
                const SizedBox(width: 4),
                Text('${p.old}',
                    style: const TextStyle(
                        fontSize: 12,
                        color: _g500,
                        decoration: TextDecoration.lineThrough)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 7, 2, 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(PandaRadius.pill),
                child: LinearProgressIndicator(
                  value: p.stock! / 100,
                  minHeight: 6,
                  color: PandaColors.badgeRed,
                  backgroundColor: _g100,
                ),
              ),
            ),
            Text('انباع ${p.stock}% — الحق قبل ما يخلص',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: PandaColors.badgeRed)),
          ],
        ),
      ),
    );
  }

  Widget _offTag(int off) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: PandaColors.badgeRed,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text('-$off%',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                height: 1.55)),
      );

  // .reward grid2 gap10; button r16 padding14 min-h86, icon24 sky,
  // h4 14.5 w800 margin7/2, p 11.5/1.6 #CFE4F0. Taps are toasts.
  Widget _rewardCards(BuildContext context) {
    Widget card({
      required List<Color> colors,
      required IconData icon,
      required Widget title,
      required String body,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: _tap(
          radius: BorderRadius.circular(PandaRadius.md),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 86),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                // 130deg physical.
                begin: const Alignment(-0.77, -0.64),
                end: const Alignment(0.77, 0.64),
                colors: colors,
              ),
              borderRadius: BorderRadius.circular(PandaRadius.md),
              boxShadow: _shadow1,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 24, color: PandaColors.sky),
                const SizedBox(height: 7),
                title,
                const SizedBox(height: 2),
                Text(body,
                    style: const TextStyle(
                        fontSize: 11.5, height: 1.6, color: Color(0xFFCFE4F0))),
              ],
            ),
          ),
        ),
      );
    }

    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        card(
          colors: const [PandaColors.deep, Color(0xFF0C2B3D)],
          icon: PhosphorIcons.ticket(PhosphorIconsStyle.duotone),
          title: const Text('كوبونات',
              style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
          body: 'اضغط للجمع',
          onTap: () => _toast(context, 'انضاف كوبون بقيمة 20 د.ل لحسابك.'),
        ),
        const SizedBox(width: 10),
        card(
          colors: const [Color(0xFF123A52), PandaColors.ink],
          icon: PhosphorIcons.coins(PhosphorIconsStyle.duotone),
          title: Text(tr('نقاطي: 240'),
              style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
          body: tr('تتحول لخصم على طلبك'),
          onTap: () =>
              _toast(context, 'نقاطك 240 نقطة — تتحول لخصم على طلبك الجاي.'),
        ),
      ]),
    );
  }

  // .checkin ink r22 padding16 margin-top12; h4 15.5 icon21 sky gap8;
  // p margin5/12 12.5/1.7 #B9CBD8; .days grid7 gap6 margin-bottom12;
  // .btn sky/ink min48. Checked: check-circle + text, tap toasts.
  Widget _checkin(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PandaColors.ink,
        borderRadius: BorderRadius.circular(PandaRadius.lg),
        boxShadow: _shadow2,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(PhosphorIcons.calendarCheck(PhosphorIconsStyle.duotone),
              size: 21, color: PandaColors.sky),
          const SizedBox(width: 8),
          Text(tr('تسجيلك اليومي'),
              style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
        ]),
        const SizedBox(height: 5),
        const Text('ادخل كل يوم واجمع نقاطاً وكوبونات.',
            style: TextStyle(fontSize: 12.5, height: 1.7, color: _g300)),
        const SizedBox(height: 12),
        Row(children: [
          for (var d = 1; d <= 7; d++) ...[
            if (d > 1) const SizedBox(width: 6),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                decoration: BoxDecoration(
                  color: d < 4 || (d == 4 && _checkedIn)
                      ? const Color(0xFF123A52)
                      : const Color(0xFF1C232D),
                  borderRadius: BorderRadius.circular(11),
                  border: d == 4 && !_checkedIn
                      ? Border.all(color: PandaColors.sky, width: 1.5)
                      : null,
                ),
                child: Column(children: [
                  Text('يوم $d',
                      style: TextStyle(
                          fontSize: 10.5,
                          color: d < 4 || (d == 4 && _checkedIn)
                              ? PandaColors.sky
                              : d == 4
                                  ? Colors.white
                                  : const Color(0xFF93A7B8))),
                  const SizedBox(height: 3),
                  if (d < 4 || (d == 4 && _checkedIn))
                    Icon(PhosphorIcons.check(PhosphorIconsStyle.bold),
                        size: 14, color: PandaColors.sky)
                  else
                    Text('+${d * 10}',
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                ]),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 12),
        _tap(
          radius: BorderRadius.circular(PandaRadius.pill),
          onTap: () {
            if (_checkedIn) {
              _toast(context, 'سجلت اليوم خلاص، ارجع غدوة لنقاط أكثر.');
              return;
            }
            setState(() => _checkedIn = true);
            _toast(context, 'زادت نقاطك وكوبون اليوم انضاف لحسابك.');
          },
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 22),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: PandaColors.sky,
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              boxShadow: _shadow1,
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (_checkedIn) ...[
                Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                    size: 20, color: PandaColors.ink),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                    _checkedIn
                        ? 'تم تسجيل اليوم — نقاطك زادت'
                        : 'سجّل اليوم واجمع نقاطك',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 15.5,
                        height: 1.55,
                        fontWeight: FontWeight.w800,
                        color: PandaColors.ink)),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  // .orderstrip white r16 padding13/14 margin-top12 gap12, .ric42 soft
  // r13 icon23, h4 14, p 12.5 g500, .pill.sky final 12.5 pad5/12.
  Widget _orderBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: _tap(
        radius: BorderRadius.circular(PandaRadius.md),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const Scaffold(
                body: SafeArea(
                    child: SingleChildScrollView(
                        padding: EdgeInsets.all(16),
                        child: CustomerTrackingSection()))))),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(PandaRadius.md),
            boxShadow: _shadow1,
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
                child: Icon(PhosphorIcons.package(PhosphorIconsStyle.duotone),
                    size: 23, color: PandaColors.deep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('طلبك في جولة مجمّعة — أنت الوقفة الجاية'),
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    const Text(
                        'طلب #A-1042 · سماعات + حقيبة من متجرين · كاش 584 د.ل عند الاستلام · رمز التسليم 4821',
                        style: TextStyle(fontSize: 12.5, color: _g500)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: PandaColors.softBlue,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                ),
                child: Text(tr('تتبع'),
                    style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.55,
                        fontWeight: FontWeight.w700,
                        color: PandaColors.deep)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // .supplier white r16 padding14 gap12 margin-bottom9, avatar48 ink
  // sky letter19, h4 14.5 seal16 ok gap5, p final 13/1.7 #405767,
  // .why deep w600, .rate star15 amber + 16 w800, label10.5.
  Widget _suppliers(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < _stores.length; i++)
          _Rise(
            index: i,
            small: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _tap(
                radius: BorderRadius.circular(PandaRadius.md),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => StoreScreen(store: _toStore(i))),
                ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(PandaRadius.md),
                    boxShadow: _shadow1,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: PandaColors.ink,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(_stores[i].avatar,
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: PandaColors.sky)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Flexible(
                                child: Text(_stores[i].name,
                                    style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800)),
                              ),
                              const SizedBox(width: 5),
                              Icon(
                                  PhosphorIcons.sealCheck(
                                      PhosphorIconsStyle.fill),
                                  size: 16,
                                  color: PandaColors.success),
                            ]),
                            const SizedBox(height: 3),
                            Text(_stores[i].meta,
                                style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.7,
                                    color: Color(0xFF405767))),
                            Text(_stores[i].why,
                                style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.7,
                                    fontWeight: FontWeight.w600,
                                    color: PandaColors.deep)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        children: [
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                                size: 15, color: PandaColors.amber),
                            const SizedBox(width: 3),
                            Text(_stores[i].rating,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w800)),
                          ]),
                          Text(tr('تقييم'),
                              style: const TextStyle(
                                  fontSize: 10.5, color: _g500)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Store _toStore(int i) {
    final s = _stores[i];
    return Store(
      id: 'home-s${i + 1}',
      name: s.name,
      city: s.meta.split(' · ').first,
      rating: double.parse(s.rating),
      ratingCount: 0,
      completedOrders: i == 0 ? 1284 : (i == 1 ? 860 : 0),
      onTimePercent: i == 0 ? 96 : 0,
      responseLabel: i == 0
          ? 'يرد خلال ساعة'
          : (i == 1 ? 'يرد خلال ساعتين' : 'متجر جديد موثّق'),
      yearsLabel: '',
      recommendationReason: s.why.replaceFirst('سبب الترشيح: ', ''),
      isNew: i == 2,
    );
  }

  // .feedtabs gap7 padding2/16/4 bleed -16, <=520px wrap no bleed;
  // final button font14 min44 padding9/15 gap6, on=ink/white.
  Widget _feedTabs(BuildContext context, double width) {
    final labels = [
      tr('الكل'),
      tr('جديد'),
      tr('الأكثر مبيعاً'),
      tr('أكبر خصم'),
      tr('اختيار ATLAS')
    ];
    final icons = <IconData?>[
      null,
      PhosphorIcons.sparkle(),
      PhosphorIcons.fire(),
      PhosphorIcons.tag(),
      PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
    ];
    Widget tab(int i) {
      final on = _feedTab == i;
      return _tap(
        radius: BorderRadius.circular(PandaRadius.pill),
        onTap: () => setState(() => _feedTab = i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: AtlasMotion.ease,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          decoration: BoxDecoration(
            color: on ? PandaColors.ink : Colors.white,
            borderRadius: BorderRadius.circular(PandaRadius.pill),
            border: on ? null : Border.all(color: _g150),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icons[i] != null) ...[
              Icon(icons[i], size: 16, color: on ? Colors.white : _g700),
              const SizedBox(width: 6),
            ],
            Text(labels[i],
                style: TextStyle(
                    fontSize: 14,
                    height: 1.55,
                    fontWeight: FontWeight.w700,
                    color: on ? Colors.white : _g700)),
          ]),
        ),
      );
    }

    if (width <= 520) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [for (var i = 0; i < labels.length; i++) tab(i)],
        ),
      );
    }
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(vertical: 2),
        itemCount: labels.length,
        separatorBuilder: (a, b) => const SizedBox(width: 7),
        itemBuilder: (context, i) => tab(i),
      ),
    );
  }

  // .grid 2col gap11 margin-top11; rows stretch to the tallest card
  // (thumb heights 146/118/98 differ per product, as in preview).
  Widget _feedGrid(BuildContext context) {
    final feed = _feed;
    return Padding(
      padding: const EdgeInsets.only(top: 11),
      child: Column(
        children: [
          for (var r = 0; r < feed.length; r += 2) ...[
            if (r > 0) const SizedBox(height: 11),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                      child: _HomeCard(
                          key: ValueKey(feed[r].name),
                          product: feed[r],
                          onTap: () => _openProduct(feed[r]))),
                  const SizedBox(width: 11),
                  Expanded(
                    child: r + 1 < feed.length
                        ? _HomeCard(
                            key: ValueKey(feed[r + 1].name),
                            product: feed[r + 1],
                            onTap: () => _openProduct(feed[r + 1]))
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // .protect soft r16 padding13/14 margin-top16 gap11, icon24 deep;
  // p final 13.5/1.85 g700, more inline deep w800 -> protection page.
  Widget _protect(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: PandaColors.softBlue,
        borderRadius: BorderRadius.circular(PandaRadius.md),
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
                    text: 'حماية طلب ATLAS: ',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                const TextSpan(
                    text: 'خلّص وكلّم داخل التطبيق بس، وحقك محفوظ. '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: _tap(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const ProtectionScreen())),
                    child: Text(tr('اعرف حمايتك بالتفصيل'),
                        style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.85,
                            fontWeight: FontWeight.w800,
                            color: PandaColors.deep)),
                  ),
                ),
              ]),
              style:
                  const TextStyle(fontSize: 13.5, height: 1.85, color: _g700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Preview .card: thumb tint+icon54 (h 146/118/98), .off, .adtag
/// إعلان, .heart 38 white.85, .bd padding10/11/12, h4 final
/// 14/1.65 min46, priceline margin5 gap7, tagrow margin6 gap5,
/// soldline margin7, meta margin3 (both final 12.5/1.55).
class _HomeCard extends StatefulWidget {
  const _HomeCard({super.key, required this.product, required this.onTap});
  final _HP product;
  final VoidCallback onTap;

  @override
  State<_HomeCard> createState() => _HomeCardState();
}

class _HomeCardState extends State<_HomeCard> {
  bool _fav = false;
  int _pop = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final (_, iconColor) = _tint(p.tint);
    return _tap(
      radius: BorderRadius.circular(PandaRadius.md),
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(PandaRadius.md),
          boxShadow: _shadow1,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(PandaRadius.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    height: p.thumbH,
                    width: double.infinity,
                    decoration: _thumbDeco(p.tint),
                    child: Icon(p.icon, size: 54, color: iconColor),
                  ),
                  if (p.off > 0)
                    PositionedDirectional(
                        start: 8, top: 8, child: _offTagStatic(p.off)),
                  if (p.ad)
                    PositionedDirectional(
                      start: 8,
                      bottom: 8,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xB80C0E12),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(tr('إعلان'),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.55)),
                          ),
                        ),
                      ),
                    ),
                  PositionedDirectional(
                    end: 6,
                    top: 6,
                    child: Semantics(
                      button: true,
                      label: tr('المفضلة'),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _fav = !_fav;
                            _pop++;
                          });
                          _toast(
                              context,
                              _fav
                                  ? 'انضاف للمفضلة، وننبهك لو نقص سعره.'
                                  : 'انشال من المفضلة.');
                        },
                        child: ClipOval(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: Color(0xD9FFFFFF),
                                shape: BoxShape.circle,
                                boxShadow: _shadow1,
                              ),
                              child: TweenAnimationBuilder<double>(
                                key: ValueKey(_pop),
                                tween: Tween(begin: 0.75, end: 1),
                                duration: const Duration(milliseconds: 350),
                                curve: const Cubic(0.3, 1.28, 0.35, 1),
                                builder: (_, v, child) =>
                                    Transform.scale(scale: v, child: child),
                                child: Icon(
                                  _fav
                                      ? PhosphorIcons.heart(
                                          PhosphorIconsStyle.fill)
                                      : PhosphorIcons.heart(),
                                  size: 19,
                                  color: _fav ? PandaColors.badgeRed : _g700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 10, 11, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 46,
                      child: Text(p.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14,
                              height: 1.65,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 7,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('${p.price} د.ل',
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w900)),
                        Text('${p.old} د.ل',
                            style: const TextStyle(
                                fontSize: 12,
                                color: _g500,
                                decoration: TextDecoration.lineThrough)),
                      ],
                    ),
                    if (p.choice || p.ship || p.isNew) ...[
                      const SizedBox(height: 6),
                      Wrap(spacing: 5, runSpacing: 5, children: [
                        if (p.choice)
                          _mtag(tr('اختيار ATLAS'), PandaColors.ink,
                              PandaColors.sky),
                        if (p.ship)
                          _mtag('توصيل مجاني', PandaColors.okBg,
                              PandaColors.success),
                        if (p.isNew)
                          _mtag(
                              tr('جديد'), PandaColors.warnBg, PandaColors.warn),
                      ]),
                    ],
                    const SizedBox(height: 7),
                    Row(children: [
                      Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                          size: 13, color: PandaColors.amber),
                      const SizedBox(width: 4),
                      Text(p.rating,
                          style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.55,
                              fontWeight: FontWeight.w800)),
                      Flexible(
                        child: Text(' · انباع ${p.sold}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12.5, height: 1.55, color: _g500)),
                      ),
                    ]),
                    const SizedBox(height: 3),
                    Row(children: [
                      Flexible(
                        child: Text(p.store,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12.5, height: 1.55, color: _g500)),
                      ),
                      const Text(' · ',
                          style: TextStyle(
                              fontSize: 12.5, height: 1.55, color: _g500)),
                      Icon(PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
                          size: 13, color: PandaColors.success),
                      const SizedBox(width: 4),
                      const Text('موثّق',
                          style: TextStyle(
                              fontSize: 12.5, height: 1.55, color: _g500)),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mtag(String label, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
        child: Text(label,
            style: TextStyle(
                fontSize: 11.5,
                height: 1.5,
                fontWeight: FontWeight.w700,
                color: fg)),
      );
}

Widget _offTagStatic(int off) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: PandaColors.badgeRed,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text('-$off%',
          style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              height: 1.55)),
    );
