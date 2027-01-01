import 'package:flutter/material.dart';
import '../l10n.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import 'additions.dart';
import 'gaps.dart';

/// Cart + checkout — element-for-element match with the approved ATLAS
/// preview (`#v-cart` + `#v-checkout`): header + sub, grouped-delivery
/// card (one fee 15 instead of 15+12, saved 12), cart grouped by store (avatar
/// initial, verified seal, «موثّق» pill, thumb, variant line, price,
/// qty stepper), summary panel (products 569, one grouped fee 15, arrival tomorrow
/// 5-8, COD total 584, no-warehouse note), CTA + code 4821 note;
/// checkout: back header, address chips + pin note, three delivery
/// options (grouped 15 tomorrow 5-8 / same-day 25 today 6-9 / two
/// shipments 27 = 15+12), fees panel before confirmation, COD default
/// + electronic payment, payment-failure banner, hold-to-confirm
/// (important only), protection strip.
/// TODO(codex): cart/checkout against Supabase (one payment creates
/// one order per store, server-side fee/ETA, idempotency); NO real
/// payment until the provider is decided in writing + legal review,
/// signed webhook before marking paid. Demo data labelled.

const _g700 = Color(0xFF2B3642);
const _g500 = Color(0xFF4E5F6D);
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
    feeLabel: 'توصيل متجر النور',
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
    feeLabel: 'توصيل دار الأناقة',
    baseFee: 12,
  ),
];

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
  int _delivery = 0;

  int get _subtotal => [
        for (var i = 0; i < _previewItems.length; i++)
          _previewItems[i].price * _qty[i]
      ].fold(0, (a, b) => a + b);

  // Preview grouped delivery: ONE fee 15 for both stores (instead of
  // 15+12=27, saved 12); 569 products + 15 = 584 COD total.
  static const _groupedFee = 15;

  @override
  Widget build(BuildContext context) {
    var index = 0;
    Widget stagger(Widget child) =>
        StaggeredEntrance(index: index++, child: child);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      children: [
        stagger(Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('العربة'),
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            SizedBox(height: 2),
            Text(
                'منتجاتك من متجرين، وتوصيلها يبان من هنا قبل التأكيد — بلا مفاجآت.',
                style: TextStyle(fontSize: 13, height: 1.6, color: _g500)),
          ],
        )),
        const SizedBox(height: 12),
        stagger(Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: PandaColors.softBlue,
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
                  Flexible(
                    child: Text(tr('توصيل مجمّع'),
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w800)),
                  ),
                  const Spacer(),
                  const Text('15 د.ل',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'منتجاتك من متجرين توصل مع بعض بكرة بين 5 و8، برسوم توصيل واحدة. السماعات من متجر النور والحقيبة من دار الأناقة في مشوار واحد: رسوم 15 د.ل بدل 15 + 12، ووفّرت 12 د.ل.',
                style: TextStyle(fontSize: 12.5, height: 1.65, color: _g500),
              ),
              const SizedBox(height: 6),
              const Text('متجر النور · دار الأناقة · بيتك · بكرة 5–8',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: PandaColors.deep)),
            ],
          ),
        )),
        const SizedBox(height: 12),
        stagger(Column(children: [
          _shipOption(
              0,
              PhosphorIcons.truck(PhosphorIconsStyle.fill),
              'توصيل مجمّع — مشوار واحد',
              'مؤهل للتجميع',
              'السماعات والحقيبة مع بعض بكرة بين 5 و8 مساءً، برسوم توصيل واحدة.',
              '15 د.ل',
              'بدل 27 · وفّرت 12'),
          const SizedBox(height: 10),
          _shipOption(
              1,
              PhosphorIcons.lightning(PhosphorIconsStyle.fill),
              'مستعجل؟ اليوم نفسه',
              'متوفر توا',
              'نفس المشوار المجمّع، لكن اليوم بين 6 و9 مساءً لما يتوفر.',
              '25 د.ل',
              'رسوم واحدة'),
          const SizedBox(height: 10),
          _shipOption(
              2,
              PhosphorIcons.package(PhosphorIconsStyle.duotone),
              'شحنتين منفصلتين',
              '',
              'لو ما تأهلش التجميع: النور اليوم 6–9 بـ15 د.ل، ودار الأناقة بكرة 5–8 بـ12 د.ل.',
              '27 د.ل',
              '15 + 12'),
        ])),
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
              _sumRow('المنتجات (متجران)', '$_subtotal د.ل'),
              _sumRow('توصيل مجمّع — مشوار واحد', '$_groupedFee د.ل'),
              _sumRow(tr('الوصول المتوقع'), 'بكرة بين 5 و8 مساءً'),
              _sumRow('الإجمالي — كاش عند الاستلام',
                  '${_subtotal + _groupedFee} د.ل',
                  total: true),
              _note(
                  'كل متجر يجهّز من مخزونه ويغلّف بنفسه، والمندوب يستلم من الاثنين في جولة وحدة ويوصّل ليك طول. المبلغ اللي بتدفعه للمندوب عند الاستلام هو الإجمالي هذا، ونفسه يظهر عنده في تطبيقه.'),
            ],
          ),
        )),
        const SizedBox(height: 12),
        stagger(PandaTapButton(
          height: 48,
          label: tr('إتمام الطلب'),
          icon: forwardArrowIcon(),
          backgroundColor: PandaColors.deep,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CheckoutScreen(subtotal: _subtotal),
            ),
          ),
        )),
        stagger(_note(
            'طلب واحد بمشوار واحد وفاتورة واضحة — ورمز التسليم 4821 يظهر ليك في التتبع بعد التأكيد.')),
      ],
    );
  }

  Widget _shipOption(int value, IconData icon, String title, String pill,
      String sub, String price, String priceSub) {
    final on = _delivery == value;
    return Semantics(
      button: true,
      selected: on,
      label: title,
      child: GestureDetector(
        onTap: () => setState(() => _delivery = value),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: on ? PandaColors.softBlue : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: on ? PandaColors.deep : _g150, width: on ? 2 : 1.5),
          ),
          child: Row(children: [
            Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                    color: PandaColors.softBlue,
                    borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, size: 23, color: PandaColors.deep)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Wrap(spacing: 6, children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w800)),
                    if (pill.isNotEmpty)
                      Text(pill,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: PandaColors.deep)),
                  ]),
                  Text(sub,
                      style: const TextStyle(
                          fontSize: 12, height: 1.6, color: _g500)),
                ])),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(price,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w900)),
              Text(priceSub,
                  style: const TextStyle(fontSize: 11, color: _g500)),
            ]),
            const SizedBox(width: 8),
            Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                    color: on ? PandaColors.deep : Colors.transparent,
                    shape: BoxShape.circle),
                child: on
                    ? Icon(PhosphorIcons.check(PhosphorIconsStyle.bold),
                        size: 13, color: Colors.white)
                    : null),
          ]),
        ),
      ),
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
  // 0 grouped one trip (15, tomorrow 5-8), 1 same-day grouped (25,
  // today 6-9), 2 two separate shipments (27 = 15+12).
  int _delivery = 0;
  String _method = 'كاش عند الاستلام'; // preview default
  bool _payFailed = false;

  int get _fee => switch (_delivery) { 0 => 15, 1 => 25, _ => 27 };
  bool get _cod => _method == 'كاش عند الاستلام';
  String get _eta => switch (_delivery) {
        0 => 'بكرة بين 5 و8 مساءً',
        1 => 'اليوم بين 6 و9 مساءً',
        _ => 'النور اليوم 6–9 · دار الأناقة بكرة 5–8',
      };
  int get _total => widget.subtotal + _fee;

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _placeOrder() {
    if (_cod) {
      setState(() => _payFailed = false);
      _toast('تأكد طلبك — كاش $_total د.ل عند الاستلام، رمز التسليم 4821.');
      openSuccess(
        context,
        'تم استلام طلبك',
        'الكاش عند الاستلام: جهّز $_total د.ل للمندوب، ورمز التسليم 4821 تعطيه له عند الاستلام بس.',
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
              delivery: _fee.toDouble(),
            ),
          ),
        ),
      );
      return;
    }
    setState(() => _payFailed = false);
    _toast('تأكد طلبك ودفعك إلكترونياً — يوصلك إشعار عند كل خطوة.');
    openSuccess(
      context,
      'تم استلام طلبك',
      'دفعت إلكترونياً داخل التطبيق.',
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
            delivery: _fee.toDouble(),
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
                  label: tr('رجوع'),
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
                      child: Icon(backArrowIcon(), size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(tr('إتمام الطلب'),
                    style:
                        TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
              ],
            )),
            const SizedBox(height: 12),
            stagger(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('عنوان التوصيل'),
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
                                  builder: (_) => AddressPinScreen()),
                            )),
                  ],
                ),
                _note(
                    'الدبوس على حي الأندلس، طرابلس — المندوب يشوف المنطقة بس قبل الاستلام، والعنوان الدقيق بعد ما يستلم الطرد.'),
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
                  ],
                ),
                const SizedBox(height: 9),
                _deliveryOption(
                    0,
                    'توصيل مجمّع — مشوار واحد',
                    'مؤهل للتجميع',
                    'السماعات والحقيبة مع بعض بكرة بين 5 و8 مساءً، برسوم توصيل واحدة.',
                    '15 د.ل',
                    'بدل 27 · وفّرت 12'),
                const SizedBox(height: 8),
                _deliveryOption(
                    1,
                    'مستعجل؟ اليوم نفسه',
                    'متوفر توا',
                    'نفس المشوار المجمّع، لكن اليوم بين 6 و9 مساءً لما يتوفر.',
                    '25 د.ل',
                    'رسوم واحدة'),
                const SizedBox(height: 8),
                _deliveryOption(
                    2,
                    'شحنتين منفصلتين',
                    '',
                    'لو ما تأهلش التجميع: النور اليوم 6–9 بـ15 د.ل، ودار الأناقة بكرة 5–8 بـ12 د.ل.',
                    '27 د.ل',
                    '15 + 12'),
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
                  _sumRow(
                      _delivery == 2
                          ? 'شحنتين منفصلتين (15 + 12)'
                          : 'رسوم توصيل واحدة',
                      '$_fee د.ل'),
                  _sumRow(tr('الوصول المتوقع'), _eta),
                  _sumRow(
                      _cod
                          ? 'المبلغ اللي بتدفعه للمندوب عند الاستلام'
                          : tr('الإجمالي للدفع الآن'),
                      '$_total د.ل',
                      total: true),
                  _note(
                      'المنصة بلا مخازن: كل متجر مسؤول على مخزونه وتغليفه، والمندوب يستلم من الاثنين في جولة مجمّعة ويوصّل ليك طول. الرسوم والوقت هذوما قبل التأكيد، وما يزيد عليك شي بعدها.'),
                ],
              ),
            )),
            const SizedBox(height: 16),
            stagger(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(tr('طريقة الدفع'),
                          style: TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final w = (constraints.maxWidth - 9) / 2;
                    return Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        _payOption(
                            w,
                            'كاش عند الاستلام',
                            tr('كاش عند الاستلام'),
                            'المبلغ اللي بتدفعه للمندوب عند الاستلام: $_total د.ل',
                            icon: PhosphorIcons.money(
                                PhosphorIconsStyle.duotone)),
                        _payOption(w, 'دفع إلكتروني', tr('دفع إلكتروني'),
                            tr('ادفع داخل التطبيق قبل التوصيل'),
                            icon: PhosphorIcons.creditCard(
                                PhosphorIconsStyle.duotone)),
                      ],
                    );
                  },
                ),
                _note(_cod
                    ? 'نفس المبلغ يظهر للمندوب في تطبيقه: «حصّل $_total د.ل» — جهّزه كاش، وما تدفعش أي زيادة. رمز التسليم 4821 تعطيه له عند الاستلام بس. الكاش يندفع للمندوب عند بابك بعد ما تستلم وتتأكد.'
                    : 'لو اخترت الدفع الإلكتروني، الدفع داخل التطبيق بس وما فيش مبلغ يندفع للمندوب.'),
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
                          Text('فشل الدفع — طلبك ما تأكدش',
                              style: const TextStyle(
                                  fontSize: 15.5,
                                  height: 1.55,
                                  fontWeight: FontWeight.w900,
                                  color: _red)),
                          const SizedBox(height: 3),
                          const Text(
                            'المصرف رفض العملية. ما انخصمش منك أي مبلغ، ولو صار خصم بالغلط يرجع تلقائياً لحسابك. عربتك محفوظة زي ما هي — جرّب وسيلة دفع ثانية أو عاود المحاولة.',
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
            stagger(HoldToConfirmButton(
              height: 48,
              label: _cod
                  ? 'أكّد الطلب — كاش عند الاستلام'
                  : tr('ادفع وأكّد الطلب'),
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
                      'الكلام داخل التطبيق بس، والكاش للمندوب عند الاستلام — وبكذا حماية طلبك وحقك في الاسترجاع محفوظين.',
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

  Widget _deliveryOption(int value, String title, String pill, String sub,
      String price, String priceSub) {
    final on = _delivery == value;
    return Semantics(
      button: true,
      selected: on,
      label: title,
      child: GestureDetector(
        onTap: () => setState(() => _delivery = value),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: on ? PandaColors.softBlue : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: on ? PandaColors.deep : _g150, width: on ? 2 : 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                      color: PandaColors.softBlue,
                      borderRadius: BorderRadius.circular(13)),
                  child: Icon(PhosphorIcons.truck(PhosphorIconsStyle.fill),
                      size: 23, color: PandaColors.deep)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  fontSize: 13.5, fontWeight: FontWeight.w800)),
                          if (pill.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                  color: PandaColors.softBlue,
                                  borderRadius: BorderRadius.circular(999)),
                              child: Text(pill,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: PandaColors.deep)),
                            ),
                        ]),
                    const SizedBox(height: 2),
                    Text(sub,
                        style: const TextStyle(
                            fontSize: 12, height: 1.6, color: _g500)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(price,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w900)),
                  Text(priceSub,
                      style: const TextStyle(fontSize: 11, color: _g500)),
                ],
              ),
            ],
          ),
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
      {IconData? icon}) {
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
}
