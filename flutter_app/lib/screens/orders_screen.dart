import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import 'additions.dart';
import 'gaps.dart';

/// Orders + tracking: normal-language status steps (receive → prepare →
/// store preparation & packaging → courier pickup from store → delivered),
/// estimated time, delivery confirmation code, rate after completion,
/// complaint entry. No internal vocabulary reaches the customer.
/// TODO(codex): orders + custody_events; live map only if courier
/// assignment/tracking decision allows promising it.
Product get reorderProduct => DemoData.products.first;

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('طلباتي')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          const CustomerTrackingSection(),
          const SizedBox(height: 14),
          _orderCard(context),
          const SizedBox(height: 14),
          const CancelReturnSection(),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: Icon(PhosphorIcons.checkCircle(
                  PhosphorIconsStyle.fill),
                  color: PandaColors.success),
              title: const Text('طلب #P-1042 — تم التسليم'),
              subtitle: const Text('ساعة ذكية · ليبيا ستور'),
              trailing: TextButton(
                onPressed: () => ratingFormSheet(context, subject: 'طلب #P-1042'),
                child: const Text('قيّم'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderCard(BuildContext context) {
    const steps = [
      'استلمنا طلبك',
      'المتجر يجهز فيه',
      'جاهزة عند المتجر',
      'في الطريق إليك',
      'تم التسليم',
    ];
    const current = 2;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('طلب #P-1057',
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                const Chip(label: Text('قيد التجهيز عند المتجر')),
              ],
            ),
            const Text('سماعات لاسلكية · متجر التقنية — بيانات معاينة'),
            const SizedBox(height: 14),
            Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                color: PandaColors.softBlue,
                borderRadius: BorderRadius.circular(PandaRadius.md),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
                      size: 44, color: PandaColors.deep),
                  const SizedBox(height: 6),
                  const Text('الوقت المتوقع: اليوم قبل المغرب'),
                  const Text('طرابلس — بيانات معاينة',
                      style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < steps.length; i++)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Icon(
                        i <= current
                            ? PhosphorIcons.checkCircle(
                                PhosphorIconsStyle.fill)
                            : PhosphorIcons.circle(),
                        color: i <= current
                            ? PandaColors.deep
                            : PandaColors.border,
                      ),
                      if (i < steps.length - 1)
                        Container(
                          width: 2,
                          height: 26,
                          color: i < current
                              ? PandaColors.deep
                              : PandaColors.border,
                        ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      steps[i],
                      style: TextStyle(
                        fontWeight:
                            i == current ? FontWeight.w800 : FontWeight.w500,
                        color: i <= current
                            ? PandaColors.ink
                            : PandaColors.mutedText,
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(PhosphorIcons.shieldCheck(), color: PandaColors.deep),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'حماية طلب: لو وصلتك حاجة غلط أو فيها عيب، '
                    'افتح شكوى من هنا وحقك محفوظ.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => complaintFormSheet(context),
                    icon: Icon(PhosphorIcons.warning()),
                    label: const Text('عندي مشكلة'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => openChat(context, 'دعم PANDA'),
                    icon: Icon(PhosphorIcons.chatCircle()),
                    label: const Text('كلم الدعم'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => const InvoiceScreen(
                                orderId: '#P-1057',
                                store: 'متجر التقنية',
                                lines: [('سماعات لاسلكية', 1, 145)]))),
                    icon: Icon(PhosphorIcons.clipboardText()),
                    label: const Text('الفاتورة'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: HoldToConfirmButton(
                    label: 'إعادة الطلب — اضغط مطولاً',
                    height: 44,
                    onConfirmed: () => addToCartSheet(
                        context,
                        // demo product for reorder
                        reorderProduct,
                        quantity: 1,
                        color: 'أسود',
                        total: 145),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}
