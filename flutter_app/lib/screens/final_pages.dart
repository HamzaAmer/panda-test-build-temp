import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../widgets/panda_map.dart';
import 'gaps.dart';
import 'orders_screen.dart';

/// Final remaining preview pages (Hamza page-by-page, 2026-12-30):
/// notifications, support (customer/store/courier), order protection,
/// complaint, wallet, addresses + address pin, settings, privacy,
/// store rating, cancel/return/refund, screen states. Element-for-
/// element vs the approved web preview; demo data labelled, no
/// invented final numbers, no warehouses (store -> courier ->
/// customer), Hold 1.8s only where the preview holds (complaint,
/// returns), ordinary actions one tap. TODO(codex): real wiring.

Widget _head(BuildContext context, String title, [String? sub]) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        if (sub != null) ...[
          const SizedBox(height: 4),
          Text(sub,
              style: const TextStyle(
                  fontSize: 13, height: 1.7, color: PandaColors.grey700)),
        ],
      ]),
    );

Widget _note(IconData icon, String text) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: PandaColors.softBlue,
        borderRadius: BorderRadius.circular(PandaRadius.md),
        border: Border.all(color: PandaColors.sky.withValues(alpha: 0.55)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 20, color: PandaColors.deep),
        const SizedBox(width: 10),
        Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 12.5, height: 1.75, color: PandaColors.grey700))),
      ]),
    );

Widget _infoCard(IconData icon, String title, String body,
        {Widget? trailing, VoidCallback? onTap}) =>
    Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Icon(icon, size: 28, color: PandaColors.deep),
        title: Text(title,
            style:
                const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
        subtitle:
            Text(body, style: const TextStyle(fontSize: 12.5, height: 1.7)),
        trailing: trailing,
        onTap: onTap,
      ),
    );

Widget _pill(String label, {bool ok = false}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: ok ? PandaColors.okBg : PandaColors.softBlue,
        borderRadius: BorderRadius.circular(PandaRadius.pill),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: ok ? PandaColors.success : PandaColors.deep)),
    );

void _toast(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

// ---------------------------------------------------------------------------
// الإشعارات — preview v-notifications
// ---------------------------------------------------------------------------

class AtlasNotificationsScreen extends StatefulWidget {
  const AtlasNotificationsScreen({super.key});
  @override
  State<AtlasNotificationsScreen> createState() =>
      _AtlasNotificationsScreenState();
}

class _AtlasNotificationsScreenState extends State<AtlasNotificationsScreen> {
  String _filter = 'الكل';
  bool _allRead = false;
  // (category, icon, title, body, isNew)
  static final _items = <(String, IconData, String, String, bool)>[
    (
      'حالات الطلب',
      PhosphorIcons.moped(PhosphorIconsStyle.duotone),
      'المندوب استلم طلبيتك من المتجر ومتوجه بها ليك',
      'يوسف استلم طلب #A-1042 من متجر النور · تقدر تراسله وتكلمه توا من التتبع',
      true
    ),
    (
      'العروض',
      PhosphorIcons.handshake(PhosphorIconsStyle.duotone),
      'وصلك عرض جديد على طاولة المكتب',
      'عندك توا 4 عروض تقارن بينها',
      true
    ),
    (
      'حالات الطلب',
      PhosphorIcons.chatCircle(PhosphorIconsStyle.duotone),
      'متجر النور رد عليك',
      'أحمد من فريق المتجر بانتظار ردك',
      true
    ),
    (
      'العروض',
      PhosphorIcons.tag(PhosphorIconsStyle.duotone),
      'نقص سعر منتج تتابعه',
      'سماعة لاسلكية عازلة للضوضاء — الآن 215 د.ل بدل 260 د.ل',
      true
    ),
    (
      'حالات الطلب',
      PhosphorIcons.repeat(PhosphorIconsStyle.duotone),
      'إعادة الطلب بضغطة',
      'طلبك السابق جاهز يتعاود من طلباتي بنفس المنتجات',
      false
    ),
    (
      'الدفع والاسترجاع',
      PhosphorIcons.ticket(PhosphorIconsStyle.duotone),
      'كوبونك التجريبي يقرب ينتهي',
      'قيمة تجريبية — استعمله قبل نهاية الأسبوع',
      false
    ),
  ];
  static final _steps = <(IconData, String, String, String, bool)>[
    (
      PhosphorIcons.checkSquare(PhosphorIconsStyle.duotone),
      'تأكد طلبك',
      'استلمنا طلبك من متجر النور وفاتورتك جاهزة',
      '4:02 م',
      true
    ),
    (
      PhosphorIcons.creditCard(PhosphorIconsStyle.duotone),
      'تم الدفع بنجاح',
      'انخصم 364 د.ل ببطاقة معاملات — المنتج والتوصيل موضحين في الفاتورة',
      '4:02 م',
      true
    ),
    (
      PhosphorIcons.package(PhosphorIconsStyle.duotone),
      'المتجر يجهّز طلبك',
      'متجر النور يجهّز ويغلّف من مخزونه هو',
      '4:05 م',
      true
    ),
    (
      PhosphorIcons.userCircle(PhosphorIconsStyle.duotone),
      'تعيّن مندوبك',
      'يوسف بن عمر أقرب مندوب متاح لمتجر النور',
      '4:09 م',
      true
    ),
    (
      PhosphorIcons.moped(PhosphorIconsStyle.duotone),
      'المندوب استلم وطلع ليك',
      'تابع موقعه على الخريطة وراسله أو اتصل بيه داخل التطبيق',
      '4:14 م',
      true
    ),
    (
      PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
      'المندوب قرب منك',
      'باقي حوالي 5 دقائق — جهّز رمز تأكيد الاستلام',
      'قريباً',
      false
    ),
    (
      PhosphorIcons.house(PhosphorIconsStyle.duotone),
      'وصل المندوب عند بابك',
      'أعطيه رمز تأكيد الاستلام اللي يظهر ليك انت بس',
      'بعد الوصول',
      false
    ),
    (
      PhosphorIcons.star(PhosphorIconsStyle.duotone),
      'تم التسليم — قيّم تجربتك',
      'قيّم المتجر والمندوب واكتب تعليقك بعد الاستلام',
      'بعد التسليم',
      false
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final visible =
        _items.where((i) => _filter == 'الكل' || i.$1 == _filter).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('الإشعارات')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _head(context, 'الإشعارات',
            'إشعار عند كل حالة في طلبك: التأكيد، الدفع، التجهيز، تعيين المندوب، الاستلام، التوصيل، الوصول والتسليم.'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in ['الكل', 'حالات الطلب', 'الدفع والاسترجاع', 'العروض'])
            ChoiceChip(
                label: Text(f),
                selected: _filter == f,
                onSelected: (_) => setState(() => _filter = f)),
        ]),
        const SizedBox(height: 14),
        if (visible.isEmpty)
          EmptyState(
              icon: PhosphorIcons.bell(),
              title: 'ما فيش إشعارات هنا',
              message: 'لما يوصلك جديد يبان هنا.')
        else
          for (final (_, icon, title, body, isNew) in visible)
            _infoCard(icon, title, body,
                trailing: (isNew && !_allRead) ? _pill('جديد') : null,
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const OrdersScreen()))),
        const SizedBox(height: 6),
        Row(children: [
          Icon(PhosphorIcons.listBullets(PhosphorIconsStyle.duotone),
              color: PandaColors.deep),
          const SizedBox(width: 8),
          const Text('حالات طلبك #A-1042 بالترتيب',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900)),
        ]),
        const SizedBox(height: 10),
        for (final (icon, title, body, time, done) in _steps)
          _infoCard(icon, title, body,
              trailing: Text(time,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: done ? PandaColors.deep : PandaColors.grey500))),
        PandaTapButton(
          label: _allRead ? 'الكل مقروء' : 'علّم الكل كمقروء',
          icon: PhosphorIcons.check(PhosphorIconsStyle.fill),
          onPressed: _allRead ? null : () => setState(() => _allRead = true),
        ),
        const SizedBox(height: 12),
        _note(PhosphorIcons.info(PhosphorIconsStyle.fill),
            'إشعارات فشل الدفع والإلغاء والاسترجاع توصلك هنا زادة، وتقدر تتحكم في إشعارات العروض من الإعدادات — إشعارات حالة الطلب تقعد ديما.'),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// دعم ATLAS — preview v-support (customer / store / courier variants)
