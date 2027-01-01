import 'package:flutter/material.dart';
import '../l10n.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import 'additions.dart';
import 'store_dashboard.dart';

/// Role dashboards preview: store (mixed human+AI team, approval queue),
/// courier (pickup from store, own pay only), admin (لوحة مدير المنصة:
/// approval, performance, complaints, moderation, settings, audit —
/// preview/inspection only; production admin is a separate web
/// dashboard, never inside the customer app). Internal money vocabulary stays out of
/// customer and courier surfaces; store income terms are store-only.
///
/// Layout rules (Desing.md, Hamza video 2026-12-30): dark ink hero with
/// sky glow per role (avatar + name + status + stats row), custom cards
/// only — NO ListTile with a wide trailing button squeezing the text.
/// Text always gets the full card width and every Hold button sits full
/// width below the text it confirms. RTL throughout (directional
/// padding/positioning), generous bottom scroll padding so the last
/// card is never covered.
/// TODO(codex): role permissions enforced in RLS from phase 0 — this
/// switcher is a preview convenience, not an authorization model.
class RolesScreen extends StatefulWidget {
  const RolesScreen({super.key, this.initialRole = 0});
  final int initialRole;

  @override
  State<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends State<RolesScreen> {
  late int _role = widget.initialRole;

  @override
  Widget build(BuildContext context) {
    // Store role is the full merchant space with its own bottom nav
    // (لوحة متجري / الطلبات / الفريق / الرسائل 2 / زبون) — preview match.
    if (_role == 0) return const MerchantShell();
    return Scaffold(
      backgroundColor: PandaColors.background,
      appBar: AppBar(
        backgroundColor: PandaColors.ink,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'مساحة العمل',
              style: TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              'تبديل أدوار للمعاينة والتجربة بس — مش صلاحيات حقيقية',
              style: TextStyle(
                  fontSize: 13,
                  height: 1.55,
                  fontWeight: FontWeight.w700,
                  color: Colors.white),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Column(
              children: [
                _roleSwitcher(),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PandaColors.softBlue,
                    borderRadius: BorderRadius.circular(PandaRadius.md),
                    border: Border.all(color: PandaColors.sky),
                  ),
                  child: const Text(
                    'معاينة وتجربة بس: تبديل الدور هنا ما يعطيش صلاحية '
                    'متجر أو مندوب أو إدارة حقيقية، والأرقام الظاهرة '
                    'أرقام معاينة ومش ثابتة.',
                    style: TextStyle(
                        fontSize: 14, height: 1.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: switch (_role) {
              0 => const MerchantShell(),
              1 => const CourierTabs(),
              _ => _adminDashboard(context),
            },
          ),
        ],
      ),
    );
  }

  /// Pill switcher in the app's capsule language: ink lens on the
  /// active role, Fill icon weight for active (Desing.md §3).
  Widget _roleSwitcher() {
    final roles = <(int, String, IconData, IconData)>[
      (
        0,
        tr('متجر'),
        PhosphorIcons.storefront(),
        PhosphorIcons.storefront(PhosphorIconsStyle.fill),
      ),
      (
        1,
        tr('مندوب'),
        PhosphorIcons.motorcycle(),
        PhosphorIcons.motorcycle(PhosphorIconsStyle.fill),
      ),
      (
        2,
        'إدارة',
        PhosphorIcons.shieldCheck(),
        PhosphorIcons.shieldCheck(PhosphorIconsStyle.fill),
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: PandaColors.surface,
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        boxShadow: [
          BoxShadow(
            color: PandaColors.ink.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          for (final (value, label, icon, activeIcon) in roles)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(PandaRadius.pill),
                onTap: () => setState(() => _role = value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  height: 54,
                  decoration: BoxDecoration(
                    color:
                        _role == value ? PandaColors.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(PandaRadius.pill),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _role == value ? activeIcon : icon,
                        size: 20,
                        color: _role == value
                            ? PandaColors.sky
                            : PandaColors.mutedText,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: _role == value
                              ? Colors.white
                              : PandaColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Admin dashboard
  // ---------------------------------------------------------------------

  Widget _adminDashboard(BuildContext context) {
    // لوحة مدير المنصة — full preview match in AdminApprovalSection
    // (KPIs, pending stores + file/docs/chat, performance + suspend,
    // complaints, abusive reviews, settings, audit log). Explicit:
    // production admin is a separate web dashboard; this Flutter admin
    // surface is preview/inspection only.
    return _scrollBlocks(const [AdminApprovalSection()]);
  }

  /// One scroll column for a dashboard: 16 side padding, staggered
  /// entrances, and bottom padding so nothing hides under any bar.
  Widget _scrollBlocks(List<Widget> blocks) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 48),
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          StaggeredEntrance(index: i, child: blocks[i]),
        ],
      ],
    );
  }
}
