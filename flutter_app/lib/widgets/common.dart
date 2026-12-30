import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';

/// Small ribbon proving this build is preview/demo data.
class DemoRibbon extends StatelessWidget {
  const DemoRibbon({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 4),
      color: PandaColors.ink,
      child: Text(
        DemoData.bannerLabel,
        textAlign: TextAlign.center,
        style: const TextStyle(color: PandaColors.sky, fontSize: 11),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

/// Simple Liquid Glass surface: translucent, blurred, bright edge.
/// Text stays clear on top (DESIGN.md).
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = PandaRadius.lg,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.65)),
            boxShadow: [
              BoxShadow(
                color: PandaColors.ink.withValues(alpha: 0.10),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class ProductCard extends StatefulWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _fav = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.network(
                  p.imageUrl,
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 120, color: p.tint,
                    child: Icon(p.icon, size: 56, color: PandaColors.deep),
                  ),
                ),
                if (p.discountPercent > 0)
                  PositionedDirectional(
                    start: 8,
                    top: 8,
                    child: _Tag(
                      label: '-${p.discountPercent}%',
                      color: PandaColors.badgeRed,
                    ),
                  ),
                if (p.sponsored)
                  const PositionedDirectional(
                    end: 8,
                    top: 8,
                    child: _Tag(label: 'إعلان', color: PandaColors.ink),
                  ),
                PositionedDirectional(
                  end: 4,
                  bottom: 4,
                  child: IconButton(
                    tooltip: 'المفضلة',
                    onPressed: () => setState(() => _fav = !_fav),
                    icon: Icon(
                      _fav
                          ? PhosphorIcons.heart(PhosphorIconsStyle.fill)
                          : PhosphorIcons.heart(),
                      color: _fav ? PandaColors.badgeRed : PandaColors.mutedText,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('${p.price.toStringAsFixed(0)} د.ل',
                          style: priceStyle(size: 17)),
                      const SizedBox(width: 6),
                      Text(
                        '${p.oldPrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: PandaColors.mutedText,
                          decoration: TextDecoration.lineThrough,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                          size: 14, color: PandaColors.amber),
                      const SizedBox(width: 3),
                      Text('${p.rating} · انباع ${p.sold}',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  if (p.freeShipping)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text('شحن مجاني',
                          style: TextStyle(
                              fontSize: 12, color: PandaColors.success)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(PandaRadius.sm),
      ),
      child: Text(label,
          style: const TextStyle(color: Colors.white, fontSize: 11)),
    );
  }
}

/// Verified-store badge. Tapping explains HOW verification happened —
/// never a bare badge (hard rule).
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(PandaRadius.pill),
      onTap: () => showVerifiedSheet(context),
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: compact ? 6 : 10, vertical: compact ? 2 : 5),
        decoration: BoxDecoration(
          color: PandaColors.softBlue,
          borderRadius: BorderRadius.circular(PandaRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(PhosphorIcons.shieldCheck(PhosphorIconsStyle.fill),
                size: compact ? 14 : 17, color: PandaColors.deep),
            const SizedBox(width: 4),
            Text('متجر موثّق',
                style: TextStyle(
                    fontSize: compact ? 11 : 13,
                    fontWeight: FontWeight.w700,
                    color: PandaColors.deep)),
          ],
        ),
      ),
    );
  }
}

void showVerifiedSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(12),
      child: GlassSurface(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
                    size: 32, color: PandaColors.deep),
                const SizedBox(width: 10),
                Text('شن يعني متجر موثّق؟',
                    style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'راجعنا مستندات المتجر وهوية صاحبه، وتأكدنا من نشاطه التجاري '
              'قبل ما يبيع على المنصة. أرقام الثقة اللي تشوفها (طلبات مكتملة، '
              'تقييم، تسليم في الوقت، سرعة الرد) محسوبة من طلبات حقيقية، '
              'والمتجر الجديد يبان «متجر جديد» بدل أصفار مضللة.',
            ),
            const SizedBox(height: 8),
            const Text(
              'وكل طلبية يجهزها المتجر ويغلفها عنده، والمندوب يستلمها منه طول ويوصلها لك، '
              'وعندك حق الشكوى والاسترجاع لو صارت مشكلة.',
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('تمام، فهمت'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Honest empty state (every screen needs loading / empty / error).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: PandaColors.border),
            const SizedBox(height: 14),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Skeleton placeholder while a pane "loads" (demo delay).
class SkeletonPane extends StatelessWidget {
  const SkeletonPane({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      padding: const EdgeInsets.all(16),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: List.generate(
        9,
        (_) => Container(
          decoration: BoxDecoration(
            color: PandaColors.softBlue,
            borderRadius: BorderRadius.circular(PandaRadius.md),
          ),
        ),
      ),
    );
  }
}
