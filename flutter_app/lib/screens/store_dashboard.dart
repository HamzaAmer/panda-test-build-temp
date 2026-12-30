import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'additions.dart';
import 'messages_screen.dart';
import 'store_screen.dart';

/// ATLAS store dashboard — element-for-element match to the approved
/// preview (v-merchant, v-team, v-merchant-products, store wallet,
/// merchant bottom nav: لوحة متجري / الطلبات / الفريق / الرسائل 2 / زبون).
/// Thmanyah Arabic, ink #0C0E12, sky #63C6F1, deep #0A6C8F, Phosphor
/// only, shopping-bag identity. No platform warehouses: stock and prep
/// stay at the store, the courier picks up from the store door.
/// Mixed human+AI team: AI never confirms a final price — a human
/// confirms by Hold 1.8s. Hold is only for price confirmation,
/// withdrawal and product deletion; everything else is one tap.
/// All numbers are labelled demo data (بيانات معاينة).
/// TODO(codex): wire to backend (store RLS, orders, team, wallet).

const _storeName = 'متجر النور للإلكترونيات';

/// Merchant shell with the preview bottom nav. «زبون» returns to the
/// customer space (pops this route); messages badge is 2.
class MerchantShell extends StatefulWidget {
  const MerchantShell({super.key});

  @override
  State<MerchantShell> createState() => _MerchantShellState();
}

class _MerchantShellState extends State<MerchantShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      StoreDashboardPage(
        onOpenTeam: () => setState(() => _tab = 2),
        onOpenOrders: () => setState(() => _tab = 1),
      ),
      const StoreOrdersPage(),
      const StoreTeamPage(),
      const MessagesScreen(),
    ];
    final tabs = <(String, IconData, IconData, String?)>[
      (
        'لوحة متجري',
        PhosphorIcons.storefront(),
        PhosphorIcons.storefront(PhosphorIconsStyle.fill),
        null
      ),
      (
        'الطلبات',
        PhosphorIcons.package(),
        PhosphorIcons.package(PhosphorIconsStyle.fill),
        null
      ),
      (
        'الفريق',
        PhosphorIcons.usersThree(),
        PhosphorIcons.usersThree(PhosphorIconsStyle.fill),
        null
      ),
      (
        'الرسائل',
        PhosphorIcons.chatCircle(),
        PhosphorIcons.chatCircle(PhosphorIconsStyle.fill),
        '2'
      ),
      (
        'زبون',
        PhosphorIcons.arrowUUpRight(),
        PhosphorIcons.arrowUUpRight(PhosphorIconsStyle.fill),
        null
      ),
    ];
    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: GlassSurface(
            radius: 30,
            padding: const EdgeInsets.all(6),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final slot = constraints.maxWidth / tabs.length;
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
                        children: List.generate(tabs.length, (i) {
                          final (label, icon, activeIcon, badge) = tabs[i];
                          final active = i == _tab;
                          return Expanded(
                            child: InkWell(
                              onTap: () {
                                if (i == 4) {
                                  Navigator.of(context).maybePop();
                                } else {
                                  setState(() => _tab = i);
                                }
                              },
                              borderRadius: BorderRadius.circular(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Badge(
                                    isLabelVisible: badge != null,
                                    label: Text(badge ?? ''),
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
                                    maxLines: 1,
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
      ),
      extendBody: true,
    );
  }
}

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------

Widget _head(String title, String sub, {VoidCallback? onBack}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onBack != null) ...[
          InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(PandaRadius.pill),
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: PandaColors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(PhosphorIcons.arrowRight(),
                  size: 20, color: PandaColors.ink),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: PandaColors.ink)),
              const SizedBox(height: 4),
              Text(sub,
                  style: const TextStyle(
                      fontSize: 14, height: 1.5, color: PandaColors.mutedText)),
            ],
          ),
        ),
      ],
    );

Widget _card(Widget child, {EdgeInsets padding = const EdgeInsets.all(16)}) =>
    Container(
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

Widget _pill(String label, {Color? bg, Color? fg}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg ?? PandaColors.softBlue,
        borderRadius: BorderRadius.circular(PandaRadius.pill),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 12.5,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: fg ?? PandaColors.deep)),
    );

Widget _iconTile(IconData icon, {double size = 46}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: PandaColors.softBlue,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(icon, size: 24, color: PandaColors.deep),
    );

Widget _row({
  required IconData icon,
  required String title,
  required String sub,
  Widget? trailing,
  required VoidCallback onTap,
}) =>
    InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PandaRadius.card),
      child: _card(
        Row(
          children: [
            _iconTile(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 16,
                          height: 1.35,
                          fontWeight: FontWeight.w800,
                          color: PandaColors.ink)),
                  const SizedBox(height: 2),
                  Text(sub,
                      style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: PandaColors.mutedText)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                Icon(PhosphorIcons.caretLeft(),
                    size: 18, color: PandaColors.mutedText),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );

Widget _secTitle(IconData icon, String title, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 20, 2, 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: PandaColors.deep),
          const SizedBox(width: 8),
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: PandaColors.ink)),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );

void _toast(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );

void _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

// ---------------------------------------------------------------------------
// Dashboard (v-merchant)
// ---------------------------------------------------------------------------

class StoreDashboardPage extends StatelessWidget {
  const StoreDashboardPage({
    super.key,
    required this.onOpenTeam,
    required this.onOpenOrders,
  });

  final VoidCallback onOpenTeam;
  final VoidCallback onOpenOrders;

