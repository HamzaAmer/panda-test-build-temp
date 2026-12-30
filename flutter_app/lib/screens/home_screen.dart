import 'dart:async';

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import 'additions.dart';
import 'gaps.dart';
import 'product_screen.dart';
import 'store_screen.dart';

/// Dense commerce home — pattern mix: Alibaba trust/RFQ, AliExpress
/// search+coins, SHEIN visual feed, Temu deals/coupons. PANDA identity.
/// TODO(codex): feed, flash sale, coupons and suppliers come from Supabase;
/// sponsored slots are labelled إعلان and never mix into natural ranking.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenRfq, required this.onOpenMessages});

  final VoidCallback onOpenRfq;
  final VoidCallback onOpenMessages;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _sortTab = 0;
  bool _checkedIn = false;
  Duration _flashLeft = const Duration(hours: 2, minutes: 14, seconds: 9);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_flashLeft > Duration.zero) {
          _flashLeft -= const Duration(seconds: 1);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _countdown {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(_flashLeft.inHours)}:${two(_flashLeft.inMinutes % 60)}:${two(_flashLeft.inSeconds % 60)}';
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
    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        _header(context),
        _searchBar(context),
        _trendingRow(context),
        _promoCarousel(context),
        _trustStrip(context),
        _flashSale(context),
        _coinsStrip(context),
        _rfqBanner(context),
        _orderBanner(context),
        SectionHeader(
          title: 'مورّدون موثّقون',
          actionLabel: 'شوف الكل',
          onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const SuppliersScreen())),
        ),
        ...DemoData.stores.map((s) => _supplierCard(context, s)),
        SectionHeader(title: 'مختار ليك'),
        _sortTabs(context),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.72,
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
        ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(
        children: [
          Icon(PhosphorIcons.pawPrint(PhosphorIconsStyle.fill),
              size: 34, color: PandaColors.ink),
          const SizedBox(width: 8),
          Text('PANDA', style: Theme.of(context).textTheme.headlineSmall),
          const Spacer(),
          IconButton(
            tooltip: 'الإشعارات',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
            icon: Badge(
              label: const Text('3'),
              backgroundColor: PandaColors.badgeRed,
              child: Icon(PhosphorIcons.bell()),
            ),
          ),
          IconButton(
            tooltip: 'الرسائل',
            onPressed: widget.onOpenMessages,
            icon: Icon(PhosphorIcons.chatCircle()),
          ),
        ],
      ),
    );
  }

  Widget _searchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        readOnly: true,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchFiltersScreen())),
        decoration: InputDecoration(
          hintText: 'ابحث',
          prefixIcon: Icon(PhosphorIcons.magnifyingGlass()),
          suffixIcon: IconButton(
            tooltip: 'ابحث بالصورة',
            // TODO(codex): image search — own in-platform model,
            // customer image never leaves to a third party.
            onPressed: () => imageSearchSheet(context),
            icon: Icon(PhosphorIcons.camera()),
          ),
        ),
      ),
    );
  }

  Widget _trendingRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(PhosphorIcons.fire(PhosphorIconsStyle.fill),
                  size: 16, color: PandaColors.badgeRed),
              const SizedBox(width: 4),
              const Text('رائج توا:', style: TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
          ...DemoData.trendingSearches.map(
            (t) => ActionChip(
              label: Text(t),
              visualDensity: VisualDensity.compact,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductListScreen(
                    title: t,
                    note: 'نتائج «$t» من متاجر موثقة — بيانات معاينة',
                    products: DemoData.products
                        .where((p) => p.name.contains(t))
                        .toList()
                      ..addAll(DemoData.products
                          .where((p) => !p.name.contains(t))),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _promoCarousel(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: InkWell(
        borderRadius: BorderRadius.circular(PandaRadius.lg),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => ProductListScreen(
                title: 'تخفيضات كبرى',
                note: 'عروض موسومة إعلان — بيانات معاينة',
                products: DemoData.products))),
        child: Container(
        height: 128,
        decoration: BoxDecoration(
          color: PandaColors.ink,
          borderRadius: BorderRadius.circular(PandaRadius.lg),
        ),
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: PandaColors.sky,
                      borderRadius: BorderRadius.circular(PandaRadius.sm),
                    ),
                    child: const Text('إعلان',
                        style: TextStyle(fontSize: 11, color: PandaColors.ink)),
                  ),
                  const SizedBox(height: 8),
                  const Text('تخفيضات كبرى حتى -60%',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800)),
                  const Text('من متاجر ليبية موثقة، والدفع والكلام داخل التطبيق بس.',
                      style: TextStyle(color: PandaColors.sky)),
                ],
              ),
            ),
            Icon(PhosphorIcons.megaphone(PhosphorIconsStyle.duotone),
                size: 64, color: PandaColors.sky),
          ],
        ),
        ),
      ),
    );
  }

  Widget _trustStrip(BuildContext context) {
    final items = [
      (PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone), 'حماية طلب'),
      (PhosphorIcons.mapPin(PhosphorIconsStyle.duotone), 'توصيل متتبع'),
      (PhosphorIcons.lock(PhosphorIconsStyle.duotone), 'دفع داخل التطبيق'),
      (PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.duotone), 'استرجاع حقك'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(children: [
        for (final (icon, label) in items)
          Expanded(
              child: InkWell(
            borderRadius: BorderRadius.circular(PandaRadius.md),
            onTap: () => demoSheet(
                context,
                Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sheetTitle(context, label,
                          'الدفع والكلام داخل التطبيق بس، وعندك حق الشكوى والاسترجاع لو صارت مشكلة — بيانات معاينة'),
                      SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                              onPressed: () =>
                                  Navigator.of(context).pop(),
                              child: const Text('تمام'))),
                    ])),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: [
                Icon(icon, size: 28, color: PandaColors.deep),
                const SizedBox(height: 4),
                Text(label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600)),
              ]),
            ),
          )),
      ]),
    );
  }

  Widget _orderBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Card(child: ListTile(
        leading: Icon(PhosphorIcons.motorcycle(PhosphorIconsStyle.duotone), size: 34, color: PandaColors.deep),
        title: const Text('طلبك في الطريق', style: TextStyle(fontWeight: FontWeight.w800)),
        subtitle: const Text('طلب #P-1042 · المندوب استلم من المتجر ومتوجه ليك · تابع خطوة بخطوة'),
        trailing: const Chip(label: Text('تتبع')),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const Scaffold(body: SafeArea(child: SingleChildScrollView(padding: EdgeInsets.all(16), child: CustomerTrackingSection()))))),
      )),
    );
  }

  Widget _flashSale(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
          child: Row(
            children: [
              Icon(PhosphorIcons.lightning(PhosphorIconsStyle.fill),
                  color: PandaColors.badgeRed),
              const SizedBox(width: 6),
              Text('فلاش سيل', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: PandaColors.ink,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                ),
                child: Text(_countdown,
                    style: priceStyle(size: 14, color: PandaColors.sky)),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: DemoData.products.length,
            separatorBuilder: (a, b) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final p = DemoData.products[i];
              return SizedBox(
                width: 140,
                child: Card(
                  child: InkWell(
                    onTap: () => openProduct(context, p),
                    borderRadius: BorderRadius.circular(PandaRadius.card),
                    child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.network(p.imageUrl, height: 54, width: double.infinity, fit: BoxFit.cover, errorBuilder: (a, b, c) => Icon(p.icon, size: 40, color: PandaColors.deep)),
                        const SizedBox(height: 6),
                        Row(children: [
                          Flexible(child: Text('${p.price.toStringAsFixed(0)} د.ل', maxLines: 1, softWrap: false, style: priceStyle(size: 16))),
                          const SizedBox(width: 6),
                          Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: PandaColors.badgeRed, borderRadius: BorderRadius.circular(999)), child: Text('-${p.discountPercent}%', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800))),
                        ]),
                        Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: (p.sold % 100) / 100,
                          color: PandaColors.badgeRed,
                          backgroundColor: PandaColors.softBlue,
                        ),
                        const SizedBox(height: 4),
                        const Text('قريب يخلص', style: TextStyle(fontSize: 11)),
                      ],
                    ),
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

  Widget _coinsStrip(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(PhosphorIcons.coins(PhosphorIconsStyle.duotone),
                  size: 34, color: PandaColors.deep),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('نقاطي وكوبوناتي',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    Text('عندك كوبونات جاهزة — بيانات معاينة',
                        style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              FilledButton.tonal(
                onPressed: () async {
                  await Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => const CouponsScreen()));
                  if (mounted) setState(() => _checkedIn = true);
                },
                child: Text(_checkedIn ? 'كوبوناتي' : 'تسجيل يومي'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rfqBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: InkWell(
        onTap: widget.onOpenRfq,
        borderRadius: BorderRadius.circular(PandaRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: PandaColors.deep,
            borderRadius: BorderRadius.circular(PandaRadius.lg),
          ),
          child: Row(
            children: [
              Icon(PhosphorIcons.clipboardText(PhosphorIconsStyle.duotone),
                  size: 44, color: Colors.white),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('السوق العكسي — اطلب عروض',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800)),
                    Text('اكتب شن تحتاج والمتاجر الموثقة تبعتلك عروضها',
                        style: TextStyle(color: PandaColors.softBlue)),
                  ],
                ),
              ),
              Icon(PhosphorIcons.caretLeft(), color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  Widget _supplierCard(BuildContext context, Store s) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Card(
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => StoreScreen(store: s)),
          ),
          borderRadius: BorderRadius.circular(PandaRadius.md),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
                        size: 30, color: PandaColors.deep),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(s.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                    ),
                    const VerifiedBadge(compact: true),
                  ],
                ),
                const SizedBox(height: 8),
                if (s.isNew)
                  const Text('متجر جديد — لسه ما عنداش أرقام ثقة بعد')
                else
                  Text(
                    'تقييم ${s.rating} (${s.ratingCount}) · ${s.completedOrders} طلب مكتمل · '
                    'تسليم في الوقت ${s.onTimePercent}% · ${s.responseLabel}',
                    style: const TextStyle(fontSize: 13),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(PhosphorIcons.sparkle(PhosphorIconsStyle.fill),
                        size: 15, color: PandaColors.deep),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text('علاش نرشحوه: ${s.recommendationReason}',
                          style: const TextStyle(
                              fontSize: 12, color: PandaColors.mutedText)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sortTabs(BuildContext context) {
    const labels = ['الكل', 'جديد', 'الأكثر مبيعاً', 'أكبر خصم', 'اختيار PANDA'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Wrap(
        spacing: 8,
        children: List.generate(
          labels.length,
          (i) => ChoiceChip(
            label: Text(labels[i]),
            selected: _sortTab == i,
            onSelected: (_) => setState(() => _sortTab = i),
          ),
        ),
      ),
    );
  }
}
