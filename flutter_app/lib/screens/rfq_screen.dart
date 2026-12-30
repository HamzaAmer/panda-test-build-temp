import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';

/// Reverse market (RFQ): customer posts a need, verified stores send
/// offers, customer compares price / duration / rating / verification.
/// TODO(codex): rfq_requests / rfq_targets / rfq_offers; chosen offer
/// converts to quotes → payment_requests (db plan).
class RfqScreen extends StatelessWidget {
  const RfqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('السوق العكسي')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('شن تحتاج؟',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  const TextField(
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'مثال: نبي 50 لوحة ألمنيوم 30×40 بشعار محلي...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: Icon(PhosphorIcons.camera()),
                        label: const Text('صورة'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: Icon(PhosphorIcons.mapPin()),
                        label: const Text('المدينة'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: Icon(PhosphorIcons.calendarCheck()),
                        label: const Text('المهلة'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  HoldToConfirmButton(
                    label: 'ابعت للمتاجر الموثّقة — اضغط مطولاً',
                    icon: PhosphorIcons.paperPlaneRight(),
                    // TODO(codex): rfq_requests + matching + spam limits.
                    onConfirmed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('انبعت طلبك للمتاجر — بيانات معاينة')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SectionHeader(title: 'عروض وصلاتك'),
          _offerCard(context, 'متجر التقنية', 420, '3 أيام', 4.8, true),
          _offerCard(context, 'ليبيا ستور', 455, 'يومين', 4.7, true),
          _offerCard(context, 'بيت النور', 399, '5 أيام', 0, false),
        ],
      ),
    );
  }

  Widget _offerCard(
    BuildContext context,
    String store,
    double price,
    String duration,
    double rating,
    bool rated,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(store,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16)),
                ),
                const VerifiedBadge(compact: true),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              rated
                  ? 'تقييم $rating · التجهيز $duration'
                  : 'متجر جديد · التجهيز $duration',
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text('${price.toStringAsFixed(0)} د.ل',
                    style: priceStyle(size: 22)),
                const Spacer(),
                OutlinedButton(
                  onPressed: () {},
                  child: const Text('فاوض'),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 150,
                  child: HoldToConfirmButton(
                    label: 'اختر العرض',
                    height: 44,
                    // TODO(codex): chosen offer -> quotes -> payment_requests.
                    onConfirmed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('اخترت العرض — بيانات معاينة')),
                      );
                    },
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
