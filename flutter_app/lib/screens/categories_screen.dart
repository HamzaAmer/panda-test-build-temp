import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'gaps.dart';
import 'product_screen.dart';
import 'rfq_screen.dart';

/// Categories VIP screen — element-for-element match with the approved
/// ATLAS preview (vip-hero, numbered trending, photo rail + pane,
/// subcategory tiles, category picks, curated collections, protection).
/// TODO(codex): categories/subcategories/counts from Supabase.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  int _selected = 0;
  int _curatedTab = 0;
  bool _loadingPane = false;
  String _query = '';
  Timer? _timer;
  final _searchController = TextEditingController();
  final _railController = ScrollController();

  @override
  void dispose() {
    _timer?.cancel();
    _searchController.dispose();
    _railController.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index == _selected && !_loadingPane) return;
    setState(() {
      _selected = index;
      _loadingPane = true;
    });
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _loadingPane = false);
    });
  }

  List<(int, SubCategory)> get _hits {
    final q = _query;
    if (q.isEmpty) return const [];
    final hits = <(int, SubCategory)>[];
    for (var i = 0; i < DemoData.categories.length; i++) {
      final c = DemoData.categories[i];
      for (final s in c.subs) {
        if (s.name.contains(q) || c.name.contains(q)) hits.add((i, s));
      }
    }
    return hits;
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
      children: [
        StaggeredEntrance(index: 0, child: _vipHero(context)),
        if (_query.isEmpty) ...[
          StaggeredEntrance(index: 1, child: _trending(context)),
          StaggeredEntrance(index: 2, child: _panes(context)),
          StaggeredEntrance(index: 3, child: _collections(context)),
        ] else
          _results(context),
      ],
    );
  }

  // ---- VIP hero (preview .vip-hero) ----
  Widget _vipHero(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF123A52), PandaColors.ink],
          stops: [0, 0.72],
        ),
        boxShadow: [
          BoxShadow(
            color: PandaColors.ink.withValues(alpha: 0.28),
            blurRadius: 44,
            offset: const Offset(0, 22),
          ),
        ],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -40,
            top: -60,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  PandaColors.sky.withValues(alpha: 0.38),
                  PandaColors.sky.withValues(alpha: 0),
                ]),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22)),
                    ),
                    child: Icon(
                        PhosphorIcons.crown(PhosphorIconsStyle.duotone),
                        size: 29,
                        color: PandaColors.sky),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 4),
                        decoration: BoxDecoration(
                          color: PandaColors.sky.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                              color: PandaColors.sky.withValues(alpha: 0.35)),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(
                              PhosphorIcons.sparkle(
                                  PhosphorIconsStyle.fill),
                              size: 13,
                              color: PandaColors.sky),
                          const SizedBox(width: 6),
                          const Text('ATLAS VIP',
                              style: TextStyle(
                                  color: PandaColors.sky,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800)),
                        ]),
                      ),
                      const SizedBox(height: 5),
                      const Text('الفئات',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              height: 1.2,
                              fontWeight: FontWeight.w900)),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 11, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text('بيانات معاينة',
                        style: TextStyle(
                            color: Color(0xFFD6E7F2),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'تصفّح على مهلك: فئات مرتّبة بعناية، ومتاجر موثقة، '
                'ومختارات تناسب ذوقك — كأنك داخل صالة خاصة.',
                style: TextStyle(
                    color: Color(0xFFC7DCEA), fontSize: 13.5, height: 1.8),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(6, 5, 14, 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28)),
                    ),
                    child: Row(children: [
                      Icon(PhosphorIcons.magnifyingGlass(),
                          size: 20, color: PandaColors.sky),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) =>
                              setState(() => _query = v.trim()),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14.5),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            hintText: 'دوّر داخل الفئات... سماعات، عطور، أثاث',
                            hintStyle: TextStyle(
                                color: Color(0xFFA9C2D4), fontSize: 14.5),
                            contentPadding:
                                EdgeInsets.symmetric(vertical: 11),
                          ),
                        ),
                      ),
                      if (_query.isNotEmpty)
                        InkWell(
                          onTap: _clearSearch,
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(PhosphorIcons.x(),
                                size: 17, color: Colors.white),
                          ),
                        ),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _stat('12', 'فئة رئيسية'),
                  const SizedBox(width: 8),
                  _stat('+240', 'متجر موثّق'),
                  const SizedBox(width: 8),
                  _stat('+18 ألف', 'منتج جاهز'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900)),
          Text(label,
              style:
                  const TextStyle(color: Color(0xFFA9C2D4), fontSize: 10.5)),
        ]),
      ),
    );
  }

  // ---- numbered trending (preview .vip-trend) ----
  Widget _trending(BuildContext context) {
    const items = ['سماعات عزل ضوضاء', 'ساعة ذكية', 'باور بانك', 'عطر شرقي'];
    const queries = ['سماعات', 'ساعة', 'باور', 'عطر'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(PhosphorIcons.fire(PhosphorIconsStyle.fill),
                size: 18, color: PandaColors.badgeRed),
            const SizedBox(width: 6),
            const Text('رائج الآن',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
          ]),
          for (var i = 0; i < items.length; i++)
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              elevation: 1,
              shadowColor: PandaColors.ink.withValues(alpha: 0.08),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () {
                  _searchController.text = queries[i];
                  setState(() => _query = queries[i]);
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsets.fromLTRB(13, 8, 10, 8),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                          color: PandaColors.ink, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Text('${i + 1}',
                          style: const TextStyle(
                              color: PandaColors.sky,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 7),
                    Text(items[i],
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: PandaColors.grey700)),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---- two panes: photo rail + pane ----
  Widget _panes(BuildContext context) {
    final category = DemoData.categories[_selected];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rail(context),
        const SizedBox(width: 12),
        Expanded(
          child: _loadingPane ? _skeleton() : _pane(context, category),
        ),
      ],
    );
  }

  Widget _rail(BuildContext context) {
    return Container(
      width: 86,
      height: 560,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
              color: PandaColors.ink.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Stack(
        children: [
          // Sliding sky indicator bar (preview .catpill).
          AnimatedPositionedDirectional(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutBack,
            start: 0,
            top: _selected * 82.0 + 8,
            child: Container(
              width: 4,
              height: 47,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [PandaColors.sky, PandaColors.deep],
                ),
                boxShadow: [
                  BoxShadow(
                      color: PandaColors.sky.withValues(alpha: 0.75),
                      blurRadius: 14,
                      offset: const Offset(0, 4)),
                ],
              ),
            ),
          ),
          ListView.builder(
            controller: _railController,
            itemCount: DemoData.categories.length,
            itemExtent: 82,
            itemBuilder: (context, i) {
              final c = DemoData.categories[i];
              final active = i == _selected;
              return InkWell(
                onTap: () => _select(i),
                borderRadius: BorderRadius.circular(19),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(19),
                    gradient: active
                        ? const LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: [Color(0xF2EAF7FD), Color(0x8CFFFFFF)],
                          )
                        : null,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedScale(
                        scale: active ? 1.07 : 1,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutBack,
                        child: Container(
                          width: 47,
                          height: 47,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: active
                                ? [
                                    const BoxShadow(
                                        color: Colors.white,
                                        spreadRadius: 2),
                                    const BoxShadow(
                                        color: PandaColors.sky,
                                        spreadRadius: 4),
                                    BoxShadow(
                                        color: PandaColors.sky
                                            .withValues(alpha: 0.55),
                                        blurRadius: 22,
                                        offset: const Offset(0, 10)),
                                  ]
                                : [
                                    BoxShadow(
                                        color: PandaColors.ink
                                            .withValues(alpha: 0.14),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3)),
                                  ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.asset(
                              c.imageUrl,
                              fit: BoxFit.cover,
                              semanticLabel: c.name,
                              errorBuilder: (context, error, stack) =>
                                  ColoredBox(
                                color: PandaColors.softBlue,
                                child: Icon(c.icon,
                                    size: 24, color: PandaColors.deep),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        c.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.35,
                          fontWeight:
                              active ? FontWeight.w800 : FontWeight.w700,
                          color: active
                              ? PandaColors.deep
                              : PandaColors.grey500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _skeleton() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.92,
      children: List.generate(
        4,
        (_) => Container(
          height: 126,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            gradient: const LinearGradient(colors: [
              Color(0xFFE4F1F8),
              Colors.white,
              Color(0xFFE4F1F8),
            ]),
          ),
        ),
      ),
    );
  }

  (List<Color>, Color) _tint(int vt) {
    switch (vt) {
      case 2:
        return (
          const [Color(0xFF0C0E12), Color(0xFF14425C)],
          PandaColors.sky
        );
      case 3:
        return (const [Color(0xFFFFE9E9), Colors.white], const Color(0xFFC62828));
      case 4:
        return (const [Color(0xFFFFF3D6), Colors.white], PandaColors.warn);
      case 5:
        return (const [Color(0xFFE2F5EC), Colors.white], PandaColors.success);
      default:
        return (const [PandaColors.softBlue, Colors.white], PandaColors.deep);
    }
  }

  Widget _pane(BuildContext context, Category category) {
    final (orbColors, orbFg) = _tint(category.tint);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 13),
          child: Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: orbColors,
                ),
                boxShadow: [
                  BoxShadow(
                      color: PandaColors.ink.withValues(alpha: 0.08),
                      blurRadius: 14,
                      offset: const Offset(0, 5)),
                ],
              ),
              child: Icon(category.icon, size: 28, color: orbFg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category.name,
                      style: const TextStyle(
                          fontSize: 20,
                          height: 1.3,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(category.tagline,
                      style: const TextStyle(
                          fontSize: 12,
                          height: 1.6,
                          color: PandaColors.grey500)),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(
                color: PandaColors.softBlue,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
                    size: 13, color: PandaColors.deep),
                const SizedBox(width: 5),
                Text(category.countLabel,
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: PandaColors.deep)),
              ]),
            ),
          ]),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: category.subs.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 146,
          ),
          itemBuilder: (context, j) {
            final s = category.subs[j];
            final (thumbColors, thumbFg) = _tint((j % 5) + 1);
            return StaggeredEntrance(
              index: j,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(19),
                elevation: 1,
                shadowColor: PandaColors.ink.withValues(alpha: 0.08),
                child: InkWell(
                  borderRadius: BorderRadius.circular(19),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProductListScreen(
                        title: s.name,
                        note: 'قسم «${s.name}» من متاجر موثقة (معاينة) — '
                            'هذي عينة من منتجاته، ودوّر فوق لأي منتج ثاني.',
                        products: [
                          for (final pi in category.picks)
                            DemoData.products[pi % DemoData.products.length],
                        ],
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 74,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: thumbColors,
                            ),
                          ),
                          child: Icon(s.icon, size: 38, color: thumbFg),
                        ),
                        const SizedBox(height: 9),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Text(s.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.45,
                                  fontWeight: FontWeight.w800)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Text('${s.countLabel} · متاجر موثقة',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11, color: PandaColors.grey500)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        Row(children: [
          Icon(PhosphorIcons.crown(PhosphorIconsStyle.duotone),
              size: 21, color: PandaColors.deep),
          const SizedBox(width: 7),
          Text('مختارات من ${category.name}',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 11),
        _productGrid(context, [
          for (final pi in category.picks)
            DemoData.products[pi % DemoData.products.length],
        ]),
      ],
    );
  }

  Widget _productGrid(BuildContext context, List<Product> products) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 11,
        crossAxisSpacing: 11,
        mainAxisExtent: 282,
      ),
      itemBuilder: (context, j) => StaggeredEntrance(
        index: j,
        child: ProductCard(
          product: products[j],
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProductScreen(product: products[j]),
            ),
          ),
        ),
      ),
    );
  }

  // ---- curated collections + protection (preview .vip-coll) ----
  Widget _collections(BuildContext context) {
    const labels = ['مختارات لك', 'الأكثر طلباً في ليبيا', 'وصل حديثاً'];
    final icons = [
      PhosphorIcons.sparkle(PhosphorIconsStyle.duotone),
      PhosphorIcons.fire(PhosphorIconsStyle.duotone),
      PhosphorIcons.sealCheck(PhosphorIconsStyle.duotone),
    ];
    final list = [...DemoData.products];
    switch (_curatedTab) {
      case 1:
        list.sort((a, b) => b.sold.compareTo(a.sold));
      case 2:
        list.sort((a, b) => b.id.compareTo(a.id));
    }
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(PhosphorIcons.crown(PhosphorIconsStyle.duotone),
                size: 21, color: PandaColors.deep),
            const SizedBox(width: 7),
            const Text('مختارات خاصة',
                style:
                    TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 11),
          Row(
            children: [
              for (var i = 0; i < labels.length; i++) ...[
                if (i > 0) const SizedBox(width: 7),
                Expanded(
                  child: Material(
                    color: _curatedTab == i ? PandaColors.ink : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    elevation: _curatedTab == i ? 4 : 0,
                    shadowColor: PandaColors.ink.withValues(alpha: 0.22),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => setState(() => _curatedTab = i),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: _curatedTab == i
                              ? null
                              : Border.all(color: PandaColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(icons[i],
                                size: 17,
                                color: _curatedTab == i
                                    ? PandaColors.sky
                                    : PandaColors.deep),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(labels[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: _curatedTab == i
                                          ? Colors.white
                                          : PandaColors.grey700)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 11),
          _productGrid(context, list.take(4).toList()),
          Container(
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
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
                const Expanded(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(
                          text: 'تجربة VIP بحماية ATLAS: ',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      TextSpan(
                          text: 'كل فئة من متاجر موثقة، والدفع والكلام داخل '
                              'التطبيق بس، وحقك في الاسترجاع محفوظ.'),
                    ]),
                    style: TextStyle(
                        fontSize: 12.5,
                        height: 1.75,
                        color: PandaColors.grey700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---- in-category search results (preview .vip-results / .vip-empty) ----
  Widget _results(BuildContext context) {
    final hits = _hits;
    if (hits.isEmpty) {
      return Container(
        padding: const EdgeInsets.fromLTRB(22, 38, 22, 38),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
                color: PandaColors.ink.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6)),
          ],
        ),
        child: Column(children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [PandaColors.softBlue, Colors.white],
              ),
            ),
            child: Icon(
                PhosphorIcons.magnifyingGlass(PhosphorIconsStyle.duotone),
                size: 38,
                color: PandaColors.deep),
          ),
          const SizedBox(height: 15),
          Text('ما لقيناش «$_query» في الفئات',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          const Text(
            'جرّب كلمة ثانية، أو ابعث طلبك للمتاجر الموثقة '
            'وخليهم يتنافسوا عليك بعروض.',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 13, height: 1.8, color: PandaColors.grey500),
          ),
          const SizedBox(height: 17),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            OutlinedButton(
              onPressed: _clearSearch,
              child: const Text('امسح البحث'),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const RfqScreen()),
              ),
              child: const Text('انشر طلب مخصص'),
            ),
          ]),
        ]),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 0, 2, 11),
          child: Text('لقينا ${hits.length} قسم يطابق «$_query»:',
              style: const TextStyle(
                  fontSize: 13, color: PandaColors.grey500)),
        ),
        for (var j = 0; j < hits.length; j++) ...[
          if (j > 0) const SizedBox(height: 9),
          StaggeredEntrance(
            index: j,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              elevation: 1,
              shadowColor: PandaColors.ink.withValues(alpha: 0.08),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  final i = hits[j].$1;
                  _clearSearch();
                  _select(i);
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: 62),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                  child: Row(children: [
                    Builder(builder: (context) {
                      final (colors, fg) =
                          _tint(DemoData.categories[hits[j].$1].tint);
                      return Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: colors,
                          ),
                        ),
                        child: Icon(hits[j].$2.icon, size: 24, color: fg),
                      );
                    }),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(hits[j].$2.name,
                              style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.45,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text(
                              'في فئة ${DemoData.categories[hits[j].$1].name} · ${hits[j].$2.countLabel}',
                              style: const TextStyle(
                                  fontSize: 12, color: PandaColors.grey500)),
                        ],
                      ),
                    ),
                    Icon(PhosphorIcons.caretLeft(),
                        size: 18, color: PandaColors.grey300),
                  ]),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
