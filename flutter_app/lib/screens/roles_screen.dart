import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'additions.dart';

/// Role dashboards preview: store (mixed human+AI team, approval queue),
/// courier (pickup from store, own pay only), admin (store management/approval,
/// complaints, ads). Internal money vocabulary stays out of customer and
/// courier surfaces; store income terms are store-only.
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
    return Scaffold(
      appBar: AppBar(title: const Text('تبديل أدوار للتجربة')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(
                  value: 0,
                  icon: Icon(PhosphorIcons.storefront()),
                  label: const Text('متجر'),
                ),
                ButtonSegment(
                  value: 1,
                  icon: Icon(PhosphorIcons.motorcycle()),
                  label: const Text('مندوب'),
                ),
                ButtonSegment(
                  value: 2,
                  icon: Icon(PhosphorIcons.shieldCheck()),
                  label: const Text('إدارة'),
                ),
              ],
              selected: {_role},
              onSelectionChanged: (s) => setState(() => _role = s.first),
            ),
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

  Widget _storeDashboard(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Row(
          children: [
            _metric('طلبات اليوم', '12'),
            _metric('بانتظار تأكيدك', '3'),
            _metric('تقييم المتجر', '4.8'),
          ],
        ),
        const SectionHeader(title: 'طابور اعتماد المالك'),
        Card(
          child: ListTile(
            leading: Icon(PhosphorIcons.robot(), color: PandaColors.deep),
            title: const Text('طلب مبدئي من المساعد الذكي'),
            subtitle: const Text(
                'السعر التقديري بانتظار تأكيدك قبل ما يصير طلب رسمي'),
            trailing: SizedBox(
              width: 150,
              child: HoldToConfirmButton(
                label: 'أكد السعر',
                height: 44,
                // TODO(codex): human price confirmation gate; creates
                // quote/payment request only after this approval.
                onConfirmed: () {},
              ),
            ),
          ),
        ),
        const SectionHeader(title: 'فريق المتجر — بشر ومساعدين'),
        _teamTile(
          icon: PhosphorIcons.userCircle(PhosphorIconsStyle.fill),
          name: 'أحمد — مبيعات',
          detail: 'مسؤول محادثات · 3 سنوات خدمة موثقة · تقييم 4.9',
          ai: false,
        ),
        _teamTile(
          icon: PhosphorIcons.robot(PhosphorIconsStyle.fill),
          name: 'مساعد المبيعات الذكي',
          detail: 'مفعّل منذ شهرين · يغطي غياب الموظف · ما يأكدش سعر',
          ai: true,
        ),
        _teamTile(
          icon: PhosphorIcons.userCircle(),
          name: 'سارة — طلبات ومخزون',
          detail: 'تنبيه نقص مخزون: سماعات قربت تخلص',
          ai: false,
        ),
        const StoreCrudSection(),
        const SectionHeader(title: 'إدارة المتجر'),
        _actionTile(PhosphorIcons.package(), 'منتجاتي والمخزون'),
        _actionTile(PhosphorIcons.clipboardText(), 'طلبات وعروض السوق العكسي'),
        _actionTile(PhosphorIcons.megaphone(), 'إعلاناتي'),
        _actionTile(PhosphorIcons.chartBar(), 'تقارير وفرص بيع'),
        _actionTile(PhosphorIcons.wallet(), 'محفظة المتجر والسحب'),
      ],
    );
  }

  Widget _adminDashboard(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Row(
          children: [
            _metric('متاجر بانتظار اعتماد', '5'),
            _metric('شكاوى مفتوحة', '2'),
            _metric('طلبات اليوم', '148'),
          ],
        ),
        const AdminApprovalSection(),
        const SectionHeader(title: 'إدارة المنصة'),
        _actionTile(PhosphorIcons.shieldCheck(), 'اعتماد وتوثيق المتاجر'),
        _actionTile(PhosphorIcons.storefront(), 'إدارة المتاجر وتوثيقها'),
        _actionTile(PhosphorIcons.warning(), 'شكاوى ووساطة'),
        _actionTile(PhosphorIcons.megaphone(), 'إعلانات البداية ومراجعتها'),
        _actionTile(PhosphorIcons.users(), 'اعتدال محتوى وعقوبات متدرجة'),
        _actionTile(PhosphorIcons.gear(), 'إعدادات المنصة'),
      ],
    );
  }

  Widget _metric(String label, String value) {
    return Expanded(
      child: Card(
        margin: const EdgeInsetsDirectional.only(end: 10),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Text(value, style: priceStyle(size: 22)),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _teamTile({
    required IconData icon,
    required String name,
    required String detail,
    required bool ai,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, size: 34, color: PandaColors.deep),
        title: Row(
          children: [
            Expanded(child: Text(name)),
            if (ai)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: PandaColors.ink,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                ),
                child: const Text('مساعد ذكي',
                    style: TextStyle(color: PandaColors.sky, fontSize: 10)),
              ),
          ],
        ),
        subtitle: Text(detail),
        trailing: IconButton(
          tooltip: 'إيقاف فوري',
          onPressed: () {},
          icon: Icon(PhosphorIcons.pauseCircle()),
        ),
      ),
    );
  }

  Widget _actionTile(IconData icon, String title) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: PandaColors.deep),
        title: Text(title),
        trailing: Icon(PhosphorIcons.caretLeft()),
        onTap: () {},
      ),
    );
  }
}