  @override
  Widget build(BuildContext context) {
    final kpis = <(IconData, String, String)>[
      (
        PhosphorIcons.package(PhosphorIconsStyle.duotone),
        '38',
        'طلب هذا الأسبوع'
      ),
      (PhosphorIcons.star(PhosphorIconsStyle.duotone), '4.8', 'تقييم 612 زبون'),
      (
        PhosphorIcons.chatCircle(PhosphorIconsStyle.duotone),
        '12',
        'محادثة تنتظر رد'
      ),
      (
        PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
        '3',
        'منتجات قربت تخلص'
      ),
    ];
    const heights = [38.0, 52.0, 44.0, 66.0, 58.0, 92.0, 74.0];
    const days = [
      'السبت',
      'الأحد',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة'
    ];
    final blocks = <Widget>[
      _head('لوحة متجري', '$_storeName · بيانات معاينة'),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.55,
        children: [
          for (final (icon, value, label) in kpis)
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 24, color: PandaColors.deep),
                  const SizedBox(height: 6),
                  Text(value, style: priceStyle(size: 24)),
                  Text(label,
                      style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.4,
                          fontWeight: FontWeight.w700,
                          color: PandaColors.mutedText)),
                ],
              ),
              padding: const EdgeInsets.all(14),
            ),
        ],
      ),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('طلبات آخر 7 أيام',
                style: TextStyle(
                    fontFamily: 'Thmanyah',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: PandaColors.ink)),
            const SizedBox(height: 14),
            SizedBox(
              height: 110,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < heights.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: heights[i],
                        decoration: BoxDecoration(
                          color: i == 5 ? PandaColors.deep : PandaColors.sky,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < days.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Text(days[i],
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: PandaColors.mutedText)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
      _row(
        icon: PhosphorIcons.star(PhosphorIconsStyle.duotone),
        title: 'تقييمات الزبائن وتعليقاتهم',
        sub: 'شوف شنو قالوا على متجرك ورد عليهم من صفحة المتجر',
        onTap: () => _push(
          context,
          const StoreScreen(
            store: Store(
              id: 'merchant-demo',
              name: _storeName,
              city: 'طرابلس',
              rating: 4.8,
              ratingCount: 612,
              completedOrders: 5400,
              onTimePercent: 96,
              responseLabel: 'يرد عادة خلال ساعة',
              yearsLabel: 'موثّق منذ مارس 2025',
              recommendationReason: 'تقييم عالٍ وتسليم في الوقت ورد سريع',
            ),
          ),
        ),
      ),
      _row(
        icon: PhosphorIcons.usersThree(PhosphorIconsStyle.duotone),
        title: 'فريق المتجر',
        sub: 'موظفون ومساعد AI، أدوار ودعوات وإيقاف فوري',
        onTap: onOpenTeam,
      ),
      _row(
        icon: PhosphorIcons.squaresFour(PhosphorIconsStyle.duotone),
        title: 'منتجاتي ومخزون متجري',
        sub: 'زيد وعدّل منتجاتك وأسعارك ومخزونك عندك في متجرك · 3 قربت تخلص',
        trailing: _pill('تنبيه', bg: PandaColors.warnBg, fg: PandaColors.warn),
        onTap: () => _push(context, const StoreProductsPage()),
      ),
      // Assign card: ready order, courier assigned, honest no-courier note.
      InkWell(
        onTap: onOpenOrders,
        borderRadius: BorderRadius.circular(PandaRadius.card),
        child: _card(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _iconTile(PhosphorIcons.package(PhosphorIconsStyle.duotone)),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('طلب #A-1042 جاهز — تعيّن يوسف للاستلام',
                        style: TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 16,
                            height: 1.35,
                            fontWeight: FontWeight.w800,
                            color: PandaColors.ink)),
                    SizedBox(height: 3),
                    Text(
                      'جهّزت وغلّفت من مخزونك، والمندوب يستلم من باب متجرك '
                      'ويوصّل طول. لو ما فيش مندوب قريب، الطرد يقعد عندك '
                      'ونعلموك والزبون بصراحة.',
                      style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: PandaColors.mutedText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _pill('تعيّن', bg: PandaColors.okBg, fg: PandaColors.success),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
      _row(
        icon: PhosphorIcons.headset(PhosphorIconsStyle.fill),
        title: 'دعم المتاجر',
        sub: 'طلبات، مندوبين، مستحقات أو شكاوى — افتح تذكرة دعم',
        onTap: () =>
            _push(context, const SupportScreen(roleLabel: 'دعم المتاجر')),
      ),
      _row(
        icon: PhosphorIcons.trendUp(PhosphorIconsStyle.duotone),
        title: 'فرص بيع ونمو',
        sub: 'طلبات سوق عكسي تناسب منتجاتك',
        onTap: () => _toast(context,
            'معاينة: فرص بيع مقترحة من طلبات السوق العكسي القريبة من نشاطك.'),
      ),
      _row(
        icon: PhosphorIcons.megaphone(PhosphorIconsStyle.duotone),
        title: 'إعلانات المتجر',
        sub: 'مواضع ممولة موسومة بوضوح',
        onTap: () => _toast(context,
            'معاينة: إعلانات ممولة موسومة «إعلان» دائماً، بلا أولوية مخفية.'),
      ),
      _row(
        icon: PhosphorIcons.crown(PhosphorIconsStyle.duotone),
        title: 'خطة المتجر',
        sub: 'اشتراك وخطط دخل للمتجر فقط',
        onTap: () => _toast(context,
            'معاينة: خطط دخل المتجر واشتراكه — الأرقام النهائية قرار الإدارة.'),
      ),
      _row(
        icon: PhosphorIcons.wallet(PhosphorIconsStyle.duotone),
        title: 'محفظة المتجر والسحب',
        sub: 'رصيدك وحركاتك موضحة بسببها',
        onTap: () => _push(context, const StoreWalletPage()),
      ),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: PandaColors.softBlue,
          borderRadius: BorderRadius.circular(PandaRadius.card),
          border: Border.all(color: PandaColors.sky),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(PhosphorIcons.info(PhosphorIconsStyle.fill),
                size: 22, color: PandaColors.deep),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'الكلام والدفع داخل التطبيق بس. مساعد AI ما يؤكدش سعراً '
                'نهائياً ولا التزاماً — التأكيد والمال والاسترجاع بموافقة '
                'بشرية من فريقك.',
                style: TextStyle(
                    fontSize: 14, height: 1.55, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          StaggeredEntrance(index: i, child: blocks[i]),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Team (v-team): employees, AI assistant, price-confirmation queue, invite
// ---------------------------------------------------------------------------

class StoreTeamPage extends StatefulWidget {
  const StoreTeamPage({super.key, this.embedded = true});

  /// Embedded in the merchant nav (no back button needed there, but the
  /// preview header carries one back to the dashboard).
  final bool embedded;

  @override
  State<StoreTeamPage> createState() => _StoreTeamPageState();
}

class _StoreTeamPageState extends State<StoreTeamPage> {
  bool _aiOn = true;
  // prelim index -> 0 waiting, 1 confirmed by human, 2 rejected/repeat
  final _queue = <int, int>{0: 0, 1: 0};

  int get _waiting => _queue.values.where((v) => v == 0).length;

  Widget _member({
    required Widget avatar,
    required String name,
    required String badge,
    Color? badgeBg,
    Color? badgeFg,
    required String detail,
    Widget? trailing,
  }) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          avatar,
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
                    Text(name,
                        style: const TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 16,
                            height: 1.35,
                            fontWeight: FontWeight.w800,
                            color: PandaColors.ink)),
                    _pill(badge, bg: badgeBg, fg: badgeFg),
                  ],
                ),
                const SizedBox(height: 3),
                Text(detail,
                    style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: PandaColors.mutedText)),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ],
      );

  Widget _letterAvatar(String letter, {bool soft = false}) => Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: soft ? PandaColors.softBlue : PandaColors.ink,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(letter,
            style: TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: soft ? PandaColors.deep : PandaColors.sky)),
      );

  Widget _prelim(int index, String detail, String price) {
    final state = _queue[index] ?? 0;
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: PandaColors.softBlue,
                  shape: BoxShape.circle,
                ),
                child: Icon(PhosphorIcons.robot(PhosphorIconsStyle.fill),
                    size: 26, color: PandaColors.deep),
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
                        const Text('طلب مبدئي من مساعد AI',
                            style: TextStyle(
                                fontFamily: 'Thmanyah',
                                fontSize: 16,
                                height: 1.35,
                                fontWeight: FontWeight.w800,
                                color: PandaColors.ink)),
                        _pill('AI'),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(detail,
                        style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: PandaColors.mutedText)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _pill(
                switch (state) {
                  1 => 'أكّده موظف بشري',
                  2 => 'مرفوض / يتعاود',
                  _ => 'ينتظر تأكيدك',
                },
                bg: state == 1 ? PandaColors.okBg : PandaColors.warnBg,
                fg: state == 1 ? PandaColors.success : PandaColors.warn,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: HoldToConfirmButton(
                  label: 'أكّد السعر $price',
                  height: 48,
                  onConfirmed: state == 0
                      ? () {
                          setState(() => _queue[index] = 1);
                          _toast(context,
                              'أكّدت السعر $price بنفسك (معاينة) — توا بس يقدر الزبون يدفع داخل التطبيق.');
                        }
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: state == 0
                        ? () {
                            setState(() => _queue[index] = 2);
                            _toast(context,
                                'تمام، الطلب المبدئي ما تأكدش (معاينة) — المساعد يبلّغ الزبون إن السعر يتعاود تأكيده.');
                          }
                        : null,
                    child: const Text('عدّل أو ارفض'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _invite() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    var role = 'مبيعات';
    var sent = false;
    String? error;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(
            12, 12, 12, 12 + MediaQuery.viewInsetsOf(sheet).bottom),
        child: GlassSurface(
          padding: const EdgeInsets.all(20),
          child: StatefulBuilder(
            builder: (sheet, setSheet) {
              if (sent) {
                return Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                      size: 52, color: PandaColors.success),
                  const SizedBox(height: 12),
                  Text('انبعتت الدعوة',
                      style: Theme.of(sheet).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text('${name.text} — دور $role. بيانات معاينة',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  PandaTapButton(
                    label: 'تمام',
                    onPressed: () => Navigator.of(sheet).pop(),
                  ),
                ]);
              }
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ادعُ موظفاً جديداً',
                        style: Theme.of(sheet).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    const Text(
                        'الموظف يدخل بحسابه وصلاحيات دوره بس — بيانات معاينة'),
                    const SizedBox(height: 14),
                    TextField(
                      controller: name,
                      decoration: InputDecoration(
                        labelText: 'اسم الموظف',
                        errorText: error,
                        border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(PandaRadius.md)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'رقم هاتفه',
                        border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(PandaRadius.md)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final r in [
                        'مبيعات',
                        'خدمة الزبائن',
                        'طلبات ومخزون'
                      ])
                        ChoiceChip(
                          label: Text(r),
                          selected: role == r,
                          onSelected: (_) => setSheet(() => role = r),
                        ),
                    ]),
                    const SizedBox(height: 16),
                    PandaTapButton(
                      label: 'ابعت الدعوة',
                      icon: PhosphorIcons.paperPlaneRight(),
                      onPressed: () {
                        if (name.text.trim().isEmpty ||
                            phone.text.trim().length < 9) {
                          setSheet(() => error = 'عبّي الاسم ورقم هاتف صحيح');
                          return;
                        }
                        setSheet(() => sent = true);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    name.dispose();
    phone.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final blocks = <Widget>[
      _head(
        'فريق المتجر',
        'بشر وAI في صندوق واحد: أول من يرد يصير مسؤول المحادثة، '
            'والتحويل لزميل بسجل وإشعار.',
      ),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(PhosphorIcons.usersThree(PhosphorIconsStyle.duotone),
                  size: 22, color: PandaColors.deep),
              const SizedBox(width: 8),
              const Text('الموظفون',
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: PandaColors.ink)),
            ]),
            const SizedBox(height: 16),
            _member(
              avatar: _letterAvatar('أ'),
              name: 'أحمد الشريف',
              badge: 'موظف',
              badgeBg: PandaColors.okBg,
              badgeFg: PandaColors.success,
              detail: 'قسم المبيعات · 4 سنوات خدمة موثقة · تقييم 4.9',
              trailing:
                  _pill('مشغول', bg: PandaColors.warnBg, fg: PandaColors.warn),
            ),
            const Divider(height: 28),
            _member(
              avatar: _letterAvatar('س', soft: true),
              name: 'سارة بن علي',
              badge: 'موظفة',
              badgeBg: PandaColors.okBg,
              badgeFg: PandaColors.success,
              detail: 'خدمة الزبائن · سنتان خدمة موثقة · تقييم 4.8',
              trailing:
                  _pill('متاحة', bg: PandaColors.okBg, fg: PandaColors.success),
            ),
          ],
        ),
      ),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(PhosphorIcons.robot(PhosphorIconsStyle.duotone),
                  size: 22, color: PandaColors.deep),
              const SizedBox(width: 8),
              const Text('مساعد AI',
                  style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: PandaColors.ink)),
            ]),
            const SizedBox(height: 16),
            _member(
              avatar: Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: PandaColors.softBlue,
                  shape: BoxShape.circle,
                ),
                child: Icon(PhosphorIcons.robot(PhosphorIconsStyle.fill),
                    size: 26, color: PandaColors.deep),
              ),
              name: 'مساعد المتجر',
              badge: 'AI',
              detail: 'الرد والمساعدة وتجهيز طلبات مبدئية · مفعّل منذ '
                  'مارس 2026 · تقييم 4.7',
              trailing: Switch(
                value: _aiOn,
                onChanged: (v) => setState(() => _aiOn = v),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'يغطي غياب الموظف مؤقتاً عند النوم أو الانشغال، وسعره '
              'تقديري دائماً بانتظار تأكيد بشري. سقوف إنفاقه واعتماد '
              'المالك من هنا.',
              style: TextStyle(
                  fontSize: 14, height: 1.55, color: PandaColors.mutedText),
            ),
          ],
        ),
      ),
      _secTitle(
        PhosphorIcons.checkSquare(PhosphorIconsStyle.duotone),
        'طابور تأكيد الأسعار',
        trailing: _pill(
          _waiting == 2
              ? 'طلبان ينتظران'
              : _waiting == 1
                  ? 'طلب واحد ينتظر'
                  : 'ما فيش طلبات تنتظر',
          bg: PandaColors.warnBg,
          fg: PandaColors.warn,
        ),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 2),
        child: Text(
          'مساعد AI جهّز الطلبات المبدئية هذي وهو يغطي غياب الموظف، '
          'وأسعارها تقديرية. ما فيش دفع ولا التزام لين موظف بشري '
          'يؤكد السعر بنفسه.',
          style: TextStyle(
              fontSize: 14, height: 1.55, color: PandaColors.mutedText),
        ),
      ),
      _prelim(
          0,
          'سماعتان بتغليف هدية · سعر تقديري حوالي 690 د.ل · '
              'الزبون قال «نعم» للطلب المبدئي',
          '690 د.ل'),
      _prelim(
          1,
          'ساعة ذكية + حزام إضافي · سعر تقديري حوالي 575 د.ل · '
              'الزبون قال «نعم» للطلب المبدئي',
          '575 د.ل'),
      SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton.icon(
          onPressed: _invite,
          icon: Icon(PhosphorIcons.userPlus()),
          label: const Text('ادعُ موظفاً جديداً'),
        ),
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          StaggeredEntrance(index: i, child: blocks[i]),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Products (v-merchant-products): published list, audit log, add/edit form
// ---------------------------------------------------------------------------

