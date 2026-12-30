import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import 'additions.dart';
import 'gaps.dart';

/// Cart + checkout — element-for-element match with the approved ATLAS
/// preview (`#v-cart` + `#v-checkout`): header + sub, free-shipping
/// progress card (trial-labelled), cart grouped by store (avatar
/// initial, verified seal, «موثّق» pill, thumb, variant line, price,
/// qty stepper), summary panel (subtotal, estimated delivery, expected
/// arrival, estimated total, per-store note), sky CTA + one-payment
/// note; checkout: back header, address chips + pin note, delivery
/// speed chips, per-store fees panel (fees/ETA before confirmation,
/// no-warehouse note), Libya payment grid (معاملات/سداد/إدفعلي/
/// موبي كاش/محفظة ATLAS) with trial note, payment-failure banner +
/// simulation switch, hold-to-confirm payment (1.8s, important only),
/// protection strip. Fees/ETA follow the preview formula exactly
/// (home 15+12, work +3/+3, fast +10/+10).
/// TODO(codex): cart/checkout against Supabase (one payment creates
/// one order per store, server-side fee/ETA, idempotency); NO real
/// payment until the provider is decided in writing + legal review,
/// signed webhook before marking paid. Demo data labelled.

const _g700 = Color(0xFF2B3642);
const _g500 = Color(0xFF5B6B7A);
const _g300 = Color(0xFFB9CBD8);
const _g150 = Color(0xFFDCE9F2);
const _g100 = Color(0xFFEAF2F8);
const _ok = Color(0xFF0E7A5F);
const _red = Color(0xFFE53935);

const _sh1 = [
  BoxShadow(color: Color(0x0D0C0E12), blurRadius: 2, offset: Offset(0, 1)),
  BoxShadow(color: Color(0x0F0A6C8F), blurRadius: 14, offset: Offset(0, 4)),
];

class _CartItem {
  const _CartItem({
    required this.store,
    required this.initial,
    required this.name,
    required this.variant,
    required this.price,
    required this.icon,
    required this.thumbColors,
    required this.thumbIconColor,
    required this.feeLabel,
    required this.baseFee,
  });

  final String store;
  final String initial;
  final String name;
  final String variant;
  final int price;
  final IconData icon;
  final List<Color> thumbColors;
  final Color thumbIconColor;
  final String feeLabel;
  final int baseFee;
}

final _previewItems = <_CartItem>[
  _CartItem(
    store: 'متجر النور للإلكترونيات',
    initial: 'ن',
    name: 'سماعات لاسلكية بعزل ضوضاء',
    variant: 'أسود · تغليف عادي',
    price: 349,
    icon: PhosphorIcons.headphones(PhosphorIconsStyle.duotone),
    thumbColors: const [PandaColors.softBlue, Colors.white],
    thumbIconColor: PandaColors.deep,
    feeLabel: 'توصيل متجر النور — يجهّز من مخزونه',
    baseFee: 15,
  ),
  _CartItem(
    store: 'دار الأناقة',
    initial: 'د',
    name: 'حقيبة جلد طبيعي',
    variant: 'بني · مقاس متوسط',
    price: 220,
    icon: PhosphorIcons.handbag(PhosphorIconsStyle.duotone),
    thumbColors: const [Color(0xFFFFE9E9), Colors.white],
    thumbIconColor: const Color(0xFFC62828),
    feeLabel: 'توصيل دار الأناقة — تجهّز من مخزونها',
    baseFee: 12,
  ),
];

Widget _trialTag(String label) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4D6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFD9A441), width: 1.5),
      ),
      child: Text(label,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              height: 1.5,
              color: Color(0xFF7A4A00))),
    );

Widget _note(String text, {double top = 10}) => Padding(
      padding: EdgeInsets.only(top: top),
      child: Text(text,
          style: const TextStyle(fontSize: 12.5, height: 1.75, color: _g500)),
    );

