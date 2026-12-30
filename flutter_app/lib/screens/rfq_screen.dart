import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import 'messages_screen.dart';

/// Reverse market (RFQ) — 100% element match with the approved ATLAS
/// preview: publish form, published-request panel, previous requests,
/// then offers comparison (4 verified stores) with hold-to-choose.
/// TODO(codex): rfq_requests / rfq_targets / rfq_offers; chosen offer
/// converts to quotes → payment_requests (db plan). Demo data labelled.
class RfqScreen extends StatefulWidget {
  const RfqScreen({super.key});
  @override
  State<RfqScreen> createState() => _RfqScreenState();
}

class _Offer {
  const _Offer(this.store, this.initial, this.price, this.duration,
      this.rating, this.tags);
  final String store;
  final String initial;
  final String price;
  final String duration;
  final String rating;
  final List<String> tags;
}

const _offers = [
  _Offer('ورشة النجار العصري', 'و', '540 د.ل', 'يجهز خلال 6 أيام', '4.9',
      ['الأرخص', 'موثّق', 'تسليم في الوقت 98%', 'عينة قبل التنفيذ']),
  _Offer('دار الأثاث الليبي', 'د', '585 د.ل', 'يجهز خلال 4 أيام', '4.7',
      ['موثّق', 'ضمان سنة']),
  _Offer('متجر البيت الحديث', 'ب', '620 د.ل', 'يجهز خلال 3 أيام', '4.6',
      ['الأسرع', 'موثّق', 'شحن سريع']),
  _Offer('ورشة الأخوة للأثاث', 'أ', '655 د.ل', 'يجهز خلال 5 أيام', '4.5',
      ['موثّق', 'خشب طبيعي', 'تركيب عندك']),
];

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Widget _head(BuildContext context, String title, String sub) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Material(
        color: Colors.white,
        shape: const CircleBorder(
            side: BorderSide(color: PandaColors.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Navigator.of(context).maybePop(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(PhosphorIcons.arrowRight(), size: 20),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 21, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(sub,
                style: const TextStyle(
                    fontSize: 12.5,
                    color: PandaColors.grey500,
                    height: 1.6)),
          ],
        ),
      ),
    ],
  );
}

InputDecoration _dec({String? hint}) => InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PandaRadius.md),
        borderSide: const BorderSide(color: PandaColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PandaRadius.md),
        borderSide: const BorderSide(color: PandaColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PandaRadius.md),
        borderSide: const BorderSide(color: PandaColors.deep, width: 1.5),
      ),
    );

Widget _field(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        child,
      ],
    );

class _RfqScreenState extends State<RfqScreen> {
  final _what = TextEditingController(text: 'طاولة مكتب مخصصة');
  final _spec = TextEditingController(
      text: 'طول 140 سم، أدراج جانبية، لون جوزي. صورة مرفقة للشكل المطلوب.');
  final _qty = TextEditingController(text: '1');
  final _budget = TextEditingController();
  String _city = 'طرابلس';
  String _deadline = 'يومان';

  @override
  void dispose() {
    _what.dispose();
    _spec.dispose();
    _qty.dispose();
    _budget.dispose();
    super.dispose();
  }