// ---------------------------------------------------------------------------

class AtlasSupportScreen extends StatefulWidget {
  const AtlasSupportScreen({super.key, this.roleLabel = 'دعم ATLAS'});
  final String roleLabel;
  @override
  State<AtlasSupportScreen> createState() => _AtlasSupportScreenState();
}

class _AtlasSupportScreenState extends State<AtlasSupportScreen> {
  final _ref = TextEditingController();
  final _msg = TextEditingController();
  String? _topic;
  bool _attached = false;
  final _tickets = <(String, String, String)>[];

  (String, String, String, String, List<(String, String)>) get _data =>
      switch (widget.roleLabel) {
        'دعم المتاجر' => (
            'دعم المتاجر',
            'طلبات، مندوبين، مستحقات، منتجات أو شكاوى زبائن — فريق دعم المتاجر معاك.',
            'رقم الطلب أو المنتج (اختياري)',
            'سؤال على مستحقات الأسبوع',
            [
              (
                'ما فيش مندوب قريب',
                'الطرد يقعد محفوظ عندك في متجرك، ونكملوا البحث عن مندوب متاح قريب ونعلموك والزبون. الزبون يقدر يلغي ويسترجع كامل قبل الاستلام.'
              ),
              (
                'مستحقاتي والسحب',
                'مستحقاتك تبان في محفظة المتجر موضحة بسببها لكل طلبية، والسحب لحسابك المسجل عند الإدارة. أي فرق افتح تذكرة برقم الطلبية.'
              ),
              (
                'منتجاتي ومخزوني',
                'زيد وعدّل منتجاتك من «منتجات متجري» في لوحتك. مخزونك عندك في متجرك، وحدّث الكمية أول ما تبيع من المحل باش ما يجيش طلب على منتج خلص.'
              ),
              (
                'شكوى زبون',
                'رد على الزبون داخل التطبيق بس، واتفاقاتكم محفوظة في المحادثة. الاسترجاع والإلغاء بموافقة بشرية من فريقك، ومساعد AI ما يؤكدش مال ولا التزام.'
              ),
            ]
          ),
        'دعم المندوبين' => (
            'دعم المندوبين',
            'مهمة، أجر، عنوان، زبون أو موقع — نحن معاك وردنا يوصلك هنا وبإشعار.',
            'رقم المهمة (اختياري)',
            'سؤال على أجر مهمة #P-1040',
            [
              (
                'الزبون ما يردش',
                'راسله واتصل بيه داخل التطبيق من مهمتك، واستنى عند العنوان وقتاً معقولاً. لو ما ردش، سجّل «تعذّر التسليم» وارجع بالطرد للمتجر نفسه وأجر الإرجاع ينضاف ليك.'
              ),
              (
                'أجري ما وصلش',
                'أجر كل مهمة يبان قبل قبولها وينضاف لأرباحك أول ما تكمل التسليم بإثباته. لو ناقص، افتح تذكرة برقم المهمة وبنراجعوا سجلها.'
              ),
              (
                'العنوان مش واضح',
                'قبل الاستلام تشوف منطقة الزبون بس، والعنوان الدقيق والدبوس يبانوا بعد تأكيد الاستلام. راسل الزبون داخل التطبيق لعلامة أوضح، وأرقامكم مخفية.'
              ),
              (
                'موقعي وخصوصيتي',
                'موقعك يتتبع بس بموافقتك وانت متاح وفي مهمة جارية، ويوقف فوراً لو سكّرت التطبيق أو طلعت غير متاح أو ألغيت الموافقة من «أرباحي > الخصوصية والموقع».'
              ),
            ]
          ),
        _ => (
            'دعم الزبائن',
            'طلب، دفع، توصيل، إلغاء أو إرجاع — نحن معاك وردنا يوصلك هنا وبإشعار.',
            'رقم الطلب (اختياري)',
            'سؤال على طلب #P-0910',
            [
              (
                'وين طلبي؟',
                'تابع طلبك لحظة بلحظة من «طلباتي > تتبع»: خريطة المندوب وموعد الوصول ورمز الاستلام. لو توقف تحديث موقع المندوب، بنبينولك آخر موقع معروف ووقت آخر تحديث بصراحة.'
              ),
              (
                'فشل الدفع',
                'لو فشل الدفع ما يتأكدش الطلب وما ينخصمش مبلغ، ولو صار خصم بالغلط يرجع تلقائياً. جرّب وسيلة ليبية ثانية: معاملات، سداد، إدفعلي أو موبي كاش.'
              ),
              (
                'إلغاء وإرجاع',
                'قبل التجهيز الإلغاء فوري والاسترجاع كامل. في الطريق ما يتلغيش، وبعد الاستلام تقدر ترجّع بحالته، والمختلف أو التالف استرجاعه كامل على المتجر. افتح «إلغاء وإرجاع» من طلباتي.'
              ),
              (
                'مشكلة مع المندوب',
                'راسل المندوب أو اتصل بيه داخل التطبيق بعد استلامه الطلبية، وأرقامكم مخفية عن بعض. لو المشكلة أكبر، افتح تذكرة هنا برقم الطلب.'
              ),
            ]
          ),
      };

