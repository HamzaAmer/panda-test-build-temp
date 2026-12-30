import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'additions.dart';

/// Orders + tracking: normal-language status steps (receive → prepare →
/// store preparation & packaging → courier pickup from store → delivered),
/// estimated time, delivery confirmation code, rate after completion,
/// complaint entry. No internal vocabulary reaches the customer.
/// TODO(codex): orders + custody_events; live map only if courier
/// assignment/tracking decision allows promising it.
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
                onPressed: () => _rateSheet(context),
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
                    onPressed: () => _complaintSheet(context),
                    icon: Icon(PhosphorIcons.warning()),
                    label: const Text('عندي مشكلة'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {},
                    icon: Icon(PhosphorIcons.chatCircle()),
                    label: const Text('كلم الدعم'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _rateSheet(BuildContext context) {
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
              Text('قيّم تجربتك',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              const Text('تقييم منفصل للمنتج والمتجر والتوصيل.'),
              const SizedBox(height: 14),
              for (final label in ['المنتج', 'المتجر', 'التوصيل'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      SizedBox(width: 70, child: Text(label)),
                      ...List.generate(
                        5,
                        (i) => Icon(
                          PhosphorIcons.star(PhosphorIconsStyle.fill),
                          color: i < 4
                              ? PandaColors.amber
                              : PandaColors.border,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              HoldToConfirmButton(
                label: 'ابعت التقييم — اضغط مطولاً',
                icon: PhosphorIcons.star(PhosphorIconsStyle.fill),
                // TODO(codex): separate product/store/delivery ratings.
                onConfirmed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _complaintSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(12),
        child: GlassSurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('افتح شكوى',
                  style: Theme.of(sheetContext).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text(
                'احكيلنا شن صار، وارفع صورة لو تقدر. فريق PANDA يراجع '
                'ويرد عليك هنا، وحقك في الاسترجاع محفوظ لو ثبتت المشكلة.',
              ),
              const SizedBox(height: 14),
              const TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'شن المشكلة؟',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              HoldToConfirmButton(
                label: 'ابعت الشكوى — اضغط مطولاً',
                icon: PhosphorIcons.warning(),
                // TODO(codex): complaints + evidence + mediation.
                onConfirmed: () {
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('وصلت شكواك — بيانات معاينة')),
                  );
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
    );
  }
}