class _MerchantProduct {
  _MerchantProduct({
    required this.name,
    required this.price,
    required this.oldPrice,
    required this.stock,
    required this.category,
    required this.icon,
  });

  String name;
  int price;
  int oldPrice;
  int stock;
  String category;
  IconData icon;
}

class StoreProductsPage extends StatefulWidget {
  const StoreProductsPage({super.key});

  @override
  State<StoreProductsPage> createState() => _StoreProductsPageState();
}

class _StoreProductsPageState extends State<StoreProductsPage> {
  final _products = <_MerchantProduct>[
    _MerchantProduct(
      name: 'سماعات لاسلكية بعزل ضوضاء وبطارية 40 ساعة',
      price: 349,
      oldPrice: 560,
      stock: 12,
      category: 'صوتيات',
      icon: PhosphorIcons.headphones(PhosphorIconsStyle.duotone),
    ),
    _MerchantProduct(
      name: 'ساعة ذكية بشاشة أموليد ومكالمات بلوتوث',
      price: 540,
      oldPrice: 890,
      stock: 3,
      category: 'ساعات ذكية',
      icon: PhosphorIcons.watch(PhosphorIconsStyle.duotone),
    ),
    _MerchantProduct(
      name: 'لوحة مفاتيح ميكانيكية بإضاءة ملونة',
      price: 310,
      oldPrice: 470,
      stock: 8,
      category: 'هواتف وإكسسوارات',
      icon: PhosphorIcons.keyboard(PhosphorIconsStyle.duotone),
    ),
  ];

