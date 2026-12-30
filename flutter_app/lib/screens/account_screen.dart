import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../data/demo_data.dart';
import 'additions.dart';
import 'gaps.dart';
import 'rfq_screen.dart';
import 'orders_screen.dart';
import 'roles_screen.dart';

/// Account, reorganized like Alibaba / the big commerce apps and
/// approved by Hamza 2026-12-30: profile header with VIP + edit, stats,
/// طلبي with six order states + last order + reorder, المدفوعات, المزيد,
/// workspace role switcher, then a separated danger zone with logout and
/// account deletion (consequences + reason + hold-to-confirm).
/// Every confirmation here is hold-to-confirm; cancel stays a tap.
/// TODO(codex): Supabase Auth + phone verification, addresses,
/// notifications/push tokens, wallet/invoices/coupons, followed stores,
/// logout, and account deletion by anonymization (financial entries kept
/// anonymized) — demo only, nothing here executes for real.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  int _role = 0; // 0 customer, 1 store, 2 courier, 3 admin (preview)
  String _name = 'أهلاً بيك في PANDA';
  String _city = 'طرابلس';

  @override
  Widget build(BuildContext context) {
    final groups = <Widget>[
      _profileHeader(context),
      _statsRow(context),
      _ordersGroup(context),
      _group(
        context,
        title: 'المدفوعات',
        rows: [
          _row(
            icon: PhosphorIcons.clipboardText(),
            title: 'الفواتير والإيصالات',
            subtitle: '3 إيصالات للطلبات — بيانات معاينة',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const InvoicesScreen())),
          ),
          _row(
            icon: PhosphorIcons.creditCard(),
            title: 'بطاقاتي ومحافظي',
            subtitle: 'سداد، معاملات، موبي كاش، إدفعلي',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const WalletsScreen())),
          ),
          _row(
            icon: PhosphorIcons.coins(),
            title: 'الكوبونات والرصيد والنقاط',
            subtitle: 'رصيد 0 د.ل · 55 نقطة · 2 كوبون — بيانات معاينة',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const CouponsScreen())),
          ),
        ],
      ),
      _group(
        context,
        title: 'المزيد',
        rows: [
          _row(
            icon: PhosphorIcons.mapPin(),
            title: 'عنوان التوصيل',
            subtitle: '2 عناوين محفوظة داخل ليبيا — بيانات معاينة',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddressPinScreen())),
          ),
          _row(
            icon: PhosphorIcons.sparkle(),
            title: 'انشر طلب سعر · عروض طلبك',
            subtitle: '3 عروض جديدة · 1 محفوظة — بيانات معاينة',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const RfqScreen())),
          ),
          _priceDropAlert(context),
          _row(
            icon: PhosphorIcons.storefront(),
            title: 'المتاجر اللي نتابعها',
            subtitle: '0 متجر متابَع',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const FollowedStoresScreen())),
          ),
          _row(
            icon: PhosphorIcons.images(),
            title: 'الهوية والمطبوعات',
            subtitle: 'صندوق التوصيل والستيكر والختم الرسمي',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => DemoListScreen(
                      title: 'الهوية والمطبوعات',
                      intro: 'مواد هوية PANDA الرسمية للمتاجر — بيانات معاينة',
                      rows: [
                        (PhosphorIcons.package(), 'صندوق التوصيل', 'صندوق بهوية PANDA لكل طلبية'),
                        (PhosphorIcons.ticket(), 'ستيكر الإغلاق', 'ستيكر يبين إن الطرد ما تفتحش'),
                        (PhosphorIcons.shieldCheck(), 'الختم الرسمي', 'ختم المتجر الموثّق على الفاتورة'),
                      ],
                    ))),
          ),
          _row(
            icon: PhosphorIcons.shieldCheck(),
            title: 'حماية طلبات PANDA',
            subtitle: 'دفع آمن داخل التطبيق، استرجاع حقك، دعم وخصوصية',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyScreen())),
          ),
          _row(
            icon: PhosphorIcons.headset(),
            title: 'الدعم',
            subtitle: 'للزبون والمتجر والمندوب — بيانات معاينة',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SupportScreen())),
          ),
          _row(
            icon: PhosphorIcons.gear(),
            title: 'الإعدادات',
            subtitle: 'الحساب، المدينة، الإشعارات، الأمان والخصوصية',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => DemoListScreen(
                      title: 'الإعدادات',
                      intro: 'الحساب والمدينة والإشعارات والأمان — بيانات معاينة',
                      rows: [
                        (PhosphorIcons.bell(), 'إشعارات الطلبات', 'إشعار عند كل حالة طلب'),
                        (PhosphorIcons.bell(), 'إشعارات العروض', 'كوبونات وانخفاض أسعار'),
                        (PhosphorIcons.lock(), 'الأمان والخصوصية', 'حماية حسابك وبياناتك'),
                        (PhosphorIcons.mapPin(), 'مدينة التوصيل', 'طرابلس — بيانات معاينة'),
                      ],
                    ))),
          ),
        ],
      ),
      _roleSwitcher(context),
      _dangerZone(context),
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

  Widget _profileHeader(BuildContext context) {
    return Container(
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
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: PandaColors.darkSurface2,
            child: Icon(PhosphorIcons.pawPrint(PhosphorIconsStyle.fill),
                color: PandaColors.sky, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_name,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(PhosphorIcons.crown(PhosphorIconsStyle.fill),
                        size: 16, color: PandaColors.sky),
                    const SizedBox(width: 5),
                    Text('عضو VIP · $_city · بيانات معاينة',
                        style:
                            TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'تعديل الملف',
            // TODO(codex): edit profile (name/avatar/city).
            onPressed: () => editProfileSheet(context,
                name: _name == 'أهلاً بيك في PANDA' ? '' : _name,
                city: _city,
                onSave: (name, city) => setState(() {
                      _name = name;
                      _city = city;
                    })),
            icon: Icon(PhosphorIcons.user(), color: PandaColors.sky),
          ),
        ],
      ),
    );
  }

  Widget _statsRow(BuildContext context) {
    final stats = <(IconData, String, String)>[
      (PhosphorIcons.heart(PhosphorIconsStyle.fill), '0', 'المفضلة'),
      (PhosphorIcons.calendarCheck(), '3', 'السجل'),
      (PhosphorIcons.ticket(PhosphorIconsStyle.fill), '2', 'الكوبونات'),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            for (final (i, (icon, value, label)) in stats.indexed)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(PandaRadius.md),
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => switch (i) {
                                0 => ProductListScreen(
                                    title: 'المفضلة',
                                    note: 'منتجاتك المحفوظة — بيانات معاينة',
                                    products: DemoData.products.take(2).toList()),
                                1 => const OrdersScreen(),
                                _ => const CouponsScreen(),
                              })),
                  child: Column(
                  children: [
                    Icon(icon, color: PandaColors.deep),
                    const SizedBox(height: 4),
                    Text(value, style: priceStyle(size: 17)),
                    Text(label,
                        style: const TextStyle(
                            fontSize: 12, color: PandaColors.mutedText)),
                  ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _ordersGroup(BuildContext context) {
    final states = <(IconData, String, int)>[
      (PhosphorIcons.creditCard(), 'قيد الدفع', 1),
      (PhosphorIcons.package(), 'قيد التجهيز', 1),
      (PhosphorIcons.truck(), 'في الطريق', 1),
      (PhosphorIcons.checkCircle(), 'تم الاستلام', 1),
      (PhosphorIcons.star(), 'قيد التقييم', 1),
      (PhosphorIcons.arrowsLeftRight(), 'مسترجع', 0),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('طلبي',
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const OrdersScreen()),
                  ),
                  child: const Text('إدارة الطلب · تتبع'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.15,
              children: [
                for (final (icon, label, count) in states)
                  InkWell(
                    borderRadius: BorderRadius.circular(PandaRadius.md),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const OrdersScreen()),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Badge(
                          isLabelVisible: count > 0,
                          label: Text('$count'),
                          backgroundColor: PandaColors.badgeRed,
                          child: Icon(icon,
                              size: 28, color: PandaColors.deep),
                        ),
                        const SizedBox(height: 6),
                        Text(label,
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
              ],
            ),
            const Divider(height: 28),
            Row(
              children: [
                Expanded(
                  child: Text('آخر طلبية · #PND-4821',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                Text('315 د.ل', style: priceStyle(size: 17)),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'سماعة رأس لاسلكية عازلة للضوضاء Pro — وصل المندوب عند بابك. '
              'بيانات معاينة',
              style: TextStyle(color: PandaColors.mutedText),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const OrdersScreen()),
                    ),
                    child: const Text('تتبع الطلبية'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    // TODO(codex): invoice for this order.
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => const InvoiceScreen(
                                orderId: '#PND-4821',
                                store: 'متجر التقنية',
                                lines: [
                                  ('سماعة رأس لاسلكية Pro', 1, 300)
                                ]))),
                    child: const Text('الفاتورة'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            HoldToConfirmButton(
              label: 'إعادة الطلب بضغطة مطولة',
              icon: PhosphorIcons.arrowsLeftRight(),
              backgroundColor: PandaColors.surface,
              foregroundColor: PandaColors.ink,
              fillColor: PandaColors.softBlue,
              // TODO(codex): reorder into grouped cart.
              onConfirmed: () => addToCartSheet(
                  context, DemoData.products.first,
                  quantity: 1, color: 'أسود', total: 145),
            ),
          ],
        ),
      ),
    );
  }

  Widget _group(
    BuildContext context, {
    required String title,
    required List<Widget> rows,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            for (var i = 0; i < rows.length; i++) ...[
              rows[i],
              if (i < rows.length - 1) const Divider(height: 1),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: PandaColors.deep),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Icon(PhosphorIcons.caretLeft()),
      // TODO(codex): each row opens its real screen.
      onTap: onTap,
    );
  }

  Widget _priceDropAlert(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(PandaRadius.md),
      onTap: () => openProduct(context, DemoData.products.first),
      child: Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PandaColors.softBlue,
        borderRadius: BorderRadius.circular(PandaRadius.md),
        border: Border.all(color: PandaColors.sky),
      ),
      child: Row(
        children: [
          Icon(PhosphorIcons.bell(PhosphorIconsStyle.fill),
              color: PandaColors.deep),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'تنبيه انخفاض سعر منتج محفوظ · اليوم\n'
              'سماعة لاسلكية عازلة للضوضاء — الآن 215 د.ل بدل 260 د.ل. '
              'بيانات معاينة',
              style: TextStyle(fontSize: 12.5),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _roleSwitcher(BuildContext context) {
    final roles = <(IconData, String)>[
      (PhosphorIcons.user(), 'الزبون'),
      (PhosphorIcons.storefront(), 'المتجر'),
      (PhosphorIcons.motorcycle(), 'المندوب'),
      (PhosphorIcons.shieldCheck(), 'الإدارة'),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('تبديل مساحة العمل بين الأدوار',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('معاينة بس — الصلاحيات الحقيقية من الخلفية.',
                style:
                    TextStyle(fontSize: 12, color: PandaColors.mutedText)),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final slot = constraints.maxWidth / roles.length;
                return SizedBox(
                  height: 46,
                  child: Stack(
                    children: [
                      AnimatedPositionedDirectional(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        start: slot * _role,
                        top: 0,
                        bottom: 0,
                        width: slot,
                        child: Container(
                          decoration: BoxDecoration(
                            color: PandaColors.ink,
                            borderRadius:
                                BorderRadius.circular(PandaRadius.pill),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < roles.length; i++)
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                    PandaRadius.pill),
                                onTap: () {
                                  setState(() => _role = i);
                                  if (i > 0) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const RolesScreen()),
                                    );
                                  }
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Icon(roles[i].$1,
                                        size: 18,
                                        color: _role == i
                                            ? PandaColors.sky
                                            : PandaColors.mutedText),
                                    const SizedBox(width: 5),
                                    Text(roles[i].$2,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: _role == i
                                              ? FontWeight.w800
                                              : FontWeight.w500,
                                          color: _role == i
                                              ? Colors.white
                                              : PandaColors.mutedText,
                                        )),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _dangerZone(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        borderRadius: BorderRadius.circular(PandaRadius.lg),
        border: Border.all(color: PandaColors.badgeRed),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(PhosphorIcons.warning(PhosphorIconsStyle.fill),
                  color: PandaColors.badgeRed),
              const SizedBox(width: 8),
              Text('تسجيل الخروج وحذف الحساب',
                  style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 12),
          HoldToConfirmButton(
            label: 'تسجيل الخروج — اضغط مطولاً',
            icon: PhosphorIcons.lock(),
            backgroundColor: PandaColors.surface,
            foregroundColor: PandaColors.ink,
            fillColor: PandaColors.softBlue,
            // TODO(codex): Supabase Auth sign-out.
            onConfirmed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const OtpLoginScreen())),
          ),
          const SizedBox(height: 16),
          const Text('حذف الحساب',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: PandaColors.badgeRed)),
          const SizedBox(height: 4),
          const Text(
            'حذف حسابك نهائي: تفقد طلباتك ومفضلتك ونقاطك وكوبوناتك '
            'وعناوينك المحفوظة، وما تقدرش ترجعهم. السجلات المالية '
            'المطلوبة قانونياً تقعد مجهولة الهوية بلا اسمك.',
            style: TextStyle(fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          HoldToConfirmButton(
            label: 'حذف حسابي — اضغط مطولاً',
            icon: PhosphorIcons.warning(PhosphorIconsStyle.fill),
            backgroundColor: PandaColors.badgeRed,
            fillColor: const Color(0xFF8E1414),
            holdDuration: const Duration(milliseconds: 3000),
            onConfirmed: () => _deleteSheet(context),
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
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: const EdgeInsets.all(12),
          child: GlassSurface(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('متأكد من حذف حسابك؟',
                    style: Theme.of(sheetContext).textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text(
                  'هذا آخر تأكيد. اختر السبب، وبعدها اضغط مطولاً. '
                  'الحذف نهائي وما يتراجعش.',
                ),
                const SizedBox(height: 14),
                for (final option in const [
                  'ما عادش نحتاج التطبيق',
                  'قلق على خصوصيتي',
                  'عندي حساب ثاني',
                  'سبب ثاني',
                ])
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      reason == option
                          ? PhosphorIcons.checkCircle(
                              PhosphorIconsStyle.fill)
                          : PhosphorIcons.circle(),
                      color: PandaColors.deep,
                    ),
                    title: Text(option),
                    onTap: () => setSheetState(() => reason = option),
                  ),
                const SizedBox(height: 12),
                HoldToConfirmButton(
                  label: 'تأكيد حذف الحساب نهائياً',
                  icon: PhosphorIcons.warning(PhosphorIconsStyle.fill),
                  backgroundColor: PandaColors.badgeRed,
                  fillColor: const Color(0xFF8E1414),
                  holdDuration: const Duration(milliseconds: 3000),
                  // TODO(codex): delete account by anonymization,
                  // record reason, sign out. Demo: nothing executes.
                  onConfirmed: reason == null
                      ? null
                      : () {
                          Navigator.of(sheetContext).pop();
                          openSuccess(context, 'حذف الحساب',
                              'في النسخة الحقيقية ينحذف حسابك نهائياً هنا. '
                              'المعاينة ما حذفت شي.');
                        },
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: const Text('إلغاء'),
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
