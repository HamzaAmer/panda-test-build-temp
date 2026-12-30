import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import 'additions.dart';
import 'gaps.dart';
import 'product_screen.dart';

/// Store page: verified badge explains itself, real trust numbers,
/// «متجر جديد» instead of misleading zeros, follow + chat entry.
/// TODO(codex): store stats are computed from real orders/messages
/// (response time = first customer message → first real store reply).
class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, required this.store});

  final Store store;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  bool _following = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final products =
        DemoData.products.where((p) => p.storeName == s.name).toList();
    return Scaffold(
      appBar: AppBar(title: Text(s.name)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Container(
            color: PandaColors.ink,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
                        size: 52, color: PandaColors.sky),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800)),
                          Text('${s.city} · ${s.yearsLabel}',
                              style: const TextStyle(color: PandaColors.sky)),
                        ],
                      ),
                    ),
                    const VerifiedBadge(),
                  ],
                ),
                const SizedBox(height: 16),
                if (s.isNew)
                  const Text(
                    'متجر جديد — لسه ما عنداش أرقام ثقة بعد. '
                    'طلبك محمي بنفس حماية أي متجر.',
                    style: TextStyle(color: Colors.white),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _stat('${s.rating}', 'التقييم (${s.ratingCount})'),
                      _stat('${s.completedOrders}', 'طلب مكتمل'),
                      _stat('${s.onTimePercent}%', 'تسليم في الوقت'),
                      _stat(s.responseLabel.replaceAll('يرد ', ''), 'سرعة الرد'),
                    ],
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () =>
                            setState(() => _following = !_following),
                        icon: Icon(_following
                            ? PhosphorIcons.check()
                            : PhosphorIcons.plus()),
                        label: Text(_following ? 'تتابع فيه' : 'تابع المتجر'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white),
                        // TODO(codex): open in-app conversation with store.
                        onPressed: () => openChat(context, s.name),
                        icon: Icon(PhosphorIcons.chatCircle()),
                        label: const Text('كلم المتجر'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          StoreRatingsSection(storeName: s.name),
          const SectionHeader(title: 'منتجات المتجر'),
          if (products.isEmpty)
            EmptyState(
              icon: PhosphorIcons.package(),
              title: 'ما فيش منتجات معروضة توا',
              message: 'تابع المتجر باش يوصلك جديد منتجاته.',
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemCount: products.length,
                itemBuilder: (context, i) => ProductCard(
                  product: products[i],
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProductScreen(product: products[i]),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: priceStyle(size: 17, color: Colors.white)),
        Text(label,
            style: const TextStyle(color: PandaColors.sky, fontSize: 11)),
      ],
    );
  }
}