Widget _sumRow(String label, String value, {bool total = false}) => Container(
      padding: EdgeInsets.only(top: total ? 13 : 7, bottom: 7),
      margin: EdgeInsets.only(top: total ? 6 : 0),
      decoration: total
          ? const BoxDecoration(border: Border(top: BorderSide(color: _g100)))
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: total ? 16 : 14,
                    fontWeight: total ? FontWeight.w800 : FontWeight.w400,
                    color: total ? PandaColors.ink : _g700)),
          ),
          Text(value,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                  fontSize: total ? 19 : 14,
                  fontWeight: FontWeight.w900,
                  color: total ? PandaColors.ink : _g700)),
        ],
      ),
    );

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final List<int> _qty = [1, 1];

  int get _subtotal => [
        for (var i = 0; i < _previewItems.length; i++)
          _previewItems[i].price * _qty[i]
      ].fold(0, (a, b) => a + b);

  // Preview example: 569 subtotal, 31 to free shipping, 27 estimated
  // delivery, 596 estimated total. Threshold/fees are trial numbers.
  static const _freeThreshold = 600;
  static const _estimatedDelivery = 27;

  @override
  Widget build(BuildContext context) {
    final remaining = (_freeThreshold - _subtotal).clamp(0, 99999);
    var index = 0;
    Widget stagger(Widget child) =>
        StaggeredEntrance(index: index++, child: child);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      children: [
        stagger(const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('العربة',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            SizedBox(height: 2),
            Text('منتجاتك مجمعة حسب المتجر، والدفع واحد في النهاية.',
                style: TextStyle(fontSize: 13, height: 1.6, color: _g500)),
          ],
        )),
        const SizedBox(height: 12),
        stagger(Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: _sh1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(PhosphorIcons.truck(PhosphorIconsStyle.fill),
                      size: 19, color: _ok),
                  const SizedBox(width: 7),
                  const Flexible(
                    child: Text('قريب من التوصيل المجاني',
                        style: TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 7),
                  _trialTag('بيانات تجربة'),
                ],
              ),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'زيد منتجات بقيمة '),
                  TextSpan(
                      text: '$remaining د.ل',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const TextSpan(
                      text: ' ويصير توصيلك مجانياً في هذا المثال — الحد '
                          'والقيمة مش ثابتين قبل قرار صلاح والإدارة.'),
                ]),
                style:
                    const TextStyle(fontSize: 12.5, height: 1.65, color: _g500),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (_subtotal / _freeThreshold).clamp(0, 1),
                  minHeight: 8,
                  color: _ok,
                  backgroundColor: _g100,
                ),
              ),
            ],
          ),
        )),
        const SizedBox(height: 12),
        for (var i = 0; i < _previewItems.length; i++) ...[
          stagger(_cartGroup(i)),
          const SizedBox(height: 11),
        ],
        stagger(Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: _sh1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sumRow('المجموع', '$_subtotal د.ل'),
              _sumRow('التوصيل التقديري لعنوانك', '$_estimatedDelivery د.ل'),
              _sumRow('الوصول المتوقع', 'اليوم بين 6 و9 مساءً'),
              _sumRow(
                  'الإجمالي التقديري', '${_subtotal + _estimatedDelivery} د.ل',
                  total: true),
              _note('كل متجر يجهّز من مخزونه ويغلّف بنفسه، والتوصيل '
                  'ينحسب لكل متجر بروحه — الرقم النهائي ورسوم كل متجر '
                  'يبانوا في إتمام الطلب قبل ما تدفع، بلا مفاجآت.'),
            ],
          ),
        )),
        const SizedBox(height: 12),
        stagger(PandaTapButton(
          height: 48,
          label: 'إتمام الطلب والدفع',
          icon: PhosphorIcons.arrowLeft(),
          backgroundColor: PandaColors.deep,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CheckoutScreen(subtotal: _subtotal),
            ),
          ),
        )),
        stagger(_note('دفع واحد ينشئ طلبية لكل متجر، وفاتورتك توصلك منفصلة '
            'وواضحة لكل طلبية.')),
      ],
    );
  }

  Widget _cartGroup(int i) {
    final item = _previewItems[i];
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: _sh1,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 11),
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _g100))),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: PandaColors.softBlue,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(item.initial,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: PandaColors.deep)),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(item.store,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 6),
                Icon(PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
                    size: 17, color: _ok),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                  decoration: BoxDecoration(
                    color: PandaColors.softBlue,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text('موثّق',
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: PandaColors.deep)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 66,
                height: 66,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: item.thumbColors,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.icon, size: 32, color: item.thumbIconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name,
                        style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.5,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(item.variant,
                        style: const TextStyle(fontSize: 12, color: _g500)),
                    const SizedBox(height: 2),
                    Text('${item.price * _qty[i]} د.ل',
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: _g150, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _qtyButton(PhosphorIcons.minus(), 'نقص', () {
                      if (_qty[i] > 1) setState(() => _qty[i]--);
                    }),
                    SizedBox(
                      width: 24,
                      child: Text('${_qty[i]}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w900)),
                    ),
                    _qtyButton(PhosphorIcons.plus(), 'زيد',
                        () => setState(() => _qty[i]++)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qtyButton(IconData icon, String label, VoidCallback onTap) =>
      Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          child: SizedBox(width: 34, height: 34, child: Icon(icon, size: 16)),
        ),
      );
}

/// Checkout page (`#v-checkout` in the preview).
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.subtotal});

  final int subtotal;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _address = 0; // 0 home, 1 work
  bool _fast = false;
  String _method = 'معاملات';
  bool _payFailSim = false;
  bool _payFailed = false;

  int get _fee1 =>
      _previewItems[0].baseFee + (_address == 1 ? 3 : 0) + (_fast ? 10 : 0);
  int get _fee2 =>
      _previewItems[1].baseFee + (_address == 1 ? 3 : 0) + (_fast ? 10 : 0);
  String get _eta => _fast
      ? (_address == 1 ? 'خلال 3 ساعات تقريباً' : 'خلال ساعتين تقريباً')
      : (_address == 1 ? 'اليوم بين 7 و10 مساءً' : 'اليوم بين 6 و9 مساءً');
  int get _total => widget.subtotal + _fee1 + _fee2;

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _placeOrder() {
    if (_payFailSim) {
      setState(() => _payFailed = true);
      _toast('فشل الدفع بـ$_method (محاكاة) — ما انخصمش مبلغ وطلبك '
          'ما تأكدش. عربتك محفوظة، جرّب وسيلة ثانية.');
      return;
    }
    setState(() => _payFailed = false);
    _toast('تأكد طلبك ودفعك بـ$_method (معاينة) — المتجر يجهّز من '
        'مخزونه ونبحثوا عن أقرب مندوب متاح، ويوصلك إشعار عند كل خطوة.');
    openSuccess(
      context,
      'تم استلام طلبك',
      'دفعت بـ$_method داخل التطبيق. دفعة وحدة وطلبية منفصلة لكل '
          'متجر يجهزها ويغلفها عنده، والمندوب يستلمها من المتجر طول.',
      actionLabel: 'شوف الفاتورة',
      onAction: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => InvoiceScreen(
            orderId: '#A-1042',
            store: 'متاجر العربة',
            lines: [
              for (final item in _previewItems)
                (item.name, 1, item.price.toDouble())
            ],
            delivery: (_fee1 + _fee2).toDouble(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var index = 0;
    Widget stagger(Widget child) =>
        StaggeredEntrance(index: index++, child: child);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          children: [
            stagger(Row(
              children: [
                Semantics(
                  button: true,
                  label: 'رجوع',
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: _sh1,
                      ),
                      child: Icon(PhosphorIcons.arrowRight(), size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text('إتمام الطلب',
                    style:
                        TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
              ],
            )),
            const SizedBox(height: 12),
            stagger(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('عنوان التوصيل',
                    style:
                        TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chip(PhosphorIcons.house(), 'البيت — حي الأندلس، طرابلس',
                        _address == 0, () => setState(() => _address = 0)),
                    _chip(PhosphorIcons.briefcase(), 'العمل — شارع الجمهورية',
                        _address == 1, () => setState(() => _address = 1)),
                    _chip(
                        PhosphorIcons.mapPin(),
                        'حدّد عنوانك على الخريطة',
                        false,
                        () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                  builder: (_) => const AddressPinScreen()),
                            )),
                  ],
                ),
                _note('الدبوس على حي الأندلس، طرابلس — المندوب يشوف '
                    'المنطقة بس قبل الاستلام، والعنوان الدقيق بعد ما '
                    'يستلم الطرد.'),
              ],
            )),
            const SizedBox(height: 16),
            stagger(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Flexible(
                      child: Text('التوصيل — الرسوم والوقت قبل التأكيد',
                          style: TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 7),
                    _trialTag('أرقام تجربة'),
                  ],
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chip(PhosphorIcons.truck(), 'عادي — اليوم 6–9 مساءً',
                        !_fast, () => setState(() => _fast = false)),
                    _chip(PhosphorIcons.lightning(), 'سريع — خلال ساعتين',
                        _fast, () => setState(() => _fast = true)),
                  ],
                ),
              ],
            )),
            const SizedBox(height: 12),
            stagger(Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: _sh1,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sumRow('المنتجات (متجران)', '${widget.subtotal} د.ل'),
                  _sumRow(_previewItems[0].feeLabel, '$_fee1 د.ل'),
                  _sumRow(_previewItems[1].feeLabel, '$_fee2 د.ل'),
                  _sumRow('الوصول المتوقع', _eta),
                  _sumRow('الإجمالي للدفع الآن', '$_total د.ل', total: true),
                  _note('المنصة بلا مخازن: كل متجر مسؤول على مخزونه '
                      'وتغليفه، والمندوب يستلم منه ويوصّل ليك طول. '
                      'الرسوم والوقت هذوما قبل التأكيد، وما يزيد عليك '
                      'شي بعد الدفع.'),
                ],
              ),
            )),
            const SizedBox(height: 16),
            stagger(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Flexible(
                      child: Text('طريقة الدفع داخل التطبيق',
                          style: TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 7),
                    _trialTag('بيانات تجربة'),
                  ],
                ),
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9E8),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: const Color(0xFFD9A441), width: 1.5),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                          PhosphorIcons.warningCircle(
                              PhosphorIconsStyle.duotone),
                          size: 21,
                          color: const Color(0xFF5C3D00)),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(
                                text: 'وسائل الدفع المعروضة للتجربة '
                                    'والتصميم بس. ',
                                style: TextStyle(fontWeight: FontWeight.w800)),
                            TextSpan(
                                text: 'أسماؤها وربطها مش ثابتين قبل قرار '
                                    'صلاح واختيار مزود الدفع والمراجعة '
                                    'القانونية.'),
                          ]),
                          style: TextStyle(
                              fontSize: 13.5,
                              height: 1.8,
                              color: Color(0xFF5C3D00)),
                        ),
                      ),
                    ],
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final w = (constraints.maxWidth - 9) / 2;
                    return Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        _payOption(w, 'معاملات', 'بطاقة معاملات',
                            'بطاقات المصارف الليبية',
                            icon: PhosphorIcons.creditCard(
                                PhosphorIconsStyle.duotone)),
                        _payOption(w, 'سداد', 'سداد', 'محفظة المدار',
                            icon: PhosphorIcons.deviceMobile(
                                PhosphorIconsStyle.duotone)),
                        _payOption(w, 'إدفعلي', 'إدفعلي', 'محفظة ليبيانا',
                            icon: PhosphorIcons.wallet(
                                PhosphorIconsStyle.duotone)),
                        _payOption(
                            w, 'موبي كاش', 'موبي كاش', 'المصرف التجاري الوطني',
                            icon: PhosphorIcons.coins(
                                PhosphorIconsStyle.duotone)),
                        _payOption(w, 'محفظة ATLAS', 'محفظة ATLAS',
                            'رصيدك 125 د.ل + الباقي بوسيلة ثانية',
                            walletImage: true),
                      ],
                    );
                  },
                ),
                _note('الدفع داخل التطبيق بس. فاتورتك توصلك منفصلة '
                    'وواضحة لكل طلبية، والوسيلة النهائية تثبت بعد '
                    'اختيار المزود.'),
              ],
            )),
            if (_payFailed) ...[
              const SizedBox(height: 14),
              stagger(Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3F3),
                  borderRadius: BorderRadius.circular(22),
                  border:
                      Border.all(color: const Color(0x66E53935), width: 1.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: _sh1,
                      ),
                      child: Icon(
                          PhosphorIcons.warningCircle(
                              PhosphorIconsStyle.duotone),
                          size: 24,
                          color: _red),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('فشل الدفع بـ$_method — طلبك ما تأكدش',
                              style: const TextStyle(
                                  fontSize: 15.5,
                                  height: 1.55,
                                  fontWeight: FontWeight.w900,
                                  color: _red)),
                          const SizedBox(height: 3),
                          const Text(
                            'المصرف رفض العملية. ما انخصمش منك أي مبلغ، '
                            'ولو صار خصم بالغلط يرجع تلقائياً لحسابك. '
                            'عربتك محفوظة زي ما هي — جرّب وسيلة دفع '
                            'ثانية أو عاود المحاولة.',
                            style: TextStyle(
                                fontSize: 12.5, height: 1.75, color: _g700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
            ],
            const SizedBox(height: 12),
            stagger(Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: const Color(0x99FFFFFF),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _g300, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(PhosphorIcons.eye(PhosphorIconsStyle.fill),
                          size: 15, color: PandaColors.deep),
                      const SizedBox(width: 6),
                      const Text('محاكاة للمعاينة بس',
                          style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: PandaColors.deep)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'فعّل فشل الدفع واضغط «ادفع وأكّد الطلب» مطولاً باش '
                    'تشوف حالة الفشل، وبعدها طفّيه وعاود باش ينجح.',
                    style:
                        TextStyle(fontSize: 12.5, height: 1.75, color: _g700),
                  ),
                  const SizedBox(height: 11),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _sh1,
                    ),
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
                          child: Icon(
                              PhosphorIcons.creditCard(
                                  PhosphorIconsStyle.duotone),
                              size: 22,
                              color: PandaColors.deep),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('حاكي فشل الدفع',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800)),
                              Text(
                                _payFailSim
                                    ? 'الدفع الجاي بيفشل — جرّب تأكيد الطلب'
                                    : 'الدفع بينجح عادي توا',
                                style: const TextStyle(
                                    fontSize: 12.5, height: 1.6, color: _g500),
                              ),
                            ],
                          ),
                        ),
                        _switch(),
                      ],
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 12),
            stagger(HoldToConfirmButton(
              height: 48,
              label: 'ادفع وأكّد الطلب',
              icon: PhosphorIcons.lockKey(),
              backgroundColor: PandaColors.deep,
              fillColor: PandaColors.ink,
              onConfirmed: _placeOrder,
            )),
            const SizedBox(height: 16),
            stagger(Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: PandaColors.softBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone),
                      size: 24, color: PandaColors.deep),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Text(
                      'الدفع والكلام داخل التطبيق بس — وبكذا حماية '
                      'طلبك وحقك في الاسترجاع محفوظين.',
                      style:
                          TextStyle(fontSize: 12.5, height: 1.75, color: _g700),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label, bool on, VoidCallback onTap) =>
      Semantics(
        button: true,
        selected: on,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
            decoration: BoxDecoration(
              color: on ? PandaColors.ink : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: on ? null : Border.all(color: _g150),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: on ? Colors.white : _g700),
                const SizedBox(width: 6),
                Text(label,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: on ? Colors.white : _g700)),
              ],
            ),
          ),
        ),
      );

  Widget _payOption(double width, String value, String title, String sub,
      {IconData? icon, bool walletImage = false}) {
    final on = _method == value;
    return Semantics(
      button: true,
      selected: on,
      label: title,
      child: GestureDetector(
        onTap: () => setState(() => _method = value),
        child: Container(
          width: width,
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: on ? PandaColors.softBlue : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: on ? PandaColors.deep : _g150, width: on ? 2 : 1.5),
          ),
          child: Row(
            children: [
              if (walletImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/images/atlas-app-icon-bag.png',
                    width: 26,
                    height: 26,
                    fit: BoxFit.cover,
                    errorBuilder: (a, b, c) => Icon(
                        PhosphorIcons.wallet(PhosphorIconsStyle.duotone),
                        size: 22,
                        color: PandaColors.deep),
                  ),
                )
              else
                Icon(icon, size: 22, color: PandaColors.deep),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(sub,
                        style: const TextStyle(
                            fontSize: 11,
                            height: 1.5,
                            fontWeight: FontWeight.w600,
                            color: _g500)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _switch() => Semantics(
        button: true,
        toggled: _payFailSim,
        label: 'محاكاة فشل الدفع',
        child: GestureDetector(
          onTap: () => setState(() {
            _payFailSim = !_payFailSim;
            if (!_payFailSim) _payFailed = false;
            _toast(_payFailSim
                ? 'محاكاة فشل الدفع مفعّلة — اضغط «ادفع وأكّد الطلب» مطولاً.'
                : 'محاكاة فشل الدفع وقفت — الدفع بينجح.');
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 52,
            height: 32,
            padding: const EdgeInsets.all(3),
            alignment: _payFailSim
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            decoration: BoxDecoration(
              color: _payFailSim ? PandaColors.deep : _g150,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: _sh1,
              ),
            ),
          ),
        ),
      );
}