  @override
  Widget build(BuildContext context) {
    final (title, sub, refLabel, firstTicket, topics) = _data;
    final answer = topics.where((t) => t.$1 == _topic).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _head(context, title, sub),
        Card(
          child: ListTile(
            leading:
                const Icon(Icons.circle, size: 12, color: Color(0xFF22A06B)),
            title: const Text('الدعم متاح توا',
                style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text(
                'الرد المعتاد خلال دقائق في أوقات العمل، والتذاكر العاجلة على طلب جارٍ تتقدم.'),
            trailing: _pill('متصل', ok: true),
          ),
        ),
        const SizedBox(height: 14),
        const Text('شنو موضوعك؟',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in topics)
            ChoiceChip(
                label: Text(t.$1),
                selected: _topic == t.$1,
                onSelected: (_) => setState(() => _topic = t.$1)),
        ]),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(answer?.$1 ?? 'اختر موضوعاً',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(
                  answer?.$2 ??
                      'بنعرضولك الحل السريع أولاً، ولو ما نفعش افتح تذكرة تحت وفريق الدعم يكمل معاك.',
                  style: const TextStyle(
                      fontSize: 13, height: 1.85, color: PandaColors.grey700)),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        demoField(_ref, refLabel, hint: 'مثال: A-1042'),
        demoField(_msg, 'احكيلنا شن صار',
            hint: 'اكتب المشكلة بالتفصيل، وشنو تبي يصير...', maxLines: 4),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              final ok = await attachPhotoSheet(context, 'ارفق صور (اختياري)');
              if (ok && mounted) setState(() => _attached = true);
            },
            icon: Icon(PhosphorIcons.image()),
            label: Text(_attached ? 'الصورة مرفقة' : 'ارفق صور (اختياري)'),
          ),
        ),
        const SizedBox(height: 10),
        PandaTapButton(
          label: 'ابعت تذكرة الدعم',
          icon: PhosphorIcons.paperPlaneTilt(),
          onPressed: () {
            if (_msg.text.trim().isEmpty) {
              _toast(context, 'اكتب مشكلتك أولاً باش يقدر الدعم يساعدك.');
              return;
            }
            setState(() {
              _tickets.insert(0, (
                '${_topic ?? 'تذكرة دعم'}${_ref.text.trim().isEmpty ? '' : ' · ${_ref.text.trim()}'}',
                'استلمناها توا — الرد المعتاد خلال دقائق ويوصلك إشعار.',
                'جديدة'
              ));
              _msg.clear();
            });
            _toast(context,
                'انبعثت تذكرة الدعم (معاينة) — ردنا يوصلك هنا وبإشعار، ورقمك ما يظهرش لحد.');
          },
        ),
        const SizedBox(height: 16),
        Row(children: [
          Icon(PhosphorIcons.headset(PhosphorIconsStyle.fill),
              color: PandaColors.deep),
          const SizedBox(width: 8),
          const Text('تذاكرك',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900)),
        ]),
        const SizedBox(height: 10),
        for (final (t, b, pill) in _tickets)
          _infoCard(PhosphorIcons.headset(PhosphorIconsStyle.fill), t, b,
              trailing: _pill(pill)),
        _infoCard(PhosphorIcons.headset(PhosphorIconsStyle.fill), firstTicket,
            'الدعم رد عليك وطلب صورة المنتج',
            trailing: _pill('بانتظارك')),
        const SizedBox(height: 4),
        _note(PhosphorIcons.shieldCheck(PhosphorIconsStyle.fill),
            'الدعم داخل التطبيق بس: ما تشاركش رمز التأكيد ولا بيانات بطاقتك مع حد، وفريق ATLAS ما يطلبهمش منك أبداً.'),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// حماية طلبك — preview v-protection
// ---------------------------------------------------------------------------

class ProtectionScreen extends StatelessWidget {
  const ProtectionScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('حماية طلبك')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _head(context, 'حماية طلبك',
              'حقك محفوظ من الدفع لين الاستلام — بكلام واضح، بلا مصطلحات داخلية. بيانات معاينة.'),
          _infoCard(
              PhosphorIcons.creditCard(PhosphorIconsStyle.duotone),
              'ادفع داخل التطبيق بس',
              'بطاقتك أو محفظتك هنا، وفاتورتك توصلك واضحة لكل طلبية. الدفع برا التطبيق ما نقدروش نحموك فيه.'),
          _infoCard(
              PhosphorIcons.chatCircle(PhosphorIconsStyle.duotone),
              'كلّم المتجر داخل التطبيق',
              'اتفاقاتك مع فريق المتجر تنحفظ في المحادثة، وهي دليلك لو صار خلاف.'),
          _infoCard(
              PhosphorIcons.storefront(PhosphorIconsStyle.duotone),
              'المتجر يجهّز من مخزونه',
              'كل متجر مسؤول على بضاعته وتغليفه، والمندوب يستلم منه ويوصّل ليك طول وتتابع خطوة بخطوة.'),
          _infoCard(
              PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
              'صارت مشكلة؟ افتح شكوى',
              'منتج مختلف أو تالف أو تأخير كبير — احكي وارفق صور، وبنراجعوا بالأدلة ونردوا عليك داخل التطبيق.'),
          _infoCard(
              PhosphorIcons.wallet(PhosphorIconsStyle.duotone),
              'يرجعلك حقك',
              'لو ثبت حقك، المبلغ يرجع لمحفظتك أو وسيلة دفعك، والمنتج يرجع لمتجره نفسه.'),
          PandaTapButton(
            label: 'افتح شكوى على طلب',
            icon: PhosphorIcons.warningCircle(PhosphorIconsStyle.fill),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const ComplaintScreen())),
          ),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const OrdersScreen())),
              child: const Text('شوف طلباتي وحالتها'),
            ),
          ),
          _note(PhosphorIcons.info(PhosphorIconsStyle.fill),
              'مهل الإبلاغ والاسترجاع النهائية تُعلن في الشروط قبل الإطلاق، وما فيش أي مبلغ يتحرك برا التطبيق.'),
        ]),
      );
}