  void _openOffers() => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const _RfqOffersScreen()));

  @override
  Widget build(BuildContext context) {
    var i = 0;
    Widget stagger(Widget child) =>
        StaggeredEntrance(index: i++, child: child);
    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
          children: [
            stagger(_head(context, 'السوق العكسي',
                'ما لقيتش اللي تدوّر عليه؟ انشر حاجتك والمتاجر الموثقة ترد عليك بعروض تقارن بينها.')),
            const SizedBox(height: 16),
            stagger(_field(
                'شنو تحتاج؟',
                TextField(controller: _what, decoration: _dec()))),
            const SizedBox(height: 12),
            stagger(_field(
                'المواصفات',
                TextField(
                    controller: _spec, maxLines: 3, decoration: _dec()))),
            const SizedBox(height: 12),
            stagger(Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    child: _field(
                        'الكمية',
                        TextField(
                            controller: _qty,
                            keyboardType: TextInputType.number,
                            decoration: _dec()))),
                const SizedBox(width: 11),
                Expanded(
                    child: _field(
                        'المدينة',
                        DropdownButtonFormField<String>(
                          initialValue: _city,
                          decoration: _dec(),
                          items: [
                            for (final c in ['طرابلس', 'بنغازي', 'مصراتة'])
                              DropdownMenuItem(value: c, child: Text(c)),
                          ],
                          onChanged: (v) =>
                              setState(() => _city = v ?? _city),
                        ))),
              ],
            )),
            const SizedBox(height: 12),
            stagger(Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    child: _field(
                        'ميزانيتك التقريبية (د.ل)',
                        TextField(
                            controller: _budget,
                            keyboardType: TextInputType.number,
                            decoration: _dec(hint: 'مثال: 600')))),
                const SizedBox(width: 11),
                Expanded(
                    child: _field(
                        'مهلة الرد',
                        DropdownButtonFormField<String>(
                          initialValue: _deadline,
                          decoration: _dec(),
                          items: [
                            for (final d in ['يومان', 'أسبوع'])
                              DropdownMenuItem(value: d, child: Text(d)),
                          ],
                          onChanged: (v) =>
                              setState(() => _deadline = v ?? _deadline),
                        ))),
              ],
            )),
            const SizedBox(height: 14),
            stagger(PandaTapButton(
              label: 'ارفق صورة للشكل المطلوب',
              icon: PhosphorIcons.image(),
              backgroundColor: Colors.white,
              foregroundColor: PandaColors.ink,
              onPressed: () => _toast(
                  context, 'معاينة: هنا ترفق صورة للشكل المطلوب.'),
            )),
            const SizedBox(height: 10),
            stagger(PandaTapButton(
              label: 'انشر الطلب للمتاجر',
              icon: PhosphorIcons.paperPlaneTilt(),
              backgroundColor: PandaColors.sky,
              foregroundColor: PandaColors.ink,
              // TODO(codex): rfq_requests + matching + spam limits.
              onPressed: () => _toast(context,
                  'اننشر طلبك للمتاجر الموثقة (معاينة) — العروض توصلك في الرسائل والإشعارات.'),
            )),
            const SizedBox(height: 16),
            stagger(Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(PandaRadius.lg),
                border: Border.all(color: PandaColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(
                        PhosphorIcons.handshake(
                            PhosphorIconsStyle.duotone),
                        size: 20,
                        color: PandaColors.deep),
                    const SizedBox(width: 7),
                    const Expanded(
                      child: Text('طلبك المنشور توا: طاولة مكتب مخصصة',
                          style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800)),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  const Text.rich(
                    TextSpan(children: [
                      TextSpan(text: 'وصلتك '),
                      TextSpan(
                          text: '4 عروض',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      TextSpan(
                          text:
                              ' من متاجر موثقة · مهلة الرد باقيلها يوم · ما فيش دفع لين تختار عرض ويتحول لعرض سعر رسمي.'),
                    ]),
                    style: TextStyle(
                        fontSize: 12.5,
                        color: PandaColors.grey500,
                        height: 1.65),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: const LinearProgressIndicator(
                      value: 0.72,
                      minHeight: 7,
                      backgroundColor: PandaColors.grey100,
                      valueColor:
                          AlwaysStoppedAnimation(PandaColors.sky),
                    ),
                  ),
                  const SizedBox(height: 12),
                  PandaTapButton(
                    label: 'قارن العروض واختر',
                    backgroundColor: PandaColors.sky,
                    foregroundColor: PandaColors.ink,
                    onPressed: _openOffers,
                  ),
                ],
              ),
            )),
            const SizedBox(height: 20),
            stagger(Row(children: [
              Icon(
                  PhosphorIcons.clockCounterClockwise(
                      PhosphorIconsStyle.duotone),
                  size: 20,
                  color: PandaColors.deep),
              const SizedBox(width: 7),
              const Text('طلباتك السابقة',
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
            ])),
            const SizedBox(height: 10),
            stagger(Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(PandaRadius.lg),
              child: InkWell(
                borderRadius: BorderRadius.circular(PandaRadius.lg),
                onTap: _openOffers,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(PandaRadius.lg),
                    border: Border.all(color: PandaColors.border),
                  ),
                  child: Row(children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: PandaColors.softBlue,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                          PhosphorIcons.armchair(
                              PhosphorIconsStyle.duotone),
                          size: 23,
                          color: PandaColors.deep),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('طاولة مكتب مخصصة',
                              style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800)),
                          SizedBox(height: 2),
                          Text('وصلتك 4 عروض · آخر رد قبل ساعة',
                              style: TextStyle(
                                  fontSize: 12.5,
                                  color: PandaColors.grey500)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: PandaColors.softBlue,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text('قارن',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: PandaColors.deep)),
                    ),
                  ]),
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }
}

