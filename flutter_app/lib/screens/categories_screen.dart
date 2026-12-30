import 'dart:async';

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import 'gaps.dart';
import 'product_screen.dart';

/// Categories VIP screen (latest approved preview): dark luxury header,
/// glass search inside categories, numbered trending strip, two-pane
/// photo rail (approved 2026-12-30: category photos instead of icons,
/// sky vertical bar + ring/glow on active) + pane, skeleton, curated tabs.
/// TODO(codex): categories/subcategories/counts from Supabase; search
/// jumps to the matching category like the preview.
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

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _select(int index) {
    if (index == _selected) return;
    setState(() {
      _selected = index;
      _loadingPane = true;
    });
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _loadingPane = false);
    });
  }

  void _search(String value) {
    setState(() => _query = value.trim());
    if (_query.isEmpty) return;
    for (var i = 0; i < DemoData.categories.length; i++) {
      final c = DemoData.categories[i];
      if (c.name.contains(_query) ||
          c.subcategories.any((s) => s.contains(_query))) {
        _select(i);
        return;
      }
    }
  }

  bool get _noMatch =>
      _query.isNotEmpty &&
      !DemoData.categories.any((c) =>
          c.name.contains(_query) ||
          c.subcategories.any((s) => s.contains(_query)));

  @override
  Widget build(BuildContext context) {
    final category = DemoData.categories[_selected];
    return Column(
      children: [
        _vipHeader(context),
        _trendingStrip(context),
        Expanded(
          child: _noMatch
              ? EmptyState(
                  icon: PhosphorIcons.magnifyingGlass(),
                  title: 'ما لقيناش «$_query»',
                  message: 'جرّب كلمة ثانية، ولا اطلبها من السوق العكسي '
                      'وخلي المتاجر تبعتلك عروض.',
                  actionLabel: 'امسح البحث',
                  onAction: () => setState(() => _query = ''),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _rail(context),
                    Expanded(
                      child: _loadingPane
                          ? const SkeletonPane()
                          : _pane(context, category),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _vipHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      decoration: const BoxDecoration(
        color: PandaColors.ink,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(PhosphorIcons.crown(PhosphorIconsStyle.duotone),
                  size: 32, color: PandaColors.sky),
              const SizedBox(width: 10),
              const Text('الفئات',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800)),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: PandaColors.sky,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                ),
                child: const Text('PANDA VIP',
                    style: TextStyle(
                        color: PandaColors.ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text('كل شي تحتاجه في ليبيا، من متاجر موثّقة — بيانات معاينة',
              style: TextStyle(color: PandaColors.sky)),
          const SizedBox(height: 14),
          TextField(
            onChanged: _search,
            decoration: InputDecoration(
              hintText: 'دوّر داخل الفئات...',
              prefixIcon: Icon(PhosphorIcons.magnifyingGlass()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _trendingStrip(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: DemoData.trendingSearches.length,
        separatorBuilder: (a, b) => const SizedBox(width: 8),
        itemBuilder: (context, i) => ActionChip(
          avatar: Text('${i + 1}',
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: PandaColors.deep)),
          label: Text('رائج الآن: ${DemoData.trendingSearches[i]}'),
          onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => ProductListScreen(
                      title: DemoData.trendingSearches[i],
                      note: 'رائج الآن في ليبيا — بيانات معاينة',
                      products: DemoData.products))),
        ),
      ),
    );
  }

  Widget _rail(BuildContext context) {
    // Approved photo rail: rounded-square category photo + label under it,
    // active item gets a sky vertical bar, ring and glow (no icons here).
    // TODO(codex): imageUrl comes from backend/storage; demo URLs for now.
    return Container(
      width: 96,
      margin: const EdgeInsetsDirectional.only(start: 10, bottom: 110),
      child: GlassSurface(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: DemoData.categories.length,
          itemBuilder: (context, i) {
            final c = DemoData.categories[i];
            final active = i == _selected;
            return InkWell(
              onTap: () => _select(i),
              borderRadius: BorderRadius.circular(PandaRadius.md),
              child: Stack(
                children: [
                  PositionedDirectional(
                    start: 0,
                    top: 14,
                    bottom: 14,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      width: active ? 4 : 0,
                      decoration: BoxDecoration(
                        color: PandaColors.sky,
                        borderRadius: BorderRadius.circular(PandaRadius.pill),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: active
                                  ? PandaColors.sky
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                            boxShadow: active
                                ? [
                                    BoxShadow(
                                      color: PandaColors.sky
                                          .withValues(alpha: 0.45),
                                      blurRadius: 14,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : const [],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.network(
                              c.imageUrl,
                              fit: BoxFit.cover,
                              semanticLabel: c.name,
                              loadingBuilder: (context, child, progress) =>
                                  progress == null
                                      ? child
                                      : const ColoredBox(
                                          color: PandaColors.softBlue),
                              errorBuilder: (context, error, stack) =>
                                  ColoredBox(
                                color: PandaColors.softBlue,
                                child: Icon(c.icon,
                                    size: 26, color: PandaColors.deep),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          c.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                active ? FontWeight.w800 : FontWeight.w500,
                            color: PandaColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Product> _curatedProducts() {
    final list = [...DemoData.products];
    switch (_curatedTab) {
      case 1:
        list.sort((a, b) => b.sold.compareTo(a.sold));
      case 2:
        list.sort((a, b) => b.id.compareTo(a.id));
    }
    return list;
  }

  Widget _pane(BuildContext context, Category category) {
    const curatedLabels = ['مختارات لك', 'الأكثر طلباً في ليبيا', 'وصل حديثاً'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 16, 110),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(category.name,
                  style: Theme.of(context).textTheme.titleLarge),
            ),
            Text('${category.productCount} منتج',
                style: const TextStyle(color: PandaColors.mutedText)),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: category.subcategories
              .map(
                (s) => Card(
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => ProductListScreen(
                                title: s,
                                note:
                                    'من فئة ${category.name} · ${category.productCount} منتج — بيانات معاينة',
                                products: DemoData.products))),
                    borderRadius: BorderRadius.circular(PandaRadius.md),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(category.icon,
                            size: 30, color: PandaColors.deep),
                        const SizedBox(height: 6),
                        Text(s,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          children: List.generate(
            curatedLabels.length,
            (i) => ChoiceChip(
              label: Text(curatedLabels[i]),
              selected: _curatedTab == i,
              onSelected: (_) => setState(() => _curatedTab = i),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ..._curatedProducts().take(3).map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(p.imageUrl,
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            errorBuilder: (a, b, c) => Icon(p.icon,
                                size: 34, color: PandaColors.deep))),
                    title: Text(p.name, maxLines: 1),
                    subtitle: Text(
                        '${p.price.toStringAsFixed(0)} د.ل · تقييم ${p.rating}'),
                    trailing: Icon(PhosphorIcons.caretLeft()),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProductScreen(product: p),
                      ),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