// ---------------------------------------------------------------------------
// شكوى واسترجاع — preview v-complaint (Hold 1.8s on send, as preview)
// ---------------------------------------------------------------------------

class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({super.key});
  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  String? _reason;
  final _details = TextEditingController();
  bool _attached = false;
  bool _sent = false;
  String? _error;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('شكوى واسترجاع')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _head(context, 'شكوى واسترجاع',
              'قوللنا شن صار، وبنراجعوا بالأدلة ونردوا عليك داخل التطبيق.'),
          if (_sent)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(children: [
                  Icon(PhosphorIcons.shieldCheck(PhosphorIconsStyle.fill),
                      size: 52, color: PandaColors.deep),
                  const SizedBox(height: 10),
                  const Text('وصلت شكواك',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  const Text(
                      'فريق ATLAS يراجع الأدلة ويرد عليك هنا وبإشعار — بيانات معاينة',
                      textAlign: TextAlign.center),
                ]),
              ),
            )
          else ...[
            const Text('شنو المشكلة؟',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            choiceChips(
                [
                  'المنتج مختلف عن الوصف',
                  'المنتج وصل تالف',
                  'تأخير كبير في التوصيل',
                  'مشكلة ثانية'
                ],
                _reason,
                (v) => setState(() {
                      _reason = v;
                      _error = null;
                    })),
            const SizedBox(height: 14),
            demoField(_details, 'احكيلنا بالتفصيل',
                hint: 'مثال: وصلتني سماعات بلون مختلف عن اللي طلبته...',
                maxLines: 4),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final ok = await attachPhotoSheet(context, 'ارفق صور الأدلة');
                  if (ok && mounted) setState(() => _attached = true);
                },
                icon: Icon(PhosphorIcons.image()),
                label: Text(_attached ? 'صور الأدلة مرفقة' : 'ارفق صور الأدلة'),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!,
                  style: const TextStyle(color: PandaColors.badgeRed)),
            ],
            const SizedBox(height: 12),
            HoldToConfirmButton(
              label: 'ابعت الشكوى — اضغط مطولاً',
              icon: PhosphorIcons.paperPlaneTilt(),
              onConfirmed: () {
                if (_reason == null || _details.text.trim().isEmpty) {
                  setState(
                      () => _error = 'اختر المشكلة واحكي بالتفصيل قبل الإرسال');
                  return;
                }
                setState(() => _sent = true);
              },
            ),
          ],
          const SizedBox(height: 14),
          _note(PhosphorIcons.shieldCheck(PhosphorIconsStyle.fill),
              'حماية طلب: لو ثبت إن المنتج غير اللي طلبته، يرجع المنتج لمتجره نفسه ويرجعلك حقك في محفظتك. مهلة الإبلاغ النهائية تُعلن في الشروط قبل الإطلاق.'),
        ]),
      );
}

// ---------------------------------------------------------------------------
// محفظتي — preview v-wallet
// ---------------------------------------------------------------------------

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('محفظتي')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _head(context, 'محفظتي'),
          Card(
            color: PandaColors.ink,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('الرصيد المتاح',
                        style: TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 6),
                    const Text('125 د.ل',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    const Text('يُستخدم في طلباتك الجاية داخل التطبيق',
                        style:
                            TextStyle(color: Colors.white70, fontSize: 12.5)),
                    const SizedBox(height: 8),
                    _pill('بيانات تجربة — القيمة مش ثابتة'),
                  ]),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Icon(PhosphorIcons.listBullets(PhosphorIconsStyle.duotone),
                color: PandaColors.deep),
            const SizedBox(width: 8),
            const Text('آخر الحركات',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 10),
          _infoCard(
              PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.duotone),
              'استرجاع طلب #P-0910',
              'رجعلك حقك بعد مراجعة الشكوى',
              trailing: const Text('+85 د.ل',
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: PandaColors.success))),
          _infoCard(PhosphorIcons.creditCard(PhosphorIconsStyle.duotone),
              'دفع طلب #A-1042', 'بطاقة معاملات',
              trailing: const Text('−349 د.ل',
                  style: TextStyle(fontWeight: FontWeight.w900))),
          const SizedBox(height: 4),
          _note(PhosphorIcons.info(PhosphorIconsStyle.fill),
              'كل حركة موضحة بسببها، وفاتورة كل طلبية توصلك منفصلة.'),
        ]),
      );
}

// ---------------------------------------------------------------------------
// عناويني — preview v-addresses
// ---------------------------------------------------------------------------

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});
  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  String _primary = 'البيت';
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('عناويني')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _head(context, 'عناويني',
              'عناوين محفوظة بدبوس على الخريطة، توصلك طلباتك عليها بدقة.'),
          for (final (icon, name, addr) in [
            (
              PhosphorIcons.house(PhosphorIconsStyle.duotone),
              'البيت',
              'حي الأندلس، طرابلس · دبوس محفوظ على الخريطة'
            ),
            (
              PhosphorIcons.briefcase(PhosphorIconsStyle.duotone),
              'العمل',
              'شارع الجمهورية، طرابلس · دبوس محفوظ على الخريطة'
            ),
          ])
            _infoCard(icon, name, addr,
                trailing: _primary == name
                    ? _pill('الأساسي', ok: true)
                    : TextButton(
                        onPressed: () => setState(() => _primary = name),
                        child: const Text('خلّيه الأساسي')),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const AtlasAddressPinScreen()))),
          PandaTapButton(
            label: 'زيد عنوان جديد بدبوس على الخريطة',
            icon: PhosphorIcons.mapPin(PhosphorIconsStyle.fill),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const AtlasAddressPinScreen())),
          ),
          const SizedBox(height: 12),
          _note(PhosphorIcons.lockKey(PhosphorIconsStyle.duotone),
              'عنوانك للتوصيل بس: المندوب يشوف المنطقة قبل استلام الطرد، والعنوان الدقيق والدبوس بعد الاستلام، وينخفي بعد التسليم.'),
        ]),
      );
}

