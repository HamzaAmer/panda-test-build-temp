import 'package:flutter/material.dart';
import 'l10n.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'screens/account_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/home_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/additions.dart';
import 'theme/panda_theme.dart';
import 'widgets/motion.dart';

/// Customer shell: 5 tabs (الرئيسية، الفئات، الرسائل، العربة، حسابي)
/// with a GNav-style glass capsule bar (latest preview): the active tab
/// expands into a sky pill showing icon + label, the rest are icon-only.
/// Active tab also switches icon weight to Fill (DESIGN.md), not colour
/// only. The bar hides on scroll down and returns on scroll up, at the
/// top of a page, and on every tab switch.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  int _prevTab = 0;

  /// GNav bar visibility, driven by page scroll (see [_onScroll]).
  bool _barVisible = true;

  /// Signed scroll distance accumulated since the last direction change
  /// or visibility flip, so small jitters don't flicker the bar.
  double _scrollAccum = 0;

  void _selectTab(int i) => setState(() {
        _prevTab = _tab;
        _tab = i;
        // A tab switch always brings the bar back.
        _barVisible = true;
        _scrollAccum = 0;
      });

  void _setBarVisible(bool visible) {
    if (_barVisible == visible) return;
    setState(() => _barVisible = visible);
  }

  /// Hide on scroll down, show on scroll up / at the top.
  ///
  /// Only the page's own vertical scrollable counts: [ScrollNotification]
  /// depth 0 excludes nested scrollers (e.g. the categories side rail),
  /// and the axis check excludes horizontal rails. Pushed routes and
  /// sheets live outside this subtree, so they never move the bar.
  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    final metrics = notification.metrics;
    if (metrics.axis != Axis.vertical) return false;

    // Content that fits (or nearly fits) never hides the bar, and the
    // top of every page always shows it.
    if (metrics.maxScrollExtent <= 0 ||
        metrics.pixels <= metrics.minScrollExtent + 24) {
      _scrollAccum = 0;
      _setBarVisible(true);
      return false;
    }

    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      if (delta == 0) return false;
      // Bouncing against the bottom must not hide the bar.
      if (delta > 0 && metrics.pixels >= metrics.maxScrollExtent - 0.5) {
        _scrollAccum = 0;
        return false;
      }
      // A direction flip restarts the count, so reversing feels instant.
      if ((_scrollAccum > 0) != (delta > 0)) {
        _scrollAccum = delta;
      } else {
        _scrollAccum += delta;
      }
      if (_scrollAccum > 28) {
        _scrollAccum = 0;
        _setBarVisible(false);
      } else if (_scrollAccum < -14) {
        _scrollAccum = 0;
        _setBarVisible(true);
      }
    }
    return false;
  }

  // Built per-build (not static) so labels follow the AR/EN language switch.
  List<(String, IconData, IconData)> get _tabs => [
        (
          tr('الرئيسية'),
          PhosphorIcons.house(),
          PhosphorIcons.house(PhosphorIconsStyle.fill)
        ),
        (
          tr('الفئات'),
          PhosphorIcons.squaresFour(),
          PhosphorIcons.squaresFour(PhosphorIconsStyle.fill)
        ),
        (
          tr('الرسائل'),
          PhosphorIcons.chatCircle(),
          PhosphorIcons.chatCircle(PhosphorIconsStyle.fill)
        ),
        (
          tr('العربة'),
          PhosphorIcons.shoppingCart(),
          PhosphorIcons.shoppingCart(PhosphorIconsStyle.fill)
        ),
        (
          tr('حسابي'),
          PhosphorIcons.userCircle(),
          PhosphorIcons.userCircle(PhosphorIconsStyle.fill)
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onOpenMessages: () => _selectTab(2)),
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
            if (_tab != 2) _topHeader(context),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: IndexedStack(
                  index: _tab,
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      _TabEntrance(
                        active: i == _tab,
                        // Forward = later tab; slide mirrors in RTL.
                        forward: _tab >= _prevTab,
                        child: StaggeredEntrance(index: i, child: pages[i]),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _gNavBar(context),
      extendBody: true,
    );
  }

  Widget _topHeader(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
        decoration: const BoxDecoration(
            color: Color(0x9EFFFFFF),
            border: Border(bottom: BorderSide(color: Color(0xBFFFFFFF)))),
        child: Row(children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Image.asset('assets/images/atlas-app-icon-bag.png',
                  width: 38, height: 38, fit: BoxFit.cover)),
          const SizedBox(width: 9),
          // Fixed reserved box: the stretched wordmark never shrinks,
          // clips at its end, or shifts sideways while fonts/layout settle.
          const SizedBox(
              width: 128,
              height: 44,
              child: Stack(clipBehavior: Clip.none, children: [
                PositionedDirectional(
                    start: 0,
                    top: 4,
                    child: Text('اطـــلـــس',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                            fontSize: 25,
                            height: 1.35,
                            fontWeight: FontWeight.w900,
                            color: PandaColors.ink))),
                PositionedDirectional(
                    start: 1,
                    top: 0,
                    child: Text('ء',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                            fontSize: 12,
                            height: 1,
                            fontWeight: FontWeight.w900,
                            color: PandaColors.ink))),
              ])),
          const Spacer(),
          Semantics(
              button: true,
              label: tr('الإشعارات'),
              child: GestureDetector(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => NotificationsScreen())),
                  child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                          color: Color(0xCCFFFFFF), shape: BoxShape.circle),
                      child: Stack(children: [
                        Center(child: Icon(PhosphorIcons.bell(), size: 21)),
                        PositionedDirectional(
                            top: 2,
                            end: 2,
                            child: Container(
                                constraints: const BoxConstraints(minWidth: 18),
                                height: 18,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                    color: PandaColors.badgeRed,
                                    borderRadius: BorderRadius.circular(99)),
                                child: const Text('3',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        height: 1)))),
                      ])))),
        ]),
      );

  Widget _gNavBar(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final hideDuration =
        reduced ? Duration.zero : const Duration(milliseconds: 300);
    return IgnorePointer(
      ignoring: !_barVisible,
      child: ExcludeSemantics(
        excluding: !_barVisible,
        child: AnimatedSlide(
          // Slide fully past the bottom edge (bar height + bottom inset).
          offset: _barVisible ? Offset.zero : const Offset(0, 1.6),
          duration: hideDuration,
          curve: AtlasMotion.ease,
          child: AnimatedOpacity(
            opacity: _barVisible ? 1 : 0,
            duration: hideDuration,
            curve: AtlasMotion.ease,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Container(
                      decoration: BoxDecoration(
                          color: PandaColors.ink,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                                color: Color(0x570A0D10),
                                blurRadius: 42,
                                offset: Offset(0, 18))
                          ]),
                      padding: const EdgeInsets.all(6),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final tabs = _tabs;
                          final total = constraints.maxWidth;
                          // Active pill takes a wide share; the four
                          // icon-only tabs split the rest and never drop
                          // below a 40px touch target while space allows.
                          var activeWidth = total * 0.36;
                          if (activeWidth < 104) activeWidth = 104;
                          if (activeWidth > 136) activeWidth = 136;
                          final maxActive = total - 40.0 * (tabs.length - 1);
                          if (activeWidth > maxActive) {
                            activeWidth = maxActive;
                          }
                          final inactiveWidth =
                              (total - activeWidth) / (tabs.length - 1);
                          return SizedBox(
                            height: 52,
                            child: Row(
                              children: List.generate(tabs.length, (i) {
                                final (label, icon, activeIcon) = tabs[i];
                                return _gNavTab(
                                  label: label,
                                  icon: icon,
                                  activeIcon: activeIcon,
                                  active: i == _tab,
                                  width:
                                      i == _tab ? activeWidth : inactiveWidth,
                                  badge: i == 2
                                      ? '2'
                                      : i == 3
                                          ? '2'
                                          : null,
                                  reduced: reduced,
                                  onTap: () => _selectTab(i),
                                );
                              }),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// One GNav tab: animates its width between icon-only and the expanded
  /// sky pill (icon + label). Every tab animates with the same duration
  /// and curve, so the widths always sum to the bar width — even through
  /// the spring overshoot — and the row never overflows.
  Widget _gNavTab({
    required String label,
    required IconData icon,
    required IconData activeIcon,
    required bool active,
    required double width,
    required String? badge,
    required bool reduced,
    required VoidCallback onTap,
  }) {
    final duration =
        reduced ? Duration.zero : const Duration(milliseconds: 420);
    final foreground = active ? PandaColors.ink : const Color(0xFFA9C2D4);
    return Semantics(
      button: true,
      selected: active,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: duration,
          curve: AtlasMotion.spring,
          width: width,
          height: 52,
          decoration: BoxDecoration(
            color: active ? PandaColors.sky : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          // No InkWell: its white splash/highlight framed the tab
          // briefly on tap (device bug, 2027-01-01). The sky pill
          // transition + PressScale are the only tap feedback.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Badge(
                  isLabelVisible: badge != null,
                  label: Text(badge ?? ''),
                  backgroundColor: PandaColors.badgeRed,
                  child: Icon(
                    active ? activeIcon : icon,
                    size: 23,
                    color: foreground,
                  ),
                ),
                // Label grows/shrinks with the pill instead of
                // popping; Flexible + ellipsis guard narrow screens
                // and long English labels (e.g. "Categories").
                Flexible(
                  child: AnimatedSize(
                    duration: duration,
                    curve: AtlasMotion.spring,
                    alignment: AlignmentDirectional.centerStart,
                    child: active
                        ? Padding(
                            padding: const EdgeInsetsDirectional.only(start: 8),
                            child: Text(
                              label,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: PandaColors.ink,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tab switch entrance: fade + short direction-aware slide for the newly
/// active tab only. IndexedStack keeps every tab's state; transform and
/// opacity only; reduced-motion shows the tab directly.
class _TabEntrance extends StatefulWidget {
  const _TabEntrance({
    required this.active,
    required this.forward,
    required this.child,
  });

  final bool active;
  final bool forward;
  final Widget child;

  @override
  State<_TabEntrance> createState() => _TabEntranceState();
}

class _TabEntranceState extends State<_TabEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );

  @override
  void didUpdateWidget(_TabEntrance old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _c.value = 1;
      } else {
        _c.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Forward in RTL travels leftwards, so the page enters from the left.
    final dx = (widget.forward ? 1 : -1) * (rtl ? -0.045 : 0.045);
    final curved = CurvedAnimation(parent: _c, curve: AtlasMotion.ease);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: Offset(dx, 0), end: Offset.zero)
            .animate(curved),
        child: widget.child,
      ),
    );
  }
}
