import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import 'additions.dart';
import 'gaps.dart';

/// Role dashboards preview: store (mixed human+AI team, approval queue),
/// courier (pickup from store, own pay only), admin (store management/
/// approval, complaints, ads). Internal money vocabulary stays out of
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
  bool _priceConfirmed = false;
  final _pausedMembers = <String>{};

  @override
  Widget build(BuildContext context) {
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
                fontFamily: 'Cairo',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              'تبديل أدوار للتجربة — بيانات معاينة',
              style: TextStyle(fontSize: 11, color: PandaColors.sky),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: _roleSwitcher(),
          ),
          Expanded(
            child: switch (_role) {
              0 => _storeDashboard(context),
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
        'متجر',
        PhosphorIcons.storefront(),
        PhosphorIcons.storefront(PhosphorIconsStyle.fill),
      ),
      (
        1,
        'مندوب',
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
                  height: 46,
                  decoration: BoxDecoration(
                    color: _role == value
                        ? PandaColors.ink
                        : Colors.transparent,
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
                          fontFamily: 'Cairo',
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
  // Store dashboard
  // ---------------------------------------------------------------------

  Widget _storeDashboard(BuildContext context) {
    final blocks = <Widget>[
      _roleHero(
        icon: PhosphorIcons.storefront(PhosphorIconsStyle.fill),
        name: 'متجر التقنية',
        status: 'متجر موثّق · طرابلس · مفتوح توا',
        badge: 'بيانات معاينة',
        stats: [
          (PhosphorIcons.package(), '12', 'طلبات اليوم'),
          (PhosphorIcons.clipboardText(), '3', 'بانتظار تأكيدك'),
          (
            PhosphorIcons.star(PhosphorIconsStyle.fill),
            '4.8',
            'تقييم المتجر'
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('طابور اعتماد المالك', chip: 'طلب واحد'),
          _surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _iconTile(
                      PhosphorIcons.robot(PhosphorIconsStyle.duotone),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'طلب مبدئي من المساعد الذكي',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: PandaColors.ink,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'سماعات لاسلكية بعزل ضوضاء — السعر التقديري '
                            'بانتظار تأكيدك قبل ما يصير طلب رسمي. '
                            'المساعد ما يأكدش سعر بروحه أبداً.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              color: PandaColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: PandaColors.softBlue,
                    borderRadius: BorderRadius.circular(PandaRadius.md),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'السعر التقديري — بيانات معاينة',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: PandaColors.mutedText,
                          ),
                        ),
                      ),
                      Text('145 د.ل', style: priceStyle(size: 18)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (_priceConfirmed)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: PandaColors.softBlue,
                        borderRadius:
                            BorderRadius.circular(PandaRadius.md)),
                    child: const Text(
                        'تأكد السعر ووصل الزبون عرض رسمي — بيانات معاينة',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  )
                else
                  HoldToConfirmButton(
                    label: 'أكد السعر — اضغط مطولاً',
                    // TODO(codex): human price confirmation gate; creates
                    // quote/payment request only after this approval.
                    onConfirmed: () =>
                        setState(() => _priceConfirmed = true),
                  ),
              ],
            ),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('فريق المتجر — بشر ومساعدين'),
          _surface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _teamRow(
                  context,
                  icon: PhosphorIcons.userCircle(PhosphorIconsStyle.fill),
                  name: 'أحمد — مبيعات',
                  badge: 'بشري · متاح',
                  badgeColor: PandaColors.success,
                  detail: 'مسؤول محادثات · 3 سنوات خدمة موثقة · تقييم 4.9',
                  present: true,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _teamRow(
                  context,
                  icon: PhosphorIcons.robot(PhosphorIconsStyle.fill),
                  name: 'مساعد المبيعات الذكي',
                  badge: 'مساعد ذكي',
                  badgeColor: PandaColors.deep,
                  detail: 'مفعّل منذ شهرين · يغطي غياب الموظف · ما يأكدش سعر',
                  present: true,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _teamRow(
                  context,
                  icon: PhosphorIcons.userCircle(),
                  name: 'سارة — طلبات ومخزون',
                  badge: 'بشرية · مشغولة',
                  badgeColor: PandaColors.amber,
                  detail: 'تنبيه نقص مخزون: سماعات قربت تخلص',
                  present: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _inviteSheet(context),
              icon: Icon(PhosphorIcons.plus()),
              label: const Text('ادعُ موظف للفريق'),
            ),
          ),
        ],
      ),
      const StoreCrudSection(),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('إدارة المتجر'),
          _surface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _actionRow(
                  context,
                  icon: PhosphorIcons.clipboardText(),
                  title: 'طلبات وعروض السوق العكسي',
                  subtitle: 'جهّز وغلّف عندك، وسلّم للمندوب برمز وصورة',
                  destination: const StoreOrdersScreen(),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _actionRow(
                  context,
                  icon: PhosphorIcons.megaphone(),
                  title: 'إعلاناتي',
                  subtitle: 'إعلانات موسومة «إعلان» — بيانات معاينة',
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _actionRow(
                  context,
                  icon: PhosphorIcons.chartBar(),
                  title: 'تقارير وفرص بيع',
                  subtitle: 'مبيعات وطلبات وتنبيهات مخزون ناقص',
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _actionRow(
                  context,
                  icon: PhosphorIcons.wallet(),
                  title: 'محفظة المتجر والسحب',
                  subtitle: 'رصيد متجرك وطلبات السحب — بيانات معاينة',
                  destination: const StoreWalletScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    ];
    return _scrollBlocks(blocks);
  }

  // ---------------------------------------------------------------------
  // Admin dashboard
  // ---------------------------------------------------------------------

  Widget _adminDashboard(BuildContext context) {
    final blocks = <Widget>[
      _roleHero(
        icon: PhosphorIcons.shieldCheck(PhosphorIconsStyle.fill),
        name: 'إدارة PANDA',
        status: 'مدير متاجر · اعتماد وتوثيق ووساطة',
        badge: 'بيانات معاينة',
        stats: [
          (PhosphorIcons.storefront(), '5', 'بانتظار اعتماد'),
          (PhosphorIcons.warning(), '2', 'شكاوى مفتوحة'),
          (PhosphorIcons.package(), '148', 'طلبات اليوم'),
        ],
      ),
      const AdminApprovalSection(),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('إدارة المنصة'),
          _surface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _actionRow(
                  context,
                  icon: PhosphorIcons.warning(),
                  title: 'شكاوى ووساطة',
                  subtitle: 'شكاوى مرتبطة بطلب، أدلة، وقرار استرجاع',
                  destination: const AdminComplaintsScreen(),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _actionRow(
                  context,
                  icon: PhosphorIcons.megaphone(),
                  title: 'إعلانات البداية ومراجعتها',
                  subtitle: 'مراجعة الإعلانات قبل ما تظهر للزبائن',
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _actionRow(
                  context,
                  icon: PhosphorIcons.headset(),
                  title: 'دعم وتصعيد',
                  subtitle: 'محادثات زبون ومتجر ومندوب وتصعيدها',
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _actionRow(
                  context,
                  icon: PhosphorIcons.gear(),
                  title: 'إعدادات المنصة',
                  subtitle: 'إعدادات عامة — بيانات معاينة',
                ),
              ],
            ),
          ),
        ],
      ),
    ];
    return _scrollBlocks(blocks);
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

  // ---------------------------------------------------------------------
  // Shared role pieces (custom cards — never ListTile)
  // ---------------------------------------------------------------------

  /// Dark ink hero with sky glow: avatar + name + status + badge, and a
  /// stats row of three equal tiles underneath. Labels get two reserved
  /// lines so tiles never squeeze or jump height.
  Widget _roleHero({
    required IconData icon,
    required String name,
    required String status,
    required String badge,
    required List<(IconData, String, String)> stats,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: PandaColors.ink,
        borderRadius: BorderRadius.circular(PandaRadius.lg),
        boxShadow: [
          BoxShadow(
            color: PandaColors.sky.withValues(alpha: 0.25),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(PandaRadius.lg),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -46,
              top: -58,
              child: _glow(176, PandaColors.sky.withValues(alpha: 0.34)),
            ),
            PositionedDirectional(
              start: -42,
              bottom: -84,
              child: _glow(156, PandaColors.deep.withValues(alpha: 0.5)),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: PandaColors.darkSurface2,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: PandaColors.sky.withValues(alpha: 0.55),
                                width: 1.5,
                              ),
                            ),
                            child: Icon(icon, color: PandaColors.sky, size: 28),
                          ),
                          PositionedDirectional(
                            end: 2,
                            bottom: 2,
                            child: Container(
                              width: 13,
                              height: 13,
                              decoration: BoxDecoration(
                                color: PandaColors.success,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: PandaColors.ink,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              status,
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _badge(badge, dark: true),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < stats.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(child: _heroStat(stats[i])),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroStat((IconData, String, String) stat) {
    final (icon, value, label) = stat;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
        color: PandaColors.darkSurface2.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(PandaRadius.md),
        border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: PandaColors.sky),
          const SizedBox(height: 4),
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: priceStyle(size: 18, color: Colors.white),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 30,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                height: 1.3,
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, {String? chip}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 20, 2, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: PandaColors.ink,
              ),
            ),
          ),
          if (chip != null) _badge(chip),
        ],
      ),
    );
  }

  Widget _badge(String label, {bool dark = false, Color? color}) {
    final fg = color ?? (dark ? PandaColors.sky : PandaColors.deep);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: dark
            ? PandaColors.sky.withValues(alpha: 0.14)
            : PandaColors.softBlue,
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        border: Border.all(
          color: dark
              ? PandaColors.sky.withValues(alpha: 0.45)
              : PandaColors.border,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _surface({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: PandaColors.surface,
        borderRadius: BorderRadius.circular(PandaRadius.card),
        boxShadow: [
          BoxShadow(
            color: PandaColors.ink.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _iconTile(IconData icon) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: PandaColors.softBlue,
        borderRadius: BorderRadius.circular(PandaRadius.md),
      ),
      child: Icon(icon, size: 26, color: PandaColors.deep),
    );
  }

  /// Team row: avatar with presence dot, name + badge on one line,
  /// detail full width underneath, instant-stop button at the end.
  Widget _teamRow(
    BuildContext context, {
    required IconData icon,
    required String name,
    required String badge,
    required Color badgeColor,
    required String detail,
    required bool present,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: PandaColors.softBlue,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 27, color: PandaColors.deep),
              ),
              PositionedDirectional(
                end: 1,
                bottom: 1,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: present
                        ? PandaColors.success
                        : PandaColors.amber,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: PandaColors.ink,
                      ),
                    ),
                    _badge(badge, color: badgeColor),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: PandaColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: _pausedMembers.contains(name)
                ? 'شغّل من جديد'
                : 'إيقاف فوري',
            onPressed: () => setState(() =>
                _pausedMembers.contains(name)
                    ? _pausedMembers.remove(name)
                    : _pausedMembers.add(name)),
            icon: Icon(
              _pausedMembers.contains(name)
                  ? PhosphorIcons.checkCircle(PhosphorIconsStyle.fill)
                  : PhosphorIcons.pauseCircle(),
              color: _pausedMembers.contains(name)
                  ? PandaColors.badgeRed
                  : PandaColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? destination,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(PandaRadius.card),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) =>
              destination ??
              DemoListScreen(
                title: title,
                intro: '$subtitle — بيانات معاينة',
                rows: [
                  (icon, title, subtitle),
                  (PhosphorIcons.checkCircle(), 'الحالة',
                      'كل شي تمام — بيانات معاينة'),
                ],
              ))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            _iconTile(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: PandaColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: PandaColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              PhosphorIcons.caretLeft(),
              size: 18,
              color: PandaColors.mutedText,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _inviteSheet(BuildContext context) {
    final name = TextEditingController();
    final phone = TextEditingController();
    var role = 'مبيعات';
    var sent = false;
    String? error;
    return demoSheet(
      context,
      StatefulBuilder(builder: (sheet, setSheet) {
        if (sent) {
          return Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                size: 52, color: PandaColors.success),
            const SizedBox(height: 12),
            sheetTitle(sheet, 'انبعتت الدعوة',
                '${name.text} — دور $role. بيانات معاينة'),
            SizedBox(
                width: double.infinity,
                child: FilledButton(
                    onPressed: () => Navigator.of(sheet).pop(),
                    child: const Text('تمام'))),
          ]);
        }
        return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sheetTitle(sheet, 'ادعُ موظف للفريق',
                  'الموظف يدخل بحسابه وصلاحيات دوره بس'),
              demoField(name, 'اسم الموظف', error: error),
              demoField(phone, 'رقم هاتفه',
                  keyboard: TextInputType.phone),
              choiceChips(['مبيعات', 'طلبات ومخزون', 'دعم'], role,
                  (v) => setSheet(() => role = v)),
              const SizedBox(height: 16),
              HoldToConfirmButton(
                label: 'ابعت الدعوة — اضغط مطولاً',
                icon: PhosphorIcons.paperPlaneRight(),
                onConfirmed: () {
                  if (name.text.trim().isEmpty ||
                      phone.text.trim().length < 9) {
                    setSheet(() =>
                        error = 'عبّي الاسم ورقم هاتف صحيح');
                    return;
                  }
                  setSheet(() => sent = true);
                },
              ),
            ]);
      }),
    );
  }
}