// ---------------------------------------------------------------------------
// حدّد عنوانك على الخريطة — preview v-address-pin
// ---------------------------------------------------------------------------

class AtlasAddressPinScreen extends StatefulWidget {
  const AtlasAddressPinScreen({super.key});
  @override
  State<AtlasAddressPinScreen> createState() => _AtlasAddressPinScreenState();
}

class _AtlasAddressPinScreenState extends State<AtlasAddressPinScreen> {
  final _label = TextEditingController();
  final _city = TextEditingController(text: 'حي الأندلس، طرابلس');
  final _street = TextEditingController();
  final _landmark = TextEditingController();
  bool _saved = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('حدّد عنوانك على الخريطة')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _head(context, 'حدّد عنوانك على الخريطة',
              'حرّك الخريطة أو اضغط عليها أو اسحب الدبوس لين يوقف على بابك بالضبط.'),
          const PandaMap(height: 280, moving: false),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _toast(context,
                    'الخريطة ما تحمّلتش؟ اكتب المنطقة والشارع وأقرب علامة تحت، والمندوب يتواصل معاك داخل التطبيق عند الوصول. (معاينة)'),
                icon: Icon(PhosphorIcons.warningCircle()),
                label: const Text('الخريطة ما تحمّلتش'),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () =>
                  _toast(context, 'الدبوس رجع لوسط الخريطة (معاينة).'),
              icon: Icon(PhosphorIcons.crosshair()),
              label: const Text('وسط الخريطة'),
            ),
          ]),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            IconButton(
                tooltip: 'تكبير',
                onPressed: () {},
                icon: Icon(PhosphorIcons.plus())),
            IconButton(
                tooltip: 'تصغير',
                onPressed: () {},
                icon: Icon(PhosphorIcons.minus())),
          ]),
          _note(PhosphorIcons.mapPin(PhosphorIconsStyle.fill),
              'الدبوس على حي الأندلس، طرابلس. المندوب يشوف المنطقة بس قبل استلام الطرد، والدبوس الدقيق بعد الاستلام وينخفي بعد التسليم.'),
          const SizedBox(height: 14),
          demoField(_label, 'اسم العنوان',
              hint: 'مثال: البيت، العمل، بيت الوالدة'),
          demoField(_city, 'المدينة والمنطقة'),
          demoField(_street, 'الشارع ورقم المبنى (اختياري)',
              hint: 'مثال: شارع رئيسي، عمارة 12، الدور الثاني'),
          demoField(_landmark, 'أقرب علامة واضحة للمندوب',
              hint: 'مثال: مقابل صيدلية، جنب مدرسة...'),
          if (_saved)
            Card(
                child: ListTile(
              leading: Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                  color: PandaColors.success),
              title: Text(
                  'انحفظ عنوان «${_label.text.isEmpty ? 'البيت' : _label.text}» بالدبوس (معاينة) وصار عنوان التوصيل المختار.'),
            ))
          else
            PandaTapButton(
              label: 'احفظ العنوان بالدبوس',
              icon: PhosphorIcons.mapPin(PhosphorIconsStyle.fill),
              onPressed: () => setState(() => _saved = true),
            ),
          const SizedBox(height: 12),
          _note(PhosphorIcons.info(PhosphorIconsStyle.fill),
              'عنوانك للتوصيل بس وما نتتبعوش حركتك. رسوم التوصيل والوقت المتوقع يبانوا في إتمام الطلب قبل ما تدفع.'),
        ]),
      );
}

// ---------------------------------------------------------------------------
// الإعدادات — preview v-settings
// ---------------------------------------------------------------------------

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _on = <String>{'إشعارات الطلبات والعروض', 'تنبيه نقص السعر'};
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الإعدادات')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _head(context, 'الإعدادات'),
          for (final (icon, title, sub) in [
            (
              PhosphorIcons.bell(PhosphorIconsStyle.duotone),
              'إشعارات الطلبات والعروض',
              'تنبيه عند كل خطوة في طلبك'
            ),
            (
              PhosphorIcons.tag(PhosphorIconsStyle.duotone),
              'تنبيه نقص السعر',
              'لمنتجات مفضلتك'
            ),
            (
              PhosphorIcons.chatCircle(PhosphorIconsStyle.duotone),
              'ترجمة رسائل المتاجر',
              'مع إظهار النص الأصلي دائماً'
            ),
          ])
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: SwitchListTile(
                secondary: Icon(icon, color: PandaColors.deep, size: 28),
                title: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(sub),
                value: _on.contains(title),
                onChanged: (v) =>
                    setState(() => v ? _on.add(title) : _on.remove(title)),
              ),
            ),
          _infoCard(
              PhosphorIcons.lockKey(PhosphorIconsStyle.duotone),
              'الخصوصية والموقع',
              'شنو نجمعوا، من يشوف موقع المندوب، وإمتى يوقف التتبع',
              trailing: Icon(PhosphorIcons.caretLeft()),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const AtlasPrivacyScreen()))),
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Icon(PhosphorIcons.trash(PhosphorIconsStyle.duotone),
                  color: PandaColors.badgeRed, size: 28),
              title: const Text('حذف الحساب',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: PandaColors.badgeRed)),
              subtitle: const Text('حذف نهائي لبياناتك وطلباتك السابقة'),
              trailing: Icon(PhosphorIcons.caretLeft()),
              onTap: () => demoSheet(
                  context,
                  Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sheetTitle(context, 'حذف الحساب نهائياً',
                            'ينحذف حسابك وبياناتك وعناوينك ومفضلتك نهائياً، وما فيش استرجاع. تخسر رصيدك ونقاطك وكوبوناتك، وسجل طلباتك وفواتيرك. لو عندك طلب جارٍ أو شكوى مفتوحة، كمّلها قبل الحذف. بيانات معاينة — ما فيش حذف حقيقي من هنا.'),
                        HoldToConfirmButton(
                          label: 'حذف حسابي — اضغط مطولاً',
                          icon: PhosphorIcons.trash(),
                          holdDuration: const Duration(milliseconds: 3000),
                          backgroundColor: PandaColors.badgeRed,
                          onConfirmed: () {
                            Navigator.of(context).pop();
                            _toast(context,
                                'معاينة: ما انحذف شي. الحذف الحقيقي من حسابك بعد تأكيدك.');
                          },
                        ),
                        SizedBox(
                            width: double.infinity,
                            child: TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('إلغاء'))),
                      ])),
            ),
          ),
        ]),
      );
}

