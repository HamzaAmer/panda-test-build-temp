import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'additions.dart';
import 'auth_flow.dart';
import 'final_pages.dart';
import 'gaps.dart';
import 'orders_screen.dart';
import 'rfq_screen.dart';
import 'roles_screen.dart';

/// حسابي — organized sections matching the approved ATLAS preview
/// element-for-element (Hamza page-by-page, 100% target): gradient hero
/// with avatar/VIP/edit + stats inside, auth entry, طلبي (6 states +
/// last order), المدفوعات والمحفظة, عناويني وطلباتي الخاصة,
/// الحماية والدعم, إعدادات الحساب, workspace switcher (Agent.md:
/// one account, switcher only with >1 active workspace — التسوّق /
/// مهام التوصيل / store name; admin web separate, never in this list),
/// then separated danger zone: logout + delete with consequences,
/// reason chips, Hold 1.8s logout / 3.0s delete, audit log.
/// TODO(codex): Supabase Auth, workspaces from server memberships
/// (server re-checks every operation incl. notification deep links,
/// remember last workspace, fall back to التسوّق when access ends),
/// wallet/invoices/coupons, addresses, followed stores, logout,
/// account deletion by anonymization — demo only, nothing executes.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String _name = 'حمزة';
  String _city = 'طرابلس';
  int _workspace = 0; // 0 التسوّق, 1 مهام التوصيل, 2 store (demo)
  final List<String> _audit = [];

  void _push(Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), duration: const Duration(seconds: 3)),
      );

  @override
  Widget build(BuildContext context) {
    final groups = <Widget>[
      _header(),
      _hero(context),
      _authGroup(context),
      _ordersGroup(context),
      _paymentsGroup(context),
      _addressesGroup(context),
      _protectionGroup(context),
      _settingsGroup(context),
      _workspaceSwitcher(context),
      _dangerZone(context),
      const Padding(
        padding: EdgeInsets.only(top: 2),
        child: Text(
          'بيانات معاينة للتصميم — ما فيش حذف ولا خروج حقيقي من هنا.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: PandaColors.grey500),
        ),
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      children: [
        for (var i = 0; i < groups.length; i++) ...[
          StaggeredEntrance(index: i, child: groups[i]),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _header() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('حسابي',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        SizedBox(height: 2),
        Text('طلباتك ومدفوعاتك وعناوينك ودعمك، كل قسم بروحه · بيانات معاينة',
            style: TextStyle(fontSize: 13, color: PandaColors.grey500)),
      ],
    );
  }

  // ===== hero: gradient, avatar, VIP, edit, stats inside =====
  Widget _hero(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF123A52), PandaColors.ink],
          stops: [0, 0.74],
        ),
        boxShadow: [
          BoxShadow(
            color: PandaColors.ink.withValues(alpha: 0.26),
            blurRadius: 44,
            offset: const Offset(0, 22),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(21),
                  border: Border.all(
                      color: PandaColors.sky.withValues(alpha: 0.45), width: 2),
                ),
                child: Text(_name.isEmpty ? 'ح' : _name.characters.first,
                    style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                        color: PandaColors.sky)),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(_name,
                            style: const TextStyle(
                                fontSize: 21,
                                height: 1.3,
                                fontWeight: FontWeight.w900,
                                color: Colors.white)),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: PandaColors.sky.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                                color: PandaColors.sky.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                  PhosphorIcons.crown(
                                      PhosphorIconsStyle.duotone),
                                  size: 13,
                                  color: PandaColors.sky),
                              const SizedBox(width: 5),
                              const Text('عضو VIP',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: PandaColors.sky)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text('$_city · عضو منذ 2026 · حساب موثّق برقم الهاتف',
                        style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.65,
                            color: Color(0xFFC7DCEA))),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => editProfileSheet(context,
                    name: _name,
                    city: _city,
                    onSave: (name, city) => setState(() {
                          _name = name;
                          _city = city;
                        })),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 42),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(999),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.28)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(PhosphorIcons.sparkle(PhosphorIconsStyle.duotone),
                          size: 15, color: PandaColors.sky),
                      const SizedBox(width: 6),
                      const Text('تعديل',
                          style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _stat(
                icon: PhosphorIcons.heart(PhosphorIconsStyle.fill),
                value: '0',
                label: 'المفضلة',
                onTap: () => _push(const FavouritesScreen()),
              ),
              const SizedBox(width: 8),
              _stat(
                icon: PhosphorIcons.clockCounterClockwise(
                    PhosphorIconsStyle.duotone),
                value: '3',
                label: 'السجل',
                onTap: () => _push(const OrdersScreen()),
              ),
              const SizedBox(width: 8),
              _stat(
                icon: PhosphorIcons.ticket(PhosphorIconsStyle.duotone),
                value: '2',
                label: 'الكوبونات',
                onTap: () => _push(const CouponsScreen()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat({
    required IconData icon,
    required String value,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.fromLTRB(4, 11, 4, 9),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: PandaColors.sky),
              Text(value,
                  style: const TextStyle(
                      fontSize: 17,
                      height: 1.35,
                      fontWeight: FontWeight.w900,
                      color: Colors.white)),
              Text(label,
                  style:
                      const TextStyle(fontSize: 11, color: Color(0xFFA9C2D4))),
            ],
          ),
        ),
      ),
    );
  }

  // ===== shared group / row (preview .acct-group / .acct-row) =====
  Widget _group({
    required IconData headIcon,
    required String title,
    Widget? headTrailing,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: PandaColors.ink.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(headIcon, size: 21, color: PandaColors.deep),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 16.5, fontWeight: FontWeight.w900)),
              ),
              if (headTrailing != null) headTrailing,
            ],
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }

  Widget _row({
    required IconData icon,
    required String title,
    required String subtitle,
    String? count,
    bool first = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 62),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 13),
        decoration: first
            ? null
            : const BoxDecoration(
                border: Border(top: BorderSide(color: PandaColors.grey100))),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: PandaColors.softBlue,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 22, color: PandaColors.deep),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.45,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.6,
                          color: PandaColors.grey500)),
                ],
              ),
            ),
            if (count != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: PandaColors.softBlue,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(count,
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: PandaColors.deep)),
              )
            else
              Icon(PhosphorIcons.caretLeft(),
                  size: 18, color: PandaColors.grey300),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: PandaColors.softBlue,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(text,
            style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: PandaColors.deep)),
      );

  // ===== auth entry =====
  Widget _authGroup(BuildContext context) {
    return _group(
      headIcon: PhosphorIcons.lockKey(PhosphorIconsStyle.duotone),
      title: 'الدخول وتسجيل الحساب',
      headTrailing: _pill('معاينة'),
      children: [
        _row(
          first: true,
          icon: PhosphorIcons.userCircle(),
          title: 'تسجيل الدخول',
          subtitle:
              'برقم هاتفك الليبي ‎+218‎ ورمز تأكيد من 6 أرقام، بلا كلمة سر',
          onTap: () => _push(AuthScreen(
              signup: false, onDone: () => Navigator.of(context).pop())),
        ),
        _row(
          icon: PhosphorIcons.userPlus(),
          title: 'إنشاء حساب جديد',
          subtitle: 'الاسم ورقم الهاتف ورمز التأكيد — وتبدأ في مساحة التسوّق',
          onTap: () => _push(AuthScreen(
              signup: true, onDone: () => Navigator.of(context).pop())),
        ),
      ],
    );
  }

  // ===== طلبي =====
  Widget _ordersGroup(BuildContext context) {
    final states = <(IconData, String, int, VoidCallback)>[
      (
        PhosphorIcons.creditCard(PhosphorIconsStyle.duotone),
        'قيد الدفع',
        0,
        () => _push(const OrdersScreen())
      ),
      (
        PhosphorIcons.package(PhosphorIconsStyle.duotone),
        'قيد التجهيز',
        1,
        () => _push(const OrdersScreen())
      ),
      (
        PhosphorIcons.truck(PhosphorIconsStyle.fill),
        'في الطريق',
        1,
        () => _push(const OrdersScreen())
      ),
      (
        PhosphorIcons.checkCircle(PhosphorIconsStyle.duotone),
        'تم الاستلام',
        1,
        () => _push(const OrdersScreen())
      ),
      (
        PhosphorIcons.star(PhosphorIconsStyle.duotone),
        'قيد التقييم',
        1,
        () => _push(const OrdersScreen())
      ),
      (
        PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.duotone),
        'مسترجع',
        0,
        () => _push(const OrdersScreen())
      ),
    ];
    return _group(
      headIcon: PhosphorIcons.package(PhosphorIconsStyle.duotone),
      title: 'طلبي',
      headTrailing: InkWell(
        onTap: () => _push(const OrdersScreen()),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('كل الطلبات',
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: PandaColors.deep)),
            Icon(PhosphorIcons.caretLeft(), size: 15, color: PandaColors.deep),
          ],
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 10),
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 4,
            childAspectRatio: 1.15,
            children: [
              for (final (icon, label, count, onTap) in states)
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: onTap,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Badge(
                        isLabelVisible: count > 0,
                        label: Text('$count'),
                        backgroundColor: PandaColors.badgeRed,
                        child: Icon(icon, size: 27, color: PandaColors.ink),
                      ),
                      const SizedBox(height: 6),
                      Text(label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: PandaColors.grey700)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: PandaColors.background,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: PandaColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('آخر طلبية · #A-1042',
                        style: TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w900)),
                  ),
                  Text('349 د.ل',
                      style: priceStyle(size: 16, color: PandaColors.deep)),
                ],
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [PandaColors.softBlue, Colors.white],
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                        PhosphorIcons.headphones(PhosphorIconsStyle.duotone),
                        size: 30,
                        color: PandaColors.deep),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('سماعات لاسلكية عازلة للضوضاء Pro',
                            style: TextStyle(
                                fontSize: 13.5,
                                height: 1.55,
                                fontWeight: FontWeight.w800)),
                        SizedBox(height: 2),
                        Text(
                            'في الطريق إليك · المندوب استلم من المتجر ومتوجه ليك',
                            style: TextStyle(
                                fontSize: 12,
                                height: 1.6,
                                color: PandaColors.grey500)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: PandaColors.sky,
                        foregroundColor: PandaColors.ink,
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999)),
                      ),
                      onPressed: () => _push(const OrdersScreen()),
                      child: const Text('تتبع الطلبية',
                          style: TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999)),
                      ),
                      onPressed: () => _push(const InvoiceScreen(
                        orderId: '#A-1042',
                        store: 'متجر النور للإلكترونيات',
                        lines: [('سماعات لاسلكية عازلة للضوضاء Pro', 1, 349)],
                      )),
                      child: const Text('الفاتورة',
                          style: TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: PandaColors.ink,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999)),
                  ),
                  // One tap — reorder is ordinary (Hamza 2026-12-30).
                  onPressed: () => addToCartSheet(
                      context, DemoData.products.first,
                      quantity: 1, color: 'أسود', total: 349),
                  icon: Icon(PhosphorIcons.arrowClockwise(),
                      size: 18, color: PandaColors.sky),
                  label: const Text('إعادة الطلب',
                      style: TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===== المدفوعات والمحفظة =====
  Widget _paymentsGroup(BuildContext context) {
    return _group(
      headIcon: PhosphorIcons.wallet(PhosphorIconsStyle.duotone),
      title: 'المدفوعات والمحفظة',
      children: [
        _row(
          first: true,
          icon: PhosphorIcons.listBullets(PhosphorIconsStyle.duotone),
          title: 'الفواتير والإيصالات',
          subtitle: '3 إيصالات للطلبات',
          onTap: () => _push(const InvoicesScreen()),
        ),
        _row(
          icon: PhosphorIcons.creditCard(PhosphorIconsStyle.duotone),
          title: 'بطاقاتي ومحافظي',
          subtitle: 'وسائل دفع تجريبية — النهائية بعد اختيار المزود',
          onTap: () => _push(const WalletsScreen()),
        ),
        _row(
          icon: PhosphorIcons.coins(PhosphorIconsStyle.duotone),
          title: 'الكوبونات والرصيد والنقاط',
          subtitle: 'بيانات تجربة: رصيد 125 د.ل · 240 نقطة · 2 كوبون',
          onTap: () => _push(const CouponsScreen()),
        ),
      ],
    );
  }

  // ===== عناويني وطلباتي الخاصة =====
  Widget _addressesGroup(BuildContext context) {
    return _group(
      headIcon: PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
      title: 'عناويني وطلباتي الخاصة',
      children: [
        _row(
          first: true,
          icon: PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
          title: 'عنوان التوصيل',
          subtitle: '2 عناوين محفوظة داخل ليبيا',
          onTap: () => _push(const AddressesScreen()),
        ),
        _row(
          icon: PhosphorIcons.handshake(PhosphorIconsStyle.duotone),
          title: 'انشر طلب سعر · عروض طلبك',
          subtitle: '3 عروض جديدة · 1 محفوظة',
          count: '3 جدد',
          onTap: () => _push(const RfqScreen()),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () => openProduct(context, DemoData.products.first),
          child: Container(
            margin: const EdgeInsets.fromLTRB(0, 4, 0, 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: PandaColors.softBlue,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                  color: PandaColors.sky.withValues(alpha: 0.55), width: 1.5),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(PhosphorIcons.tag(PhosphorIconsStyle.duotone),
                    size: 23, color: PandaColors.deep),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('تنبيه انخفاض سعر منتج محفوظ · اليوم',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: PandaColors.deep)),
                      SizedBox(height: 3),
                      Text(
                          'سماعة لاسلكية عازلة للضوضاء — الآن 215 د.ل بدل 260 د.ل',
                          style: TextStyle(
                              fontSize: 13,
                              height: 1.7,
                              color: PandaColors.grey700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _row(
          icon: PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
          title: 'المتاجر اللي نتابعها',
          subtitle: '0 متجر متابع',
          onTap: () => _push(const FollowedStoresScreen()),
        ),
      ],
    );
  }

  // ===== الحماية والدعم =====
  Widget _protectionGroup(BuildContext context) {
    return _group(
      headIcon: PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
      title: 'الحماية والدعم',
      children: [
        _row(
          first: true,
          icon: PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
          title: 'حماية طلبات ATLAS',
          subtitle: 'دفع آمن، استرجاع حقك، دعم وخصوصية البيانات',
          onTap: () => _push(const ProtectionScreen()),
        ),
        _row(
          icon: PhosphorIcons.lockKey(PhosphorIconsStyle.duotone),
          title: 'الخصوصية والموقع',
          subtitle:
              'موقع المندوب بموافقته وبس أثناء التوصيل، وعنوانك للتوصيل بس',
          onTap: () => _push(const PrivacyScreen()),
        ),
        _row(
          icon: PhosphorIcons.headset(PhosphorIconsStyle.fill),
          title: 'دعم ATLAS',
          subtitle: 'تذاكر دعم وردود على طلباتك ودفعك وإرجاعك',
          onTap: () => _push(const SupportScreen()),
        ),
      ],
    );
  }

  // ===== إعدادات الحساب =====
  Widget _settingsGroup(BuildContext context) {
    return _group(
      headIcon: PhosphorIcons.gear(PhosphorIconsStyle.duotone),
      title: 'إعدادات الحساب',
      children: [
        _row(
          first: true,
          icon: PhosphorIcons.gear(PhosphorIconsStyle.duotone),
          title: 'الإعدادات',
          subtitle: 'الحساب، المدينة، الإشعارات، الأمان والخصوصية',
          onTap: () => _push(const SettingsScreen()),
        ),
        _row(
          icon: PhosphorIcons.image(PhosphorIconsStyle.duotone),
          title: 'الهوية والمطبوعات',
          subtitle: 'صندوق التوصيل والستيكر والختم الرسمي',
          onTap: () => _push(DemoListScreen(
            title: 'الهوية والمطبوعات',
            intro: 'مواد هوية ATLAS الرسمية للمتاجر — بيانات معاينة',
            rows: [
              (
                PhosphorIcons.package(),
                'صندوق التوصيل',
                'صندوق بهوية ATLAS لكل طلبية'
              ),
              (
                PhosphorIcons.ticket(),
                'ستيكر الإغلاق',
                'ستيكر يبين إن الطرد ما تفتحش'
              ),
              (
                PhosphorIcons.shieldCheck(),
                'الختم الرسمي',
                'ختم المتجر الموثّق على الفاتورة'
              ),
            ],
          )),
        ),
      ],
    );
  }

  // ===== تبديل مساحة العمل (Agent.md) =====
  Widget _workspaceSwitcher(BuildContext context) {
    final spaces = <(IconData, String, String)>[
      (
        PhosphorIcons.shoppingBag(PhosphorIconsStyle.duotone),
        'التسوّق',
        'سلتك وعناوينك ومشترياتك الشخصية'
      ),
      (
        PhosphorIcons.motorcycle(PhosphorIconsStyle.duotone),
        'مهام التوصيل',
        'المهام المعيّنة ليك كمندوب معتمد'
      ),
      (
        PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
        'متجر النور للإلكترونيات',
        'مبيعات المتجر ومخزونه في مساحته'
      ),
    ];
    return _group(
      headIcon: PhosphorIcons.arrowsLeftRight(PhosphorIconsStyle.duotone),
      title: 'تبديل مساحة العمل',
      headTrailing: _pill('معاينة'),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'حساب واحد للتسوّق والعمل. المبدّل يظهر بس عند أكثر من مساحة '
            'مفعّلة، والتطبيق يتذكّر آخر مساحة اخترتها ويرجع للتسوّق لو '
            'انتهى وصولك ليها. التبديل في نفس جلسة الدخول، والخادم يتحقق '
            'من صلاحيتك عند كل عملية. لوحة إدارة المنصة على الويب بحساب '
            'إداري خاص، مش في هذي القائمة.',
            style: TextStyle(
                fontSize: 12.5, height: 1.7, color: PandaColors.grey500),
          ),
        ),
        for (var i = 0; i < spaces.length; i++)
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() => _workspace = i);
              if (i > 0) _push(const RolesScreen());
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color:
                    _workspace == i ? PandaColors.ink : PandaColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color:
                        _workspace == i ? PandaColors.ink : PandaColors.border),
              ),
              child: Row(
                children: [
                  Icon(spaces[i].$1,
                      size: 22,
                      color:
                          _workspace == i ? PandaColors.sky : PandaColors.deep),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(spaces[i].$2,
                            style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: _workspace == i
                                    ? Colors.white
                                    : PandaColors.ink)),
                        Text(spaces[i].$3,
                            style: TextStyle(
                                fontSize: 12,
                                height: 1.6,
                                color: _workspace == i
                                    ? const Color(0xFFA9C2D4)
                                    : PandaColors.grey500)),
                      ],
                    ),
                  ),
                  if (_workspace == i)
                    Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                        size: 20, color: PandaColors.sky),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ===== danger zone =====
  Widget _dangerZone(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF3CACA), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
                  size: 21, color: PandaColors.badgeRed),
              const SizedBox(width: 8),
              const Text('الخروج وحذف الحساب',
                  style:
                      TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'تسجيل الخروج يطلعك من الجهاز بس وحسابك يقعد. حذف الحساب خطوة '
            'ثانية ونهائية — اقرأ شنو يصير قبل ما تقرر.',
            style: TextStyle(
                fontSize: 12.5, height: 1.75, color: PandaColors.grey700),
          ),
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: PandaColors.ink,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                  side: const BorderSide(color: PandaColors.border, width: 1.5),
                ),
              ),
              onPressed: () => _logoutSheet(context),
              icon: Icon(PhosphorIcons.arrowUUpRight(),
                  size: 20, color: PandaColors.deep),
              label: const Text('تسجيل الخروج',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: const Color(0xFFF0B9B9), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(PhosphorIcons.trash(PhosphorIconsStyle.duotone),
                        size: 21, color: PandaColors.badgeRed),
                    const SizedBox(width: 8),
                    const Text('حذف الحساب نهائياً',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: PandaColors.badgeRed)),
                  ],
                ),
                const SizedBox(height: 10),
                for (final line in const [
                  'ينحذف حسابك وبياناتك وعناوينك ومفضلتك نهائياً، وما فيش استرجاع.',
                  'تخسر رصيدك ونقاطك وكوبوناتك، وسجل طلباتك وفواتيرك.',
                  'لو عندك طلب جارٍ أو شكوى مفتوحة، كمّلها قبل الحذف.',
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                            PhosphorIcons.warningCircle(
                                PhosphorIconsStyle.duotone),
                            size: 16,
                            color: PandaColors.badgeRed),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(line,
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  height: 1.7,
                                  color: PandaColors.grey700)),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: PandaColors.badgeRed,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999)),
                    ),
                    onPressed: () => _deleteSheet(context),
                    icon: Icon(PhosphorIcons.trash(), size: 20),
                    label: const Text('حذف حسابي',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: PandaColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(PhosphorIcons.listBullets(PhosphorIconsStyle.duotone),
                        size: 19, color: PandaColors.deep),
                    const SizedBox(width: 8),
                    const Text('سجل إجراءات الحساب',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w900)),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'الخروج وحذف الحساب يتأكدوا بالضغط المطوّل وينسجلوا هنا. '
                  'سجل معاينة داخل هذي الجلسة بس.',
                  style: TextStyle(
                      fontSize: 12, height: 1.7, color: PandaColors.grey500),
                ),
                for (final entry in _audit)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('· $entry',
                        style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.6,
                            color: PandaColors.grey700)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _sheet(BuildContext context, Widget child) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(12),
        child: GlassSurface(padding: const EdgeInsets.all(20), child: child),
      ),
    );
  }

  void _logoutSheet(BuildContext context) {
    _sheet(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(PhosphorIcons.arrowUUpRight(),
                  size: 22, color: PandaColors.deep),
              const SizedBox(width: 8),
              const Text('تسجيل الخروج؟',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'بتطلع من حسابك على هذا الجهاز بس. طلباتك ورصيدك ونقاطك يقعدوا '
            'محفوظين، وتقدر ترجع برقم هاتفك في أي وقت.',
            style: TextStyle(fontSize: 14, height: 1.7),
          ),
          const SizedBox(height: 8),
          const Text(
            'التأكيد بالضغط المطوّل 1.8 ثانية — سيّب صبعك بدري يلغي. '
            'الإجراء ينسجل في سجل إجراءات الحساب (معاينة).',
            style: TextStyle(fontSize: 12.5, color: PandaColors.grey500),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999)),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إلغاء'),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                flex: 2,
                child: HoldToConfirmButton(
                  label: 'تسجيل الخروج',
                  icon: PhosphorIcons.arrowUUpRight(),
                  holdDuration: const Duration(milliseconds: 1800),
                  // TODO(codex): Supabase Auth sign-out + audit log.
                  onConfirmed: () {
                    Navigator.of(context).pop();
                    setState(() => _audit.add(
                        'تسجيل خروج — انأكد بالضغط المطوّل وانسجل (معاينة)'));
                    _toast(
                        'تم تسجيل الخروج (معاينة) — حسابك وبياناتك محفوظين، والإجراء انسجل في سجل الحساب.');
                    _push(AuthScreen(
                        signup: false,
                        onDone: () => Navigator.of(context).pop()));
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _deleteSheet(BuildContext context) {
    String? reason;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: const EdgeInsets.all(12),
          child: GlassSurface(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(PhosphorIcons.trash(),
                        size: 22, color: PandaColors.badgeRed),
                    const SizedBox(width: 8),
                    const Text('حذف الحساب نهائياً؟',
                        style: TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w900)),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                    'هذي خطوة ما تتراجعش. قبل ما تكمل، تأكد إنك فاهم شنو بيصير:',
                    style: TextStyle(fontSize: 14, height: 1.7)),
                const SizedBox(height: 8),
                for (final line in const [
                  'حسابك وبياناتك وعناوينك ومفضلتك ينحذفوا نهائياً.',
                  'رصيدك (125 د.ل) ونقاطك (240) وكوبوناتك يضيعوا.',
                  'سجل طلباتك وفواتيرك ومحادثاتك ما عادش تقدر توصلهم.',
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                            PhosphorIcons.warningCircle(
                                PhosphorIconsStyle.duotone),
                            size: 16,
                            color: PandaColors.badgeRed),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(line,
                                style: const TextStyle(
                                    fontSize: 13, height: 1.7))),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                const Text('علاش تبي تحذف حسابك؟',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(height: 11),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option in const [
                      'ما عادش نستخدم التطبيق',
                      'عندي حساب ثاني',
                      'قلق على خصوصيتي',
                      'سبب ثاني',
                    ])
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => setSheetState(() => reason = option),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 42),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 9),
                          decoration: BoxDecoration(
                            color: reason == option
                                ? PandaColors.ink
                                : Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                                color: reason == option
                                    ? PandaColors.ink
                                    : PandaColors.border,
                                width: 1.5),
                          ),
                          child: Text(option,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: reason == option
                                      ? Colors.white
                                      : PandaColors.grey700)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                HoldToConfirmButton(
                  height: 54,
                  label: reason == null
                      ? 'اختر سبباً أولاً'
                      : 'حذف الحساب نهائياً',
                  icon: PhosphorIcons.trash(),
                  backgroundColor: const Color(0xFFFDECEC),
                  foregroundColor: PandaColors.badgeRed,
                  fillColor: PandaColors.badgeRed,
                  holdDuration: const Duration(milliseconds: 3000),
                  // TODO(codex): delete by anonymization, record reason,
                  // sign out. Demo: nothing executes.
                  onConfirmed: reason == null
                      ? null
                      : () {
                          Navigator.of(sheetContext).pop();
                          setState(() => _audit.add(
                              'طلب حذف حساب — انأكد بالضغط المطوّل 3 ثواني وانسجل (معاينة — ما انحذف شي فعلياً)'));
                          _toast(
                              'معاينة: انسجل طلب حذف الحساب في سجل الإجراءات — هنا يتنفذ الحذف النهائي في النسخة الحقيقية، وحسابك ما انحذفش.');
                        },
                ),
                const SizedBox(height: 8),
                const Text(
                  'اضغط مطولاً 3 ثواني وخلّي صبعك على الزر لين يكمل الشريط — '
                  'لو سيّبته بدري يلغي ويرجع من الصفر. الإجراء ينسجل في سجل '
                  'إجراءات الحساب. هذي معاينة، ما يتنفذش حذف حقيقي.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: PandaColors.grey500),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999)),
                    ),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: const Text('إلغاء، بنخلي حسابي'),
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
