import 'dart:async';

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'additions.dart';
import 'gaps.dart';
import 'product_screen.dart';
import 'search_screen.dart';
import 'store_screen.dart';

/// Dense commerce home — pixel-matched to the approved ATLAS preview
/// (panda-platform-ui-preview #v-home): glass header, pill search with
/// ابحث button, 3-slide promo, trust cards, flash sale, gradient reward
/// cards, ink check-in, RFQ gradient, order strip, supplier rows,
/// feed tabs + product grid, protection strip.
/// TODO(codex): feed, flash sale, coupons and suppliers come from Supabase;
/// sponsored slots are labelled إعلان and never mix into natural ranking.
class HomeScreen extends StatefulWidget {
  const HomeScreen(
      {super.key, required this.onOpenRfq, required this.onOpenMessages});

  final VoidCallback onOpenRfq;
  final VoidCallback onOpenMessages;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _sortTab = 0;
  int _promo = 0;
  bool _checkedIn = false;
  Timer? _timer;
  Timer? _promoTimer;

  static const _shadow1 = [
    BoxShadow(color: Color(0x0D0C0E12), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0F0A6C8F), blurRadius: 14, offset: Offset(0, 4)),
  ];
  static const _shadow2 = [
    BoxShadow(color: Color(0x0F0C0E12), blurRadius: 6, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x1F0A6C8F), blurRadius: 34, offset: Offset(0, 14)),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _promoTimer = Timer.periodic(const Duration(milliseconds: 4200), (_) {
      if (mounted) setState(() => _promo = (_promo + 1) % 3);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _promoTimer?.cancel();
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

  List<Product> get _feed {
    final list = [...DemoData.products];
    switch (_sortTab) {
      case 1:
        list.sort((a, b) => b.id.compareTo(a.id));
      case 2:
        list.sort((a, b) => b.sold.compareTo(a.sold));
      case 3:
        list.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
      case 4:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    // Preview .screen padding:14px 16px 122px; header is glassbar above it.
    return Column(
      children: [
        _header(context),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 122),
            children: [
              StaggeredEntrance(index: 0, child: _searchBar(context)),
              StaggeredEntrance(index: 1, child: _trendingRow(context)),
              StaggeredEntrance(index: 2, child: _promoCarousel(context)),
              StaggeredEntrance(index: 3, child: _trustStrip(context)),
              StaggeredEntrance(index: 4, child: _flashSale(context)),
              StaggeredEntrance(index: 5, child: _coinsStrip(context)),
              StaggeredEntrance(index: 6, child: _rfqBanner(context)),
              StaggeredEntrance(index: 7, child: _orderBanner(context)),
              StaggeredEntrance(index: 8, child: _suppliers(context)),
              StaggeredEntrance(index: 9, child: _feedSection(context)),
              StaggeredEntrance(index: 10, child: _protect(context)),
            ],
          ),
        ),
      ],
    );
  }

  // .glassbar/.topbar: padding 6px 16px 8px, icon 38 r11, wordmark h36,
  // demo pill, bell with badge 3.
  Widget _header(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0x9EFFFFFF),
        border: Border(bottom: BorderSide(color: Color(0xBFFFFFFF))),
        boxShadow: [
          BoxShadow(
              color: Color(0x140A6C8F), blurRadius: 26, offset: Offset(0, 10)),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Row(
        children: [
          ClipRRect(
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
          const SizedBox(width: 9),
          const Text('أطلس',
              style: TextStyle(
                  fontSize: 30, height: 1.2, fontWeight: FontWeight.w900)),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: PandaColors.softBlue,
              borderRadius: BorderRadius.circular(PandaRadius.pill),
            ),
            child: const Text('معاينة — مش منشورة',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: PandaColors.deep)),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'الإشعارات',
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen())),
            icon: Badge(
              label: const Text('3'),
              backgroundColor: PandaColors.badgeRed,
              child: Icon(PhosphorIcons.bell(), size: 24),
            ),
          ),
        ],
      ),
    );
  }

  // .searchbar pill, padding 5, border 1.5 g150, cam circle 40 soft,
  // go ink pill min-height 40 padding 0 18.
  Widget _searchBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        border: Border.all(color: PandaColors.border, width: 1.5),
        boxShadow: _shadow1,
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const SearchFiltersScreen())),
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: Row(
                  children: [
                    Icon(PhosphorIcons.magnifyingGlass(),
                        size: 20, color: PandaColors.grey500),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text('دوّر على منتج أو متجر...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 14.5, color: PandaColors.grey500)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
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
          const SizedBox(width: 6),
          InkWell(
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchFiltersScreen())),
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
  }

  // .hotrow margin-top 11, chips white pill padding 6 12, 12.5 w600.
  Widget _trendingRow(BuildContext context) {
    const terms = ['سماعات عزل ضوضاء', 'ساعة ذكية', 'باور بانك'];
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
              const Text('رائج توا:',
                  style: TextStyle(fontSize: 12.5, color: PandaColors.grey500)),
            ],
          ),
          for (final t in terms)
            _hotChip(
                context,
                t,
                () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProductListScreen(
                          title: t,
                          note: 'نتائج «$t» من متاجر موثقة — بيانات معاينة',
                          products: DemoData.products,
                        ),
                      ),
                    )),
          _hotChip(context, 'طلب مخصص', widget.onOpenRfq),
        ],
      ),
    );
  }

  Widget _hotChip(BuildContext context, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PandaRadius.pill),
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(PandaRadius.pill),
          border: Border.all(color: PandaColors.border),
        ),
        child: Text(label,
            style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: PandaColors.grey700)),
      ),
    );
  }

  // .promo margin-top 16 r22 shadow2; slide padding 20 18 26 min-h128,
  // tag glass, h3 22 w900, p 13 #D6E7F2, dots bottom10 start18.
  Widget _promoCarousel(BuildContext context) {
    const slides = [
      (
        'تخفيضات كبرى حتى ‎-60%‎',
        'من متاجر ليبية موثقة، والدفع والكلام داخل التطبيق بس.',
        [Color(0xFF0A6C8F), PandaColors.ink],
        [0.0, 0.78]
      ),
      (
        'اختيار ATLAS: عروض مختارة ليك',
        'منتجات مفحوصة من متاجر عالية التقييم وتسليم في الوقت.',
        [Color(0xFF123A52), PandaColors.ink],
        [0.0, 0.78]
      ),
      (
        'جديد الموسم وصل توا',
        'أحدث ما نزل عند متاجر الملابس والعناية والبيت.',
        [PandaColors.sky, PandaColors.deep, PandaColors.ink],
        [0.0, 0.55, 1.0]
      ),
    ];
    final (title, body, colors, stops) = slides[_promo];
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(PandaRadius.lg),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => ProductListScreen(
                title: 'تخفيضات كبرى',
                note: 'عروض موسومة إعلان — بيانات معاينة',
                products: DemoData.products))),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 128),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: colors,
              stops: stops,
            ),
            borderRadius: BorderRadius.circular(PandaRadius.lg),
            boxShadow: _shadow2,
          ),
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 26),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0x29FFFFFF),
                      borderRadius: BorderRadius.circular(PandaRadius.pill),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(PhosphorIcons.megaphone(PhosphorIconsStyle.fill),
                          size: 13, color: Colors.white),
                      const SizedBox(width: 5),
                      const Text('إعلان',
                          style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          height: 1.35,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(body,
                      style: const TextStyle(
                          color: Color(0xFFD6E7F2), fontSize: 13, height: 1.7)),
                  const SizedBox(height: 14),
                ],
              ),
              PositionedDirectional(
                start: 0,
                bottom: 0,
                child: Row(
                  children: [
                    for (var i = 0; i < 3; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        margin: EdgeInsetsDirectional.only(end: i < 2 ? 5 : 0),
                        width: i == _promo ? 20 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == _promo
                              ? PandaColors.sky
                              : const Color(0x66FFFFFF),
                          borderRadius: BorderRadius.circular(PandaRadius.pill),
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

  // .trust grid 4 gap8 margin-top14; card white r16 padding 11 4 9,
  // icon 23 deep, label 11.5 w700 g700.
  Widget _trustStrip(BuildContext context) {
    final items = [
      (PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone), 'حماية طلب'),
      (PhosphorIcons.mapPin(PhosphorIconsStyle.duotone), 'توصيل متتبع'),
      (
        PhosphorIcons.creditCard(PhosphorIconsStyle.duotone),
        'دفع داخل التطبيق'
      ),
      (
        PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.duotone),
        'استرجاع حقك'
      ),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(PandaRadius.md),
                onTap: () => demoSheet(
                    context,
                    Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          sheetTitle(context, items[i].$2,
                              'الدفع والكلام داخل التطبيق بس، وعندك حق الشكوى والاسترجاع لو صارت مشكلة — بيانات معاينة'),
                          SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('تمام'))),
                        ])),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(4, 11, 4, 9),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(PandaRadius.md),
                    boxShadow: _shadow1,
                  ),
                  child: Column(
                    children: [
                      Icon(items[i].$1, size: 23, color: PandaColors.deep),
                      const SizedBox(height: 5),
                      Text(items[i].$2,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: PandaColors.grey700)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _sectionHead(BuildContext context, IconData icon, String title,
      {String? action,
      VoidCallback? onAction,
      Color iconColor = PandaColors.deep}) {
    // .sec margin 22 0 11; h3 17 w800 icon20; more 13 w700 deep + caret.
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 11),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 8),
          Text(title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const Spacer(),
          if (action != null)
            InkWell(
              onTap: onAction,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(action,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: PandaColors.deep)),
                const SizedBox(width: 3),
                Icon(PhosphorIcons.caretLeft(),
                    size: 15, color: PandaColors.deep),
              ]),
            ),
        ],
      ),
    );
  }

  // .flashhead + .cd boxes + .mini cards 128 gap10.
  Widget _flashSale(BuildContext context) {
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
              const Text('فلاش سيل',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(width: 9),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                decoration: BoxDecoration(
                  color: PandaColors.warnBg,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                ),
                child: const Text('ينتهي قريباً',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: PandaColors.warn)),
              ),
              const Spacer(),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  cdBox(h),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3),
                    child: Text(':',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: PandaColors.grey500)),
                  ),
                  cdBox(m),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3),
                    child: Text(':',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: PandaColors.grey500)),
                  ),
                  cdBox(s),
                ]),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 218,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: DemoData.products.length,
            separatorBuilder: (a, b) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final p = DemoData.products[i];
              final stock = 35 + (p.sold % 60);
              return SizedBox(
                width: 128,
                child: InkWell(
                  onTap: () => openProduct(context, p),
                  borderRadius: BorderRadius.circular(PandaRadius.md),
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
                            ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: Image.network(p.imageUrl,
                                  height: 86,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (a, b, c) => Container(
                                      height: 86,
                                      color: PandaColors.softBlue,
                                      child: Icon(p.icon,
                                          size: 40, color: PandaColors.deep))),
                            ),
                            if (p.discountPercent > 0)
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
                                  child: Text('-${p.discountPercent}%',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800)),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 36,
                          child: Text(p.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.5,
                                  fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Flexible(
                                child: Text('${p.price.toStringAsFixed(0)} د.ل',
                                    maxLines: 1,
                                    softWrap: false,
                                    style: priceStyle(size: 15))),
                            const SizedBox(width: 7),
                            Text('${p.oldPrice.toStringAsFixed(0)}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: PandaColors.grey500,
                                    decoration: TextDecoration.lineThrough)),
                          ],
                        ),
                        const SizedBox(height: 7),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(PandaRadius.pill),
                          child: LinearProgressIndicator(
                            value: stock / 100,
                            minHeight: 6,
                            color: PandaColors.badgeRed,
                            backgroundColor: PandaColors.grey100,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('انباع $stock% — الحق قبل ما يخلص',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: PandaColors.badgeRed)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // .reward gradient cards + .checkin ink card.
  Widget _coinsStrip(BuildContext context) {
    Widget rewardCard({
      required List<Color> colors,
      required IconData icon,
      required Widget title,
      required String body,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PandaRadius.md),
          child: Container(
            constraints: const BoxConstraints(minHeight: 86),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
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

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionHead(context, PhosphorIcons.ticket(PhosphorIconsStyle.duotone),
          'كوبونات ونقاط'),
      Row(children: [
        rewardCard(
          colors: const [PandaColors.deep, Color(0xFF0C2B3D)],
          icon: PhosphorIcons.ticket(PhosphorIconsStyle.duotone),
          title: Row(children: [
            const Text('كوبونات ',
                style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0x29FFFFFF),
                borderRadius: BorderRadius.circular(PandaRadius.pill),
              ),
              child: const Text('بيانات تجربة',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: PandaColors.sky)),
            ),
          ]),
          body: 'القيمة تجريبية ومش ثابتة — اضغط للجمع',
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const CouponsScreen())),
        ),
        const SizedBox(width: 10),
        rewardCard(
          colors: const [Color(0xFF123A52), PandaColors.ink],
          icon: PhosphorIcons.coins(PhosphorIconsStyle.duotone),
          title: const Text('نقاطي: 240',
              style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
          body: 'تتحول لخصم على طلبك',
          onTap: () => demoSheet(
              context,
              Column(mainAxisSize: MainAxisSize.min, children: [
                sheetTitle(context, 'نقاطي: 240',
                    'نقاطك 240 نقطة (معاينة) — تتحول لخصم على طلبك الجاي.'),
                FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('تمام'))
              ])),
        ),
      ]),
      const SizedBox(height: 12),
      Container(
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
            const Text('تسجيلك اليومي',
                style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          ]),
          const SizedBox(height: 5),
          const Text(
              'ادخل كل يوم واجمع نقاطاً وكوبونات — النقاط والكوبونات بيانات تجربة، وقيمها مش ثابتة قبل قرار الإدارة.',
              style: TextStyle(
                  fontSize: 12.5, height: 1.7, color: PandaColors.grey300)),
          const SizedBox(height: 12),
          Row(children: [
            for (var d = 1; d <= 7; d++) ...[
              if (d > 1) const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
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
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: PandaColors.sky,
                foregroundColor: PandaColors.ink,
                minimumSize: const Size(44, 48),
                textStyle: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 15,
                    fontWeight: FontWeight.w800),
              ),
              onPressed:
                  _checkedIn ? null : () => setState(() => _checkedIn = true),
              child: Text(_checkedIn
                  ? 'تم تسجيل اليوم — نقاطك زادت'
                  : 'سجّل اليوم واجمع نقاطك'),
            ),
          ),
        ]),
      ),
    ]);
  }

  // .rfqbanner gradient padding17 margin-top16 ric48 r15.
  Widget _rfqBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: InkWell(
        onTap: widget.onOpenRfq,
        borderRadius: BorderRadius.circular(PandaRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [PandaColors.deep, PandaColors.ink],
              stops: [0.0, 0.82],
            ),
            borderRadius: BorderRadius.circular(PandaRadius.lg),
            boxShadow: _shadow2,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0x24FFFFFF),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(PhosphorIcons.handshake(PhosphorIconsStyle.duotone),
                    size: 26, color: PandaColors.sky),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('السوق العكسي — اطلب وخلي المتاجر تتنافس',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            height: 1.5,
                            fontWeight: FontWeight.w800)),
                    SizedBox(height: 3),
                    Text(
                        'انشر حاجتك بكمية ومواصفات، واستقبل عروضاً من مورّدين موثقين تقارن بينها. أسعار جملة بشرائح كمية.',
                        style: TextStyle(
                            color: Color(0xFFCFE4F0),
                            fontSize: 12.5,
                            height: 1.65)),
                  ],
                ),
              ),
              const SizedBox(width: 13),
              Icon(PhosphorIcons.caretLeft(), size: 20, color: PandaColors.sky),
            ],
          ),
        ),
      ),
    );
  }

  // .orderstrip white r16 padding13 14 margin-top12 ric42 soft package.
  Widget _orderBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const Scaffold(
                body: SafeArea(
                    child: SingleChildScrollView(
                        padding: EdgeInsets.all(16),
                        child: CustomerTrackingSection()))))),
        borderRadius: BorderRadius.circular(PandaRadius.md),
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('طلبك في الطريق',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800)),
                    SizedBox(height: 2),
                    Text(
                        'طلب #A-1042 · المندوب استلم من المتجر ومتوجه ليك · تابع خطوة بخطوة',
                        style: TextStyle(
                            fontSize: 12.5, color: PandaColors.grey500)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                decoration: BoxDecoration(
                  color: PandaColors.softBlue,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                ),
                child: const Text('تتبع',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: PandaColors.deep)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // .supplier rows: avatar48 ink sky letter, seal ok, meta12, why deep,
  // rate at end.
  Widget _suppliers(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHead(
          context,
          PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
          'مورّدون موثقون قريبون منك',
          action: 'شوف الكل',
          onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SuppliersScreen())),
        ),
        for (final s in DemoData.stores)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => StoreScreen(store: s)),
              ),
              borderRadius: BorderRadius.circular(PandaRadius.md),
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
                      child: Text(s.name.characters.first,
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
                              child: Text(s.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                          Text(
                            s.isNew
                                ? 'متجر جديد — لسه ما عنداش أرقام ثقة بعد'
                                : '${s.city} · ${s.completedOrders} طلب مكتمل · تسليم في الوقت ${s.onTimePercent}% · ${s.responseLabel}',
                            style: const TextStyle(
                                fontSize: 12,
                                height: 1.65,
                                color: PandaColors.grey500),
                          ),
                          Text('علاش نرشحوه: ${s.recommendationReason}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.65,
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
                          Text(s.rating.toString(),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800)),
                        ]),
                        const Text('تقييم',
                            style: TextStyle(
                                fontSize: 10.5, color: PandaColors.grey500)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // .feedtabs horizontal + .grid gap11.
  Widget _feedSection(BuildContext context) {
    const labels = [
      'الكل',
      'جديد',
      'الأكثر مبيعاً',
      'أكبر خصم',
      'اختيار ATLAS'
    ];
    final icons = <IconData?>[
      null,
      PhosphorIcons.sparkle(),
      PhosphorIcons.fire(),
      PhosphorIcons.tag(),
      PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHead(
          context,
          PhosphorIcons.sparkle(PhosphorIconsStyle.duotone),
          'مختار ليك',
          action: 'بحث وفلاتر',
          onAction: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const SearchFiltersScreen())),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(vertical: 2),
            itemCount: labels.length,
            separatorBuilder: (a, b) => const SizedBox(width: 7),
            itemBuilder: (context, i) {
              final on = _sortTab == i;
              return InkWell(
                onTap: () => setState(() => _sortTab = i),
                borderRadius: BorderRadius.circular(PandaRadius.pill),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                  decoration: BoxDecoration(
                    color: on ? PandaColors.ink : Colors.white,
                    borderRadius: BorderRadius.circular(PandaRadius.pill),
                    border: on ? null : Border.all(color: PandaColors.border),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (icons[i] != null) ...[
                      Icon(icons[i],
                          size: 16,
                          color: on ? Colors.white : PandaColors.grey700),
                      const SizedBox(width: 6),
                    ],
                    Text(labels[i],
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: on ? Colors.white : PandaColors.grey700)),
                  ]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 11),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 11,
            crossAxisSpacing: 11,
            childAspectRatio: 0.60,
          ),
          itemCount: _feed.length,
          itemBuilder: (context, i) => ProductCard(
            product: _feed[i],
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProductScreen(product: _feed[i]),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // .protect soft r16 padding13 14 margin-top16.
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: 'حماية طلب ATLAS: ',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    TextSpan(
                        text:
                            'خلّص وكلّم داخل التطبيق بس، وبكذا حقك في الاسترجاع محفوظ لو صارت مشكلة. المواضع الممولة موسومة «إعلان»، والترتيب الطبيعي بقواعد وحدة على الكل.'),
                  ]),
                  style: TextStyle(fontSize: 13, height: 1.65),
                ),
                InkWell(
                  onTap: () => demoSheet(
                      context,
                      Column(mainAxisSize: MainAxisSize.min, children: [
                        sheetTitle(context, 'حماية طلب ATLAS',
                            'خلّص وكلّم داخل التطبيق بس، وحقك في الشكوى والاسترجاع محفوظ لو صارت مشكلة — بيانات معاينة'),
                        FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('تمام'))
                      ])),
                  child: const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('اعرف حمايتك بالتفصيل',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: PandaColors.deep)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