  final _audit = <(IconData, String, String, String)>[
    (
      PhosphorIcons.package(PhosphorIconsStyle.duotone),
      'تعديل مخزون (بيانات تجربة)',
      'ساعة ذكية — المخزون عند المتجر صار 3 قطع.',
      'اليوم'
    ),
  ];

  final _name = TextEditingController();
  final _price = TextEditingController();
  final _old = TextEditingController();
  final _stock = TextEditingController();
  final _desc = TextEditingController();
  final _formKey = GlobalKey();
  String _category = 'صوتيات';
  bool _photoOn = false;
  bool _ready = true;
  int _editIndex = -1;
  String? _error;

  static const _categories = [
    'صوتيات',
    'هواتف وإكسسوارات',
    'ساعات ذكية',
    'البيت',
    'أزياء',
    'عناية وعطور',
  ];

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _old.dispose();
    _stock.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _addAudit(IconData icon, String title, String detail) {
    final now = TimeOfDay.now();
    final hour = now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod;
    final minute = now.minute.toString().padLeft(2, '0');
    final suffix = now.period == DayPeriod.am ? 'ص' : 'م';
    _audit.insert(0, (icon, title, detail, '$hour:$minute $suffix'));
  }

  void _scrollToForm() {
    final ctx = _formKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          alignment: 0.05);
    }
  }

  void _newProduct({bool scroll = true}) {
    setState(() {
      _editIndex = -1;
      _photoOn = false;
      _error = null;
      _name.clear();
      _price.clear();
      _old.clear();
      _stock.clear();
      _desc.clear();
    });
    if (scroll) _scrollToForm();
  }

  void _editProduct(int i) {
    final m = _products[i];
    setState(() {
      _editIndex = i;
      _error = null;
      _name.text = m.name;
      _price.text = '${m.price}';
      _old.text = m.oldPrice == 0 ? '' : '${m.oldPrice}';
      _stock.text = '${m.stock}';
      _category = m.category;
    });
    _scrollToForm();
    _toast(context,
        'تعدّل «${m.name}» — غيّر السعر أو المخزون واحفظ بضغطة واحدة.');
  }

  void _bumpStock(int i) {
    setState(() {
      _products[i].stock += 5;
      _addAudit(
        PhosphorIcons.package(PhosphorIconsStyle.duotone),
        'تعديل مخزون: ${_products[i].name}',
        'المخزون عندك في المتجر صار ${_products[i].stock} قطعة.',
      );
    });
    _toast(context,
        'زاد مخزون «${_products[i].name}» عندك في المتجر وصار ${_products[i].stock} (معاينة).');
  }

  void _save() {
    final name = _name.text.trim();
    final price = int.tryParse(_price.text.trim()) ?? 0;
    final old = int.tryParse(_old.text.trim()) ?? 0;
    final stock = int.tryParse(_stock.text.trim());
    if (name.isEmpty) {
      setState(() => _error = 'اكتب اسم المنتج أولاً.');
      return;
    }
    if (price <= 0) {
      setState(() => _error = 'اكتب سعراً صحيحاً بالدينار.');
      return;
    }
    if (stock == null || stock < 0) {
      setState(() => _error = 'اكتب مخزونك الحقيقي عندك في المتجر.');
      return;
    }
    setState(() {
      _error = null;
      if (_editIndex >= 0 && _editIndex < _products.length) {
        final m = _products[_editIndex];
        m
          ..name = name
          ..price = price
          ..oldPrice = old
          ..stock = stock
          ..category = _category;
        _addAudit(
          PhosphorIcons.pencilSimple(PhosphorIconsStyle.duotone),
          'تعديل منتج: $name',
          'السعر $price د.ل والمخزون $stock — انحفظ بضغطة واحدة.',
        );
      } else {
        _products.insert(
          0,
          _MerchantProduct(
            name: name,
            price: price,
            oldPrice: old,
            stock: stock,
            category: _category,
            icon: PhosphorIcons.package(PhosphorIconsStyle.duotone),
          ),
        );
        _addAudit(
          PhosphorIcons.package(PhosphorIconsStyle.duotone),
          'نشر منتج جديد: $name',
          'السعر $price د.ل والمخزون $stock عندك في المتجر.',
        );
      }
    });
    _toast(
      context,
      _editIndex >= 0
          ? 'انحفظت تعديلات «$name» (معاينة) — السعر والمخزون تحدثوا عند الزبائن.'
          : 'اننشر «$name» بسعر $price د.ل (معاينة) — يظهر للزبائن ومخزونه عندك في متجرك.',
    );
    _newProduct(scroll: false);
  }

  Future<void> _deleteSheet(int i) async {
    final m = _products[i];
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.all(12),
        child: GlassSurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(PhosphorIcons.trash(PhosphorIconsStyle.duotone),
                    size: 26, color: PandaColors.badgeRed),
                const SizedBox(width: 10),
                Text('حذف المنتج؟',
                    style: Theme.of(sheet).textTheme.titleLarge),
              ]),
              const SizedBox(height: 10),
              Text(
                  'بتحذف «${m.name}» (${m.price} د.ل · مخزونك ${m.stock}) من متجرك نهائياً.'),
              const SizedBox(height: 12),
              for (final (icon, text) in [
                (
                  PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
                  'المنتج ومخزونه المعروض يختفوا من صفحة متجرك فوراً.'
                ),
                (
                  PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
                  'الطلبات السابقة وفواتيرها تقعد محفوظة زي ما هي.'
                ),
                (
                  PhosphorIcons.listBullets(PhosphorIconsStyle.duotone),
                  'الحذف ينسجل في سجل تدقيق المنتجات بوقته.'
                ),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, size: 20, color: PandaColors.deep),
                      const SizedBox(width: 10),
                      Expanded(child: Text(text)),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              HoldToConfirmButton(
                label: 'حذف المنتج نهائياً',
                icon: PhosphorIcons.trash(PhosphorIconsStyle.duotone),
                backgroundColor: PandaColors.badgeRed,
                // Preview delete sheet: 2.2s hold, release early cancels.
                holdDuration: const Duration(milliseconds: 2200),
                onConfirmed: () {
                  Navigator.of(sheet).pop();
                  setState(() {
                    _products.removeAt(i);
                    _addAudit(
                      PhosphorIcons.trash(PhosphorIconsStyle.duotone),
                      'حذف منتج: ${m.name}',
                      'انحذف من المتجر بعد تأكيد بالضغط المطوّل 2.2 ثانية. الطلبات السابقة وفواتيرها محفوظة.',
                    );
                    if (_editIndex >= _products.length) {
                      _editIndex = -1;
                    }
                  });
                  _toast(context,
                      'انحذف «${m.name}» من متجرك (معاينة) — وانسجل الحذف في سجل تدقيق المنتجات.');
                },
              ),
              const SizedBox(height: 10),
              const Text(
                'اضغط مطولاً 2.2 ثانية للتأكيد وخلّي صبعك لين يكمل '
                'الشريط — الإفلات بدري يلغي وما ينحذف شي.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13.5, height: 1.5, color: PandaColors.mutedText),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(sheet).pop(),
                  child: const Text('إلغاء، بنخلي المنتج'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    TextInputType? keyboard,
    int maxLines = 1,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: controller,
          keyboardType: keyboard,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            filled: true,
            fillColor: PandaColors.background,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(PandaRadius.md)),
          ),
        ),
      );

  Widget _productItem(int i) {
    final m = _products[i];
    return _card(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: PandaColors.softBlue,
              borderRadius: BorderRadius.circular(PandaRadius.md),
            ),
            child: Icon(m.icon, size: 32, color: PandaColors.deep),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name,
                    style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: FontWeight.w800,
                        color: PandaColors.ink)),
                const SizedBox(height: 3),
                Text.rich(
                  TextSpan(
                    text: '${m.category} · مخزونك في المتجر: ',
                    children: [
                      TextSpan(
                          text: '${m.stock}',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      if (m.stock <= 3)
                        const TextSpan(
                          text: ' · قرب يخلص',
                          style: TextStyle(
                              color: PandaColors.warn,
                              fontWeight: FontWeight.w800),
                        ),
                    ],
                  ),
                  style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: PandaColors.mutedText),
                ),
                const SizedBox(height: 3),
                Row(children: [
                  Text('${m.price} د.ل', style: priceStyle(size: 16)),
                  if (m.oldPrice > 0) ...[
                    const SizedBox(width: 8),
                    Text('${m.oldPrice} د.ل',
                        style: const TextStyle(
                            fontSize: 13,
                            color: PandaColors.grey500,
                            decoration: TextDecoration.lineThrough)),
                  ],
                ]),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  OutlinedButton.icon(
                    onPressed: () => _editProduct(i),
                    icon: Icon(PhosphorIcons.pencilSimple(), size: 17),
                    label: const Text('عدّل'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _bumpStock(i),
                    icon: Icon(
                        PhosphorIcons.package(PhosphorIconsStyle.duotone),
                        size: 17),
                    label: const Text('المخزون'),
                  ),
                  // Small delete button so it is not tapped by mistake;
                  // the destructive confirm itself is the Hold sheet.
                  OutlinedButton.icon(
                    onPressed: () => _deleteSheet(i),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PandaColors.badgeRed,
                      side: const BorderSide(color: PandaColors.badgeRed),
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    icon: Icon(PhosphorIcons.trash(PhosphorIconsStyle.duotone),
                        size: 16),
                    label: const Text('حذف', style: TextStyle(fontSize: 13)),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = _editIndex >= 0 && _editIndex < _products.length;
    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
          children: [
            _head(
              'منتجات متجري',
              'مخزونك عندك في متجرك — المنصة بلا مخازن. زيد وعدّل '
                  'منتجاتك وأسعارك وكمياتك من هنا.',
              onBack: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(height: 16),
            PandaTapButton(
              label: 'زيد منتج جديد',
              icon: PhosphorIcons.plus(),
              backgroundColor: PandaColors.deep,
              onPressed: () => _newProduct(),
            ),
            _secTitle(
              PhosphorIcons.squaresFour(PhosphorIconsStyle.duotone),
              'منتجاتك المنشورة',
              trailing: _pill('${_products.length} منتجات'),
            ),
            if (_products.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text('ما عندكش منتجات منشورة توا — زيد أول منتج.'),
              ),
            for (var i = 0; i < _products.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _productItem(i),
            ],
            _secTitle(
              PhosphorIcons.listBullets(PhosphorIconsStyle.duotone),
              'سجل تدقيق المنتجات',
              trailing: _pill('معاينة'),
            ),
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'كل حذف أو تعديل أو تغيير مخزون ينسجل هنا بوقته. '
                    'الحذف يحتاج تأكيداً واضحاً بالضغط المطوّل، وزر '
                    'الحذف صغير باش ما ينضغطش بالغلط.',
                    style: TextStyle(
                        fontSize: 14,
                        height: 1.55,
                        color: PandaColors.mutedText),
                  ),
                  const SizedBox(height: 12),
                  if (_audit.isEmpty)
                    const Text('ما فيش إجراءات مسجلة بعد في هذي المعاينة.'),
                  for (var i = 0; i < _audit.length; i++) ...[
                    if (i > 0) const Divider(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _iconTile(_audit[i].$1, size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_audit[i].$2,
                                  style: const TextStyle(
                                      fontFamily: 'Thmanyah',
                                      fontSize: 15,
                                      height: 1.35,
                                      fontWeight: FontWeight.w800,
                                      color: PandaColors.ink)),
                              const SizedBox(height: 2),
                              Text(_audit[i].$3,
                                  style: const TextStyle(
                                      fontSize: 13.5,
                                      height: 1.5,
                                      color: PandaColors.mutedText)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(_audit[i].$4,
                            style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: PandaColors.mutedText)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            _card(
              Column(
                key: _formKey,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    editing
                        ? 'عدّل: ${_products[_editIndex].name}'
                        : 'زيد منتج جديد',
                    style: const TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: PandaColors.ink),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'المنتج يظهر للزبائن بعد الحفظ، وسعرك ومخزونك '
                    'مسؤوليتك — حدّث الكمية أول ما تبيع من المحل.',
                    style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: PandaColors.mutedText),
                  ),
                  const SizedBox(height: 13),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _photoOn = !_photoOn);
                        _toast(
                            context,
                            _photoOn
                                ? 'انحفظت صورة المنتج (معاينة).'
                                : 'انشالت صورة المنتج (معاينة).');
                      },
                      icon: Icon(
                          PhosphorIcons.camera(PhosphorIconsStyle.duotone)),
                      label: Text(
                          _photoOn ? 'انحفظت صورة المنتج' : 'زيد صورة المنتج'),
                    ),
                  ),
                  const SizedBox(height: 13),
                  _field(_name, 'اسم المنتج',
                      hint: 'مثال: سماعات لاسلكية بعزل ضوضاء'),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _field(_price, 'السعر (د.ل)',
                            hint: '349', keyboard: TextInputType.number),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _field(_old, 'السعر قبل الخصم (اختياري)',
                            hint: '560', keyboard: TextInputType.number),
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _field(_stock, 'المخزون عندك في المتجر',
                            hint: '12', keyboard: TextInputType.number),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DropdownButtonFormField<String>(
                            initialValue: _category,
                            decoration: InputDecoration(
                              labelText: 'الفئة',
                              filled: true,
                              fillColor: PandaColors.background,
                              border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(PandaRadius.md)),
                            ),
                            items: [
                              for (final c in _categories)
                                DropdownMenuItem(value: c, child: Text(c)),
                            ],
                            onChanged: (v) =>
                                setState(() => _category = v ?? _category),
                          ),
                        ),
                      ),
                    ],
                  ),
                  _field(_desc, 'وصف قصير وصادق',
                      hint: 'المواصفات، الضمان، وشنو داخل العلبة...',
                      maxLines: 3),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: PandaColors.background,
                      borderRadius: BorderRadius.circular(PandaRadius.card),
                    ),
                    child: Row(
                      children: [
                        _iconTile(PhosphorIcons.truck(PhosphorIconsStyle.fill)),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('جاهز للتجهيز من مخزونك',
                                  style: TextStyle(
                                      fontFamily: 'Thmanyah',
                                      fontSize: 16,
                                      height: 1.35,
                                      fontWeight: FontWeight.w800,
                                      color: PandaColors.ink)),
                              SizedBox(height: 2),
                              Text(
                                  'تجهّز وتغلّف في متجرك، والمندوب يستلم منك طول',
                                  style: TextStyle(
                                      fontSize: 14,
                                      height: 1.5,
                                      color: PandaColors.mutedText)),
                            ],
                          ),
                        ),
                        Switch(
                          value: _ready,
                          onChanged: (v) => setState(() => _ready = v),
                        ),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: const TextStyle(
                            color: PandaColors.badgeRed,
                            fontWeight: FontWeight.w700)),
                  ],
                  const SizedBox(height: 14),
                  PandaTapButton(
                    label: editing ? 'احفظ التعديلات' : 'انشر المنتج',
                    icon: PhosphorIcons.check(PhosphorIconsStyle.bold),
                    backgroundColor: PandaColors.deep,
                    onPressed: _save,
                  ),
                  const SizedBox(height: 9),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => _newProduct(scroll: false),
                      child: const Text('امسح وابدأ من جديد'),
                    ),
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

