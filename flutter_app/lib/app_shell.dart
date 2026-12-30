import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'screens/account_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/home_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/rfq_screen.dart';
import 'screens/roles_screen.dart';
import 'theme/panda_theme.dart';
import 'widgets/common.dart';
import 'widgets/motion.dart';

/// Customer shell: 5 tabs (الرئيسية، الفئات، الرسائل، العربة، حسابي)
/// with a transparent Liquid Glass capsule bar and sliding lens.
/// Active tab switches icon weight to Fill (DESIGN.md), not colour only.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  static final _tabs = <(String, IconData, IconData)>[
    (
      'الرئيسية',
      PhosphorIcons.house(),
      PhosphorIcons.house(PhosphorIconsStyle.fill)
    ),
    (
      'الفئات',
      PhosphorIcons.squaresFour(),
      PhosphorIcons.squaresFour(PhosphorIconsStyle.fill)
    ),
    (
      'الرسائل',
      PhosphorIcons.chatCircle(),
      PhosphorIcons.chatCircle(PhosphorIconsStyle.fill)
    ),
    (
      'العربة',
      PhosphorIcons.shoppingCart(),
      PhosphorIcons.shoppingCart(PhosphorIconsStyle.fill)
    ),
    (
      'حسابي',
      PhosphorIcons.user(),
      PhosphorIcons.user(PhosphorIconsStyle.fill)
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(
        onOpenRfq: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RfqScreen()),
        ),
        onOpenMessages: () => setState(() => _tab = 2),
      ),
      const CategoriesScreen(),
      const MessagesScreen(),
      const CartScreen(),
      const AccountScreen(),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const DemoRibbon(),
            _testRoleSwitcher(context),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    StaggeredEntrance(index: i, child: pages[i]),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _glassCapsuleBar(context),
      extendBody: true,
    );
  }

  // TEST BUILD ONLY: Hamza can enter every role to try all functions.
  // Remove before production; real roles come from account + RLS.
  Widget _testRoleSwitcher(BuildContext context) {
    final roles = <(String, int?)>[
      ('زبون', null),
      ('متجر', 0),
      ('مندوب', 1),
      ('مدير', 2),
    ];
    return Container(
      color: PandaColors.ink,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('تبديل أدوار — معاينة وتجربة بس، مش صلاحيات حقيقية',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  height: 1.4,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final (label, role) in roles)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: PandaColors.sky),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        minimumSize: const Size(0, 40),
                      ),
                      onPressed: role == null
                          ? () => setState(() => _tab = 0)
                          : () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      RolesScreen(initialRole: role),
                                ),
                              ),
                      child:
                          Text(label, style: const TextStyle(fontSize: 13.5)),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _glassCapsuleBar(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: GlassSurface(
          radius: 30,
          padding: const EdgeInsets.all(6),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slot = constraints.maxWidth / _tabs.length;
              return SizedBox(
                height: 52,
                child: Stack(
                  children: [
                    AnimatedPositionedDirectional(
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      start: slot * _tab,
                      top: 0,
                      bottom: 0,
                      width: slot,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xE60C0E12),
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(_tabs.length, (i) {
                        final (label, icon, activeIcon) = _tabs[i];
                        final active = i == _tab;
                        return Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _tab = i),
                            borderRadius: BorderRadius.circular(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Badge(
                                  isLabelVisible: i == 2 || i == 3,
                                  label: Text(i == 2 ? '2' : '3'),
                                  backgroundColor: PandaColors.badgeRed,
                                  child: Icon(
                                    active ? activeIcon : icon,
                                    size: 23,
                                    color: active
                                        ? Colors.white
                                        : PandaColors.grey700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? Colors.white
                                        : PandaColors.grey700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