// ---------------------------------------------------------------------------
// الخصوصية والموقع — preview v-privacy
// ---------------------------------------------------------------------------

class AtlasPrivacyScreen extends StatelessWidget {
  const AtlasPrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الخصوصية والموقع')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _head(context, 'الخصوصية والموقع',
              'بكلام واضح: شنو يتتبع، إمتى، من يشوفه، وإمتى يوقف فوراً. بيانات معاينة.'),
          _infoCard(
              PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
              'موقع المندوب بموافقته الصريحة بس',
              'قبل أول مرة يكون فيها المندوب «متاح» لازم يوافق بنفسه على مشاركة موقعه، بعد ما يقرأ علاش وإمتى ومن يشوفه. بلا موافقة ما يقدرش يكون متاح ولا يستلم مهام، ويقدر يلغي الموافقة في أي وقت من «أرباحي».'),
          _infoCard(
              PhosphorIcons.clock(PhosphorIconsStyle.duotone),
              'التتبع بس وهو متاح وفي توصيل جارٍ',
              'موقع المندوب يتتبع بس لما يكون «متاح» وعنده مهمة توصيل جارية، وعنده مؤشر واضح «موقعك يتبع توا» طول المهمة. برا الوردية ما فيش تتبع.'),
          _infoCard(
              PhosphorIcons.eye(PhosphorIconsStyle.duotone),
              'من يشوف موقع المندوب؟',
              'زبون هذا الطلب بس، أثناء توصيل طلبه وبعد استلام المندوب للطلبية من المتجر، والمنصة للتشغيل والسلامة ومراجعة الشكاوى. المتاجر والزبائن الثانيين ما يشوفوش موقعه.'),
          _infoCard(
              PhosphorIcons.x(PhosphorIconsStyle.duotone),
              'يوقف فوراً لما يطلع من التطبيق',
              'لو المندوب سكّر التطبيق نهائياً، أو طلع غير متاح، أو كمّل ورديته، أو ألغى موافقته — التتبع يوقف في نفس اللحظة. الزبون وقتها يشوف «توقف تحديث موقع المندوب» وآخر موقع معروف ووقت آخر تحديث، بلا أي حركة وهمية على الخريطة.'),
          _infoCard(
              PhosphorIcons.house(PhosphorIconsStyle.duotone),
              'موقع الزبون: عنوان التوصيل بس',
              'ما نتتبعوش حركة الزبون. المندوب يشوف منطقة التوصيل بس قبل استلام الطرد، والعنوان الدقيق يبان له بعد تأكيد الاستلام من المتجر، وينخفي بعد التسليم.'),
          _infoCard(
              PhosphorIcons.listBullets(PhosphorIconsStyle.duotone),
              'قداش يقعد سجل الموقع؟',
              'نقاط مسار كل مهمة تنحفظ مع سجلها 30 يوماً بعد التسليم للمراجعة والشكاوى، وبعدها تنحذف تلقائياً. موقعك ما ينباع ولا ينشارك للإعلانات.'),
          _infoCard(
              PhosphorIcons.phone(PhosphorIconsStyle.duotone),
              'أرقام الهاتف مخفية',
              'المراسلة والمكالمة بين الزبون والمندوب والمتجر داخل التطبيق بس، والأرقام ما تظهرش لبعضكم.'),
          _note(PhosphorIcons.info(PhosphorIconsStyle.fill),
              'هذي قواعد المعاينة للخصوصية والموقع — النص النهائي لسياسة الخصوصية يُعلن قبل الإطلاق، وما يتغيرش عليك بلا إشعار واضح.'),
        ]),
      );
}

// ---------------------------------------------------------------------------
// قيّم المتجر — preview v-ratings
// ---------------------------------------------------------------------------

class RateStoreScreen extends StatefulWidget {
  const RateStoreScreen({super.key});
  @override
  State<RateStoreScreen> createState() => _RateStoreScreenState();
}

class _RateStoreScreenState extends State<RateStoreScreen> {
  int _stars = 0;
  final _tags = <String>{};
  final _comment = TextEditingController();
  bool _photo = false;
  bool _separateOpen = false;
  final _separate = <String, int>{'المنتج': 0, 'التوصيل': 0, 'اللي كلمك': 0};
  bool _published = false;
  String? _error;