class _RfqOffersScreen extends StatelessWidget {
  const _RfqOffersScreen();

  @override
  Widget build(BuildContext context) {
    var i = 0;
    Widget stagger(Widget child) =>
        StaggeredEntrance(index: i++, child: child);
    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
          children: [
            stagger(_head(context, 'عروض المتاجر',
                'قارن السعر والمدة والتقييم والتوثيق، واختر اللي يناسبك. اختيارك يتحول لعرض سعر رسمي ثم طلب دفع داخل التطبيق.')),
            const SizedBox(height: 16),
            for (final offer in _offers) ...[
              stagger(_offerCard(context, offer)),
              const SizedBox(height: 12),
            ],
            stagger(PandaTapButton(
              label: 'احفظ العروض ونبّهني بالجديد',
              icon: PhosphorIcons.bell(),
              backgroundColor: Colors.white,
              foregroundColor: PandaColors.ink,
              onPressed: () => _toast(context,
                  'تمام، بنحفظ العروض وننبهك بأي عرض جديد (معاينة).'),
            )),
          ],
        ),
      ),
    );
  }

  Widget _offerCard(BuildContext context, _Offer offer) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(PandaRadius.lg),
        border: Border.all(color: PandaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: PandaColors.softBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(offer.initial,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: PandaColors.deep)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Flexible(
                        child: Text(offer.store,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                          PhosphorIcons.sealCheck(
                              PhosphorIconsStyle.fill),
                          size: 17,
                          color: PandaColors.deep),
                    ]),
                    const SizedBox(height: 2),
                    Text('تقييم ${offer.rating} · ${offer.duration}',
                        style: const TextStyle(
                            fontSize: 12.5,
                            color: PandaColors.grey500)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(offer.price,
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800)),
                  const Text('شامل التجهيز',
                      style: TextStyle(
                          fontSize: 11, color: PandaColors.grey500)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final tag in offer.tags)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: PandaColors.softBlue,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(tag,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: PandaColors.deep)),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: HoldToConfirmButton(
                  label: 'اختر هذا العرض',
                  height: 46,
                  backgroundColor: PandaColors.sky,
                  foregroundColor: PandaColors.ink,
                  // TODO(codex): chosen offer -> quotes -> payment_requests.
                  onConfirmed: () {
                    _toast(context,
                        'اخترت عرض ${offer.store} (معاينة) — بيتحول لعرض سعر رسمي ثم طلب دفع داخل التطبيق.');
                    Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => ChatScreen(store: offer.store)));
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: PandaTapButton(
                  label: 'كلّم المتجر',
                  height: 46,
                  backgroundColor: Colors.white,
                  foregroundColor: PandaColors.ink,
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => ChatScreen(store: offer.store))),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