// ---------------------------------------------------------------------------
// Store orders (merchant nav «الطلبات»): states, ready/pickup code,
// courier assigned vs honestly no courier nearby yet.
// ---------------------------------------------------------------------------

class StoreOrdersPage extends StatefulWidget {
  const StoreOrdersPage({super.key});

  @override
  State<StoreOrdersPage> createState() => _StoreOrdersPageState();
}

class _StoreOrdersPageState extends State<StoreOrdersPage> {
  // order id -> stage label state kept locally (demo)
  final _stage = <String, int>{
    '#A-1042': 2, // ready, Yusuf assigned
    '#A-1045': 1, // preparing at store
    '#A-1047': 3, // ready, no courier nearby yet
    '#A-1038': 4, // handed to courier
  };
  final _photo = <String>{};

  static const _labels = [
    'جديد — أكّد التجهيز',
    'قيد التجهيز عندك في المتجر',
    'جاهز — تعيّن يوسف للاستلام',
    'جاهز — ما فيش مندوب قريب توا',
    'سلّمته للمندوب',
  ];

  Widget _order(
    String id,
    String items,
    String area, {
    String? code,
  }) {
    final stage = _stage[id] ?? 0;
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _iconTile(PhosphorIcons.package(PhosphorIconsStyle.duotone)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('طلب $id',
                        style: const TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 16,
                            height: 1.35,
                            fontWeight: FontWeight.w800,
                            color: PandaColors.ink)),
                    const SizedBox(height: 2),
                    Text('$items · $area',
                        style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: PandaColors.mutedText)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _pill(
                _labels[stage],
                bg: stage == 3
                    ? PandaColors.warnBg
                    : stage >= 2
                        ? PandaColors.okBg
                        : PandaColors.softBlue,
                fg: stage == 3
                    ? PandaColors.warn
                    : stage >= 2
                        ? PandaColors.success
                        : PandaColors.deep,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (stage == 1) ...[
            const Text(
              'جهّز وغلّف من مخزونك عندك في متجرك — المنصة بلا مخازن، '
              'والمندوب يستلم من باب متجرك طول.',
              style: TextStyle(
                  fontSize: 14, height: 1.55, color: PandaColors.mutedText),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _photo.add(id)),
                icon: Icon(PhosphorIcons.camera()),
                label: Text(_photo.contains(id)
                    ? 'صورة الطرد الجاهز مرفقة'
                    : 'صوّر الطرد الجاهز'),
              ),
            ),
            const SizedBox(height: 10),
            PandaTapButton(
              label: _photo.contains(id)
                  ? 'أكد الجاهزية'
                  : 'صوّر الطرد قبل تأكيد الجاهزية',
              icon: PhosphorIcons.check(PhosphorIconsStyle.bold),
              backgroundColor: PandaColors.deep,
              onPressed: _photo.contains(id)
                  ? () {
                      setState(() => _stage[id] = 2);
                      _toast(context,
                          'طلب $id جاهز (معاينة) — تعيّن يوسف للاستلام من باب متجرك.');
                    }
                  : null,
            ),
          ] else if (stage == 2) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: PandaColors.softBlue,
                borderRadius: BorderRadius.circular(PandaRadius.md),
              ),
              child: Text(
                'رمز تسليم المندوب: ${code ?? '7315'} — قارنه برمز '
                'يوسف قبل ما تسلّمه الطرد من باب متجرك.',
                style: const TextStyle(
                    fontSize: 14, height: 1.55, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 10),
            PandaTapButton(
              label: 'سلّمت الطرد ليوسف',
              icon: PhosphorIcons.package(PhosphorIconsStyle.duotone),
              backgroundColor: PandaColors.deep,
              onPressed: () {
                setState(() => _stage[id] = 4);
                _toast(context,
                    'يوسف استلم طلب $id من متجرك ومتوجه للزبون (معاينة).');
              },
            ),
          ] else if (stage == 3) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: PandaColors.warnBg,
                borderRadius: BorderRadius.circular(PandaRadius.md),
              ),
              child: const Text(
                'بصراحة: ما فيش مندوب قريب توا. الطرد يقعد عندك في '
                'متجرك، ونعلموك والزبون أول ما يتعيّن مندوب — ما فيش '
                'وعد كاذب بوقت توصيل.',
                style: TextStyle(
                    fontSize: 14, height: 1.55, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 10),
            PandaTapButton(
              label: 'عاود البحث على مندوب',
              icon: PhosphorIcons.arrowClockwise(),
              backgroundColor: PandaColors.deep,
              onPressed: () => _toast(context,
                  'عاودنا البحث (معاينة) — لسه ما فيش مندوب قريب، والطرد عندك في متجرك.'),
            ),
          ] else
            const Text('المندوب استلم من متجرك ومتوجه للزبون.',
                style: TextStyle(
                    fontSize: 14, height: 1.55, color: PandaColors.mutedText)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocks = <Widget>[
      _head(
        'طلبات متجري',
        'جهّز وغلّف عندك في متجرك، والمندوب يستلم منك طول — بيانات معاينة',
      ),
      _order('#A-1042', 'سماعات لاسلكية بعزل ضوضاء × 1', 'حي الأندلس',
          code: '7315'),
      _order('#A-1045', 'ساعة ذكية بشاشة أموليد × 1', 'السراج'),
      _order('#A-1047', 'لوحة مفاتيح ميكانيكية × 1', 'جنزور'),
      _order('#A-1038', 'سماعات لاسلكية × 1', 'حي الأندلس'),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          StaggeredEntrance(index: i, child: blocks[i]),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Store wallet: balance, movements explained by reason, withdraw (Hold 1.8)
// ---------------------------------------------------------------------------

class StoreWalletPage extends StatefulWidget {
  const StoreWalletPage({super.key});

  @override
  State<StoreWalletPage> createState() => _StoreWalletPageState();
}

class _StoreWalletPageState extends State<StoreWalletPage> {
  final _amount = TextEditingController();
  bool _requested = false;
  String? _error;
  static const _balance = 1240;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Widget _movement(
    IconData icon,
    String title,
    String reason,
    String amount, {
    bool positive = true,
  }) =>
      _card(
        Row(
          children: [
            _iconTile(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontFamily: 'Thmanyah',
                          fontSize: 16,
                          height: 1.35,
                          fontWeight: FontWeight.w800,
                          color: PandaColors.ink)),
                  const SizedBox(height: 2),
                  Text(reason,
                      style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: PandaColors.mutedText)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(amount,
                style: priceStyle(
                    size: 16,
                    color: positive ? PandaColors.success : PandaColors.ink)),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
          children: [
            _head(
              'محفظة المتجر والسحب',
              '$_storeName · بيانات معاينة',
              onBack: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(PhosphorIcons.shoppingBag(PhosphorIconsStyle.fill),
                          size: 22, color: PandaColors.sky),
                      const SizedBox(width: 8),
                      const Text('رصيد متجرك المتاح',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: PandaColors.sky)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('1,240 د.ل',
                      style: priceStyle(size: 32, color: Colors.white)),
                  const SizedBox(height: 4),
                  const Text(
                    'من طلبات مكتملة وصلت لحسابك — بيانات معاينة، '
                    'الأرقام النهائية بعد ربط الدفع الحقيقي.',
                    style: TextStyle(
                        fontSize: 14, height: 1.55, color: Colors.white),
                  ),
                ],
              ),
            ),
            _secTitle(
              PhosphorIcons.listBullets(PhosphorIconsStyle.duotone),
              'آخر الحركات',
            ),
            _movement(
              PhosphorIcons.package(PhosphorIconsStyle.duotone),
              'طلب #A-1042 — تم التسليم',
              'حق منتجك بعد ما الزبون استلم طلبه',
              '+349 د.ل',
            ),
            const SizedBox(height: 10),
            _movement(
              PhosphorIcons.package(PhosphorIconsStyle.duotone),
              'طلب #A-1038 — تم التسليم',
              'حق منتجك بعد ما الزبون استلم طلبه',
              '+215 د.ل',
            ),
            const SizedBox(height: 10),
            _movement(
              PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.duotone),
              'استرجاع طلب #P-0910',
              'رجع حق الزبون بعد مراجعة الشكوى وموافقتك البشرية',
              '−85 د.ل',
              positive: false,
            ),
            const SizedBox(height: 10),
            _movement(
              PhosphorIcons.wallet(PhosphorIconsStyle.duotone),
              'سحب سابق لحسابك',
              'طلب سحب أكّدته بنفسك ووصل لحسابك',
              '−500 د.ل',
              positive: false,
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                'كل حركة موضحة بسببها، وفاتورة كل طلبية توصلك منفصلة.',
                style: TextStyle(
                    fontSize: 14, height: 1.55, color: PandaColors.mutedText),
              ),
            ),
            _secTitle(
              PhosphorIcons.coins(PhosphorIconsStyle.duotone),
              'اطلب سحب',
            ),
            if (_requested)
              _card(
                Row(
                  children: [
                    Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                        size: 30, color: PandaColors.success),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('انبعت طلب السحب',
                              style: TextStyle(
                                  fontFamily: 'Thmanyah',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: PandaColors.ink)),
                          SizedBox(height: 2),
                          Text('بيانات معاينة — بلا تحويل حقيقي بعد',
                              style: TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: PandaColors.mutedText)),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              TextField(
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'مبلغ السحب (د.ل)',
                  hintText: 'مثال: 500',
                  errorText: _error,
                  filled: true,
                  fillColor: PandaColors.surface,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(PandaRadius.md)),
                ),
              ),
              const SizedBox(height: 12),
              HoldToConfirmButton(
                label: 'اطلب السحب — اضغط مطولاً',
                icon: PhosphorIcons.wallet(PhosphorIconsStyle.duotone),
                onConfirmed: () {
                  final v = double.tryParse(_amount.text.trim());
                  if (v == null || v <= 0 || v > _balance) {
                    setState(() => _error = 'اكتب مبلغ صحيح ما يفوتش رصيدك');
                    return;
                  }
                  setState(() {
                    _error = null;
                    _requested = true;
                  });
                },
              ),
              const SizedBox(height: 10),
              const Text(
                'السحب إجراء مالي مهم: اضغط مطولاً 1.8 ثانية للتأكيد، '
                'وسيّب صبعك بدري يلغي وما ينبعت شي.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13.5, height: 1.5, color: PandaColors.mutedText),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