  Widget _starRow(int value, ValueChanged<int> onPick, {double size = 34}) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            tooltip: '$i نجوم',
            onPressed: () => onPick(i),
            icon: Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                size: size,
                color: i <= value ? PandaColors.amber : PandaColors.border),
          ),
      ]);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('قيّم المتجر')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _head(context, 'قيّم المتجر',
              'طلبك #P-0987 اكتمل — رأيك يساعد زبائن غيرك يختاروا صح.'),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                  backgroundColor: PandaColors.ink,
                  child: Text('ن', style: TextStyle(color: Colors.white))),
              title: const Text('متجر النور للإلكترونيات',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('طرابلس · متجر موثّق · تقييمه الحالي 4.8'),
              trailing: _pill('طلب مكتمل #P-0987'),
            ),
          ),
          const SizedBox(height: 14),
          const Text('شنو تقييمك للمتجر نفسه؟',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          const Text(
              'التعامل وسرعة الرد والتغليف ومطابقة الوصف — هذا تقييم المتجر بروحه، منفصل عن المنتج والتوصيل.',
              style: TextStyle(fontSize: 12.5, height: 1.7)),
          const SizedBox(height: 8),
          _starRow(
              _stars,
              (v) => setState(() {
                    _stars = v;
                    _error = null;
                  })),
          Text(_stars == 0 ? 'اضغط على النجوم للتقييم' : 'تقييمك: $_stars من 5',
              style: const TextStyle(color: PandaColors.grey500)),
          const SizedBox(height: 14),
          const Text('شنو عجبك أو ما عجبكش؟ (اختياري)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in [
              'تعامل راقي',
              'رد سريع',
              'تغليف ممتاز',
              'مطابق للوصف',
              'سعر مناسب',
              'تأخير في التجهيز'
            ])
              FilterChip(
                  label: Text(t),
                  selected: _tags.contains(t),
                  onSelected: (v) =>
                      setState(() => v ? _tags.add(t) : _tags.remove(t))),
          ]),
          const SizedBox(height: 14),
          TextField(
            controller: _comment,
            maxLines: 4,
            maxLength: 400,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'اكتب تعليقك على المتجر',
              hintText:
                  'مثال: تعاملهم راقي، ردوا عليّ بسرعة والطلب وصل مغلف كويس زي ما طلبته بالضبط...',
              counterText: '${_comment.text.length} / 400',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(PandaRadius.md)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final ok =
                    await attachPhotoSheet(context, 'زيد صورة (اختياري)');
                if (ok && mounted) setState(() => _photo = true);
              },
              icon: Icon(PhosphorIcons.camera()),
              label: Text(_photo ? 'الصورة مرفقة' : 'زيد صورة (اختياري)'),
            ),
          ),
          const SizedBox(height: 6),
          const Text('صورة المنتج بعد ما وصلك تقوّي تعليقك.',
              style: TextStyle(fontSize: 12.5, color: PandaColors.grey500)),
          const SizedBox(height: 14),
          Card(
            child: Column(children: [
              ListTile(
                leading: Icon(PhosphorIcons.star(PhosphorIconsStyle.duotone),
                    color: PandaColors.deep),
                title: const Text('تقييمات منفصلة (اختياري)',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: const Text(
                    'هذي ما تخلطش مع تقييم المتجر: المنتج والتوصيل واللي كلمك، كل واحد بروحه.'),
                trailing: Icon(_separateOpen
                    ? PhosphorIcons.caretDown()
                    : PhosphorIcons.caretLeft()),
                onTap: () => setState(() => _separateOpen = !_separateOpen),
              ),
              if (_separateOpen)
                for (final label in _separate.keys)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                    child: Row(children: [
                      SizedBox(width: 76, child: Text(label)),
                      _starRow(_separate[label]!,
                          (v) => setState(() => _separate[label] = v),
                          size: 26),
                    ]),
                  ),
            ]),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: PandaColors.badgeRed)),
          ],
          const SizedBox(height: 12),
          if (_published)
            Card(
                child: ListTile(
              leading: Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                  color: PandaColors.success),
              title: const Text('اننشر تقييمك للمتجر (معاينة)'),
            ))
          else
            PandaTapButton(
              label: 'انشر تقييم المتجر',
              icon: PhosphorIcons.star(PhosphorIconsStyle.fill),
              onPressed: () {
                if (_stars == 0) {
                  setState(() => _error = 'اضغط على النجوم للتقييم أولاً');
                  return;
                }
                setState(() => _published = true);
              },
            ),
          SizedBox(
            width: double.infinity,
            child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('مش توا')),
          ),
          _note(PhosphorIcons.info(PhosphorIconsStyle.fill),
              'تقييم واحد لكل طلب مكتمل، وتقدر تعدّل تقييمك في أي وقت من صفحة المتجر. هذي معاينة — تعليقك يظهر هنا في القائمة بس.'),
        ]),
      );
}

// ---------------------------------------------------------------------------
// إلغاء وإرجاع واسترجاع — preview v-returns (Hold 1.8s, as preview)
// ---------------------------------------------------------------------------

class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key});
  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  String _state = 'في الطريق إليك';
  String _order = 'طلب #A-1042 — متجر النور · 364 د.ل';
  String _reason = 'غيّرت رأيي';
  bool _photo = false;
  bool _submitted = false;

  static const _rules =
      <String, (String, String, String, String, String, String)>{
    'قبل التجهيز': (
      'تقدر تلغي توا واسترجاعك كامل',
      'المتجر لسا ما بداش يجهّز، فالإلغاء فوري والمبلغ كامل يرجعلك بما فيه رسوم التوصيل، بلا أي خصم.',
      'كامل + رسوم التوصيل',
      'بلا رسوم',
      'فوري للمحفظة، و1–3 أيام لوسيلة الدفع',
      'أكّد الإلغاء والاسترجاع الكامل'
    ),
    'المتجر يجهّز': (
      'المتجر يجهّز — نطلبوا الإلغاء منه',
      'طلبك قيد التجهيز والتغليف عند المتجر. نبعثوا طلب الإلغاء للمتجر، ولو وافق يرجعلك مبلغ المنتج ورسوم التوصيل. لو الطرد طلع مع المندوب، تولي الحالة «في الطريق».',
      'كامل لو وافق المتجر',
      'بلا رسوم قبل خروج الطرد',
      'بعد موافقة المتجر، 1–3 أيام',
      'ابعث طلب الإلغاء للمتجر'
    ),
    'في الطريق إليك': (
      'طلبك في الطريق — ما يتلغيش توا',
      'المندوب استلم الطرد وطلع ليك، فما عادش فيه إلغاء. تقدر تستلم وبعدها تطلب إرجاع، أو ترفض الاستلام عند الباب فيرجع الطرد للمتجر نفسه ويرجعلك مبلغ المنتج وتنخصم رسوم التوصيل.',
      'مبلغ المنتج عند رفض الاستلام',
      'رسوم التوصيل ما ترجعش',
      'بعد رجوع الطرد للمتجر، 1–3 أيام',
      'سجّل رفض الاستلام عند الباب'
    ),
    'استلمته': (
      'استلمته — تقدر ترجّعه بحالته',
      'لو المنتج بحالته الأصلية وبغلافه، تقدر تطلب إرجاعه خلال المهلة المعلنة. المندوب يستلمه منك ويرجعه للمتجر نفسه، وبعد فحص المتجر يرجعلك مبلغ المنتج.',
      'مبلغ المنتج بعد الفحص',
      'رسوم إرجاع تُعلن قبل التأكيد',
      'بعد فحص المتجر، 1–3 أيام',
      'أكّد طلب الإرجاع'
    ),
    'مختلف أو تالف': (
      'مختلف أو تالف — حقك كامل علينا',
      'لو وصلك غير اللي طلبته أو تالف، صوّره وافتح الطلب هنا. الاسترجاع كامل بما فيه التوصيل، والمتجر يتحمل رسوم الإرجاع، والمنتج يرجع لمتجره نفسه.',
      'كامل + رسوم التوصيل',
      'على المتجر، مش عليك',
      'بعد مراجعة الصور، 1–3 أيام',
      'أكّد الاسترجاع الكامل'
    ),
  };

  Widget _sumRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(label)),
          Flexible(
              child: Text(value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.w800))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final r = _rules[_state]!;
    return Scaffold(
      appBar: AppBar(title: const Text('إلغاء وإرجاع واسترجاع')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _head(context, 'إلغاء وإرجاع واسترجاع',
            'القواعد واضحة حسب حالة طلبك — اختر الحالة وشوف حقك والخطوات قبل ما تأكد.'),
        const Text('طلبك في أي حالة؟',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        choiceChips(
            _rules.keys.toList(),
            _state,
            (v) => setState(() {
                  _state = v;
                  _submitted = false;
                })),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.$1,
                  style: const TextStyle(
                      fontSize: 15.5, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(r.$2,
                  style: const TextStyle(
                      fontSize: 13, height: 1.85, color: PandaColors.grey700)),
              const SizedBox(height: 8),
              _sumRow('اللي يرجعلك', r.$3),
              _sumRow('رسوم الإرجاع', r.$4),
              _sumRow('المنتج يرجع لـ', 'متجره نفسه — المنصة بلا مخازن'),
              _sumRow('الاسترجاع يوصل خلال', r.$5),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: _order,
          isExpanded: true,
          decoration: const InputDecoration(
              labelText: 'الطلب', border: OutlineInputBorder()),
          items: [
            for (final o in [
              'طلب #A-1042 — متجر النور · 364 د.ل',
              'طلب #P-0987 — متجر النور · 349 د.ل',
              'طلب #P-0910 — سوق المدينة · 85 د.ل'
            ])
              DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: (v) => setState(() => _order = v ?? _order),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _reason,
          isExpanded: true,
          decoration: const InputDecoration(
              labelText: 'السبب', border: OutlineInputBorder()),
          items: [
            for (final o in [
              'غيّرت رأيي',
              'المنتج مختلف عن الوصف',
              'المنتج وصل تالف',
              'تأخير كبير',
              'سبب ثاني'
            ])
              DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: (v) => setState(() => _reason = v ?? _reason),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              final ok =
                  await attachPhotoSheet(context, 'ارفق صور المنتج (اختياري)');
              if (ok && mounted) setState(() => _photo = true);
            },
            icon: Icon(PhosphorIcons.image()),
            label: Text(_photo ? 'الصور مرفقة' : 'ارفق صور المنتج (اختياري)'),
          ),
        ),
        const SizedBox(height: 10),
        HoldToConfirmButton(
          label: '${r.$6} — اضغط مطولاً',
          icon: PhosphorIcons.arrowCounterClockwise(),
          onConfirmed: () {
            setState(() => _submitted = true);
            _toast(context,
                'استلمنا طلبك (معاينة): ${r.$1}. يوصلك إشعار عند كل خطوة.');
          },
        ),
        if (_submitted) ...[
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('حالة طلبك',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),
                    _infoCard(
                        PhosphorIcons.check(PhosphorIconsStyle.fill),
                        'استلمنا طلبك: ${r.$6}',
                        'يوصلك إشعار عند كل خطوة جاية'),
                    _infoCard(
                        PhosphorIcons.clock(PhosphorIconsStyle.duotone),
                        'المراجعة واستلام المنتج',
                        _state == 'قبل التجهيز'
                            ? 'الإلغاء فوري لأن المتجر ما بداش التجهيز'
                            : 'المتجر يراجع، وأي مرتجع يستلمه المندوب ويرجعه للمتجر نفسه — بلا مخازن منصة'),
                    _infoCard(PhosphorIcons.wallet(PhosphorIconsStyle.duotone),
                        'يرجعلك مبلغك', 'اللي يرجعلك: ${r.$3} · ${r.$5}'),
                  ]),
            ),
          ),
        ],
        const SizedBox(height: 14),
        _note(PhosphorIcons.info(PhosphorIconsStyle.fill),
            'مهل الإرجاع النهائية وأنواع المنتجات المستثناة تُعلن في الشروط قبل الإطلاق. الكلام والدفع والاسترجاع داخل التطبيق بس — أي اتفاق برا المنصة ما تضمنوش.'),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// حالات الشاشات — preview v-states
// ---------------------------------------------------------------------------

class ScreenStatesScreen extends StatefulWidget {
  const ScreenStatesScreen({super.key});
  @override
  State<ScreenStatesScreen> createState() => _ScreenStatesScreenState();
}

class _ScreenStatesScreenState extends State<ScreenStatesScreen> {
  bool _retried = false;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('حالات الشاشات')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _head(context, 'حالات الشاشات',
              'كل شاشة في ATLAS عندها حالاتها: تحميل وفراغ وخطأ — بكلام واضح.'),
          const Text('أثناء التحميل',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const SizedBox(height: 180, child: SkeletonPane()),
          const SizedBox(height: 16),
          const Text('لما ما فيش نتائج',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          EmptyState(
            icon: PhosphorIcons.shoppingBag(PhosphorIconsStyle.duotone),
            title: 'ما فيش طلبات لحد توا',
            message: 'أول ما تطلب، طلباتك وحالتها يبانوا هنا.',
            actionLabel: 'تصفح المنتجات',
            onAction: () => Navigator.of(context).pop(),
          ),
          const Text('لما يصير خطأ',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Icon(PhosphorIcons.warningCircle(PhosphorIconsStyle.duotone),
                    size: 48, color: PandaColors.warn),
                const SizedBox(height: 10),
                const Text('الاتصال انقطع شوية',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(
                    _retried
                        ? 'عاودنا المحاولة — بيانات معاينة، طلباتك محفوظة.'
                        : 'ما قدرناش نجيبوا البيانات توا. تأكد من النت وجرّب مرة ثانية — طلباتك محفوظة.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                PandaTapButton(
                  label: 'عاود المحاولة',
                  icon: PhosphorIcons.arrowClockwise(),
                  onPressed: () => setState(() => _retried = true),
                ),
              ]),
            ),
          ),
        ]),
      );
}
