import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/demo_data.dart';
import '../theme/panda_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'gaps.dart';
import 'product_screen.dart';

/// Store page — element-for-element match with the approved ATLAS
/// preview (`#v-store` + `#v-ratings` + verified/report sheets):
/// back header, gradient store head (avatar, name, city/verified/
/// response/followers line, self-explaining verified badge, 4 trust
/// stats, sky partner sign «متجر شريك على أطلس», chat + follow),
/// trust chips, store products, trust note («متجر جديد» instead of
/// misleading zeros), customer ratings (average, count, distribution
/// bars, sub-ratings, filters, review cards with helpful/report and
/// visible store reply), and the rate-the-store flow (1–5 stars,
/// quick tags, comment, optional photo, publish in one tap, edit own
/// review). Report keeps the 1.8s hold (dangerous/important only);
/// every normal action is one tap (Hamza, 2026-12-30).
/// TODO(codex): store stats/reviews from real orders (one rating per
/// completed order, response = first customer message → first real
/// store reply, moderation queue for reports). Demo data labelled
/// «بيانات معاينة».

const _g700 = Color(0xFF22313E);
const _g500 = Color(0xFF3F5566);
const _note = Color(0xFF405767);
const _cfe = Color(0xFFCFE4F0);
const _distEnd = Color(0xFFF2C063);

const _sh1 = [
  BoxShadow(color: Color(0x0D0C0E12), blurRadius: 2, offset: Offset(0, 1)),
  BoxShadow(color: Color(0x0F0A6C8F), blurRadius: 14, offset: Offset(0, 4)),
];
const _sh2 = [
  BoxShadow(color: Color(0x0F0C0E12), blurRadius: 6, offset: Offset(0, 2)),
  BoxShadow(color: Color(0x1F0A6C8F), blurRadius: 34, offset: Offset(0, 14)),
];

String _fmt(int n) {
  final s = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}

/// Preview avatar letter: «ن» for متجر النور — first letter of the
/// store's own name, without «متجر»/«ال».
String _storeInitial(String name) {
  var n = name.trim();
  if (n.startsWith('متجر ')) n = n.substring(5);
  if (n.startsWith('ال')) n = n.substring(2);
  return n.characters.first;
}

class _Review {
  _Review({
    required this.id,
    required this.name,
    required this.initial,
    required this.date,
    required this.stars,
    required this.text,
    required this.tags,
    required this.helpful,
    this.photoUrl,
    this.replyDate,
    this.replyText,
    this.own = false,
  });

  final String id;
  final String name;
  final String initial;
  final String date;
  int stars;
  String text;
  List<String> tags;
  int helpful;
  bool helped = false;
  bool reported = false;
  String? photoUrl;
  final String? replyDate;
  final String? replyText;
  final bool own;
}

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, required this.store});

  final Store store;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  bool _following = false;
  int _trustChip = 0;
  String _filter = 'all';
  bool _justAdded = false;
  Timer? _justTimer;
  final _reviewsKey = GlobalKey();

  // Preview review aggregates (demo): 612 ratings, distribution
  // 1★..5★ = 7/6/12/61/526, average 4.8.
  int _revTotal = 612;
  int _revSum = 2929;
  final _revDist = [7, 6, 12, 61, 526];
  _Review? _myReview;

  final _reviews = <_Review>[
    _Review(
      id: 'r1',
      name: 'محمد بن عيسى',
      initial: 'م',
      date: 'قبل 3 أيام',
      stars: 5,
      helpful: 48,
      text: 'طلبت سماعات ووصلتني مغلفة كويس وبنفس اللون اللي اخترته. '
          'ردوا عليّ في المحادثة بسرعة قبل ما نخلص، والتجربة كلها كانت مريحة.',
      tags: ['تعامل راقي', 'تغليف ممتاز'],
      photoUrl: DemoData.products.first.imageUrl,
      replyDate: 'قبل يومين',
      replyText: 'شكراً محمد على كلامك الطيب، سعيدين إن الطلب وصلك زي ما تبي. '
          'أي شي تحتاجه فريقنا موجود في المحادثة.',
    ),
    _Review(
      id: 'r2',
      name: 'سارة التاجوري',
      initial: 'س',
      date: 'قبل أسبوع',
      stars: 5,
      helpful: 31,
      text: 'أحسن شي عندهم إن السعر اللي اتفقنا عليه في المحادثة هو نفسه '
          'اللي دفعته، ما فيش مفاجآت. الساعة مطابقة للصور بالضبط.',
      tags: ['مطابق للوصف', 'سعر مناسب'],
    ),
    _Review(
      id: 'r3',
      name: 'خالد المصراتي',
      initial: 'خ',
      date: 'قبل أسبوعين',
      stars: 4,
      helpful: 17,
      text: 'التعامل ممتاز والمنتج أصلي، بس تجهيز الطلب خذا يوم زيادة على '
          'اللي قالوه. لو يسرعوا التجهيز ياخذوا الخمسة كاملة.',
      tags: ['تعامل راقي', 'تأخير في التجهيز'],
      replyDate: 'قبل أسبوعين',
      replyText: 'حقك علينا خالد، التأخير كان من ضغط الطلبات هذاك الأسبوع. '
          'زدنا موظف تجهيز، وطلبك الجاي بيطلع في وقته إن شاء الله.',
    ),
    _Review(
      id: 'r4',
      name: 'نور الهدى',
      initial: 'ن',
      date: 'قبل 3 أسابيع',
      stars: 5,
      helpful: 12,
      text: 'كنت مترددة نطلب أونلاين، بس فريق المتجر جاوب على كل أسئلتي '
          'قبل الدفع ووراني صور حقيقية للمنتج. وصلني في يومين.',
      tags: ['رد سريع'],
    ),
  ];

  String get _revAvg => (_revSum / _revTotal).toStringAsFixed(1);

  @override
  void dispose() {
    _justTimer?.cancel();
    super.dispose();
  }

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, height: 1.7)),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(22, 0, 22, 104),
          backgroundColor: PandaColors.ink.withValues(alpha: 0.92),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PandaRadius.md)),
        ),
      );

  List<_Review> get _visibleReviews {
    var list = <_Review>[if (_myReview != null) _myReview!, ..._reviews];
    if (_filter == 'photo') {
      list = list.where((r) => r.photoUrl != null).toList();
    }
    if (_filter == 'top') {
      list = [...list]..sort((a, b) =>
          b.stars != a.stars ? b.stars - a.stars : b.helpful - a.helpful);
    }
    // «الأحدث» keeps insertion order: yours first, then newest demo.
    return list;
  }

  Future<void> _openRateForm() async {
    final editing = _myReview != null;
    final result = await Navigator.of(context).push<_Review>(
      MaterialPageRoute(
        builder: (_) => _RateStoreScreen(
          store: widget.store,
          currentAvg: _revAvg,
          existing: _myReview,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (editing) {
        _revDist[_myReview!.stars - 1]--;
        _revDist[result.stars - 1]++;
        _revSum += result.stars - _myReview!.stars;
        result.helpful = _myReview!.helpful;
        result.helped = _myReview!.helped;
      } else {
        _revTotal++;
        _revSum += result.stars;
        _revDist[result.stars - 1]++;
      }
      _myReview = result;
      _justAdded = true;
    });
    _justTimer?.cancel();
    _justTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _justAdded = false);
    });
    _toast(editing
        ? 'تمام، تحدّث تقييمك في صفحة المتجر (معاينة).'
        : 'شكراً حمزة! اننشر تقييمك وتعليقك في صفحة المتجر (معاينة).');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _reviewsKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final own = DemoData.products.where((p) => p.storeName == s.name).toList();
    // Preview grid: the store's products, filled to five cards.
    final products = <Product>[
      ...own,
      if (own.length < 5)
        ...DemoData.products
            .where((p) => p.storeName != s.name)
            .take(5 - own.length),
    ];
    var i = 0;
    Widget step(Widget child) => StaggeredEntrance(index: i++, child: child);

    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 128),
          children: [
            // vhead: back circle 44 + «صفحة المتجر» 23/800
            step(Row(
              children: [
                _CircleButton(
                  icon: PhosphorIcons.arrowRight(),
                  tooltip: 'رجوع',
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 12),
                const Text('صفحة المتجر',
                    style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        height: 1.35)),
              ],
            )),
            const SizedBox(height: 16),
            step(_storeHead(s)),
            const SizedBox(height: 14),
            step(_trustChips()),
            step(_sectionHead(
              PhosphorIcons.squaresFour(PhosphorIconsStyle.duotone),
              'منتجات المتجر',
            )),
            step(GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 11),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 11,
                crossAxisSpacing: 11,
                childAspectRatio: 0.60,
              ),
              itemCount: products.length,
              itemBuilder: (context, idx) => ProductCard(
                product: products[idx],
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProductScreen(product: products[idx]),
                  ),
                ),
              ),
            )),
            step(const Padding(
              padding: EdgeInsets.fromLTRB(2, 10, 2, 0),
              child: Text(
                'أرقام الثقة من طلبات مكتملة. المتجر الجديد يظهر عليه '
                '«متجر جديد» بدل أصفار مضللة.',
                style: TextStyle(fontSize: 13.5, height: 1.85, color: _note),
              ),
            )),
            // ---- store ratings & customer reviews ----
            step(Container(
              key: _reviewsKey,
              child: _sectionHead(
                PhosphorIcons.star(PhosphorIconsStyle.duotone),
                'تقييمات الزبائن للمتجر',
                trailing: _pill('بيانات معاينة', sky: true),
              ),
            )),
            if (s.isNew)
              step(_emptyReviews())
            else ...[
              step(_revSummary()),
              step(Padding(
                padding: const EdgeInsets.only(top: 15),
                child: _skyButton(
                  icon: PhosphorIcons.star(PhosphorIconsStyle.fill),
                  label: _myReview == null
                      ? 'قيّم المتجر واكتب تعليقك'
                      : 'عدّل تقييمك للمتجر',
                  onTap: _openRateForm,
                ),
              )),
              step(Padding(
                padding: const EdgeInsets.only(top: 14),
                child: _filterChips(),
              )),
              for (final r in _visibleReviews) step(_reviewCard(r)),
              if (_visibleReviews.isEmpty)
                step(const Padding(
                  padding: EdgeInsets.only(top: 11),
                  child: _EmptyBox(
                    title: 'ما فيش تعليقات بصور توا',
                    body: 'جرّب تصفية ثانية، أو كن أول من يرفق صورة مع تقييمه.',
                  ),
                )),
            ],
            step(const Padding(
              padding: EdgeInsets.fromLTRB(2, 10, 2, 0),
              child: Text(
                'التقييم يجي من طلب مكتمل بس، وتقييم واحد لكل طلب وتقدر '
                'تعدّله بعدين. المتجر يقدر يرد على تعليقك، وأي تعليق مسيء '
                'تقدر تبلّغ عليه وتراجعه الإدارة.',
                style: TextStyle(fontSize: 13.5, height: 1.85, color: _note),
              ),
            )),
          ],
        ),
      ),
    );
  }

  // .sec — margin 26/0/13, h3 18/800, icon 20 deep
  Widget _sectionHead(IconData icon, String title, {Widget? trailing}) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 26, 0, 13),
        child: Row(
          children: [
            Icon(icon, size: 20, color: PandaColors.deep),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, height: 1.45)),
            ),
            if (trailing != null) trailing,
          ],
        ),
      );

  // .pill — 12.5/700, pad 5/12
  Widget _pill(String label, {bool sky = false, bool ok = false}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: ok ? PandaColors.okBg : PandaColors.softBlue,
          borderRadius: BorderRadius.circular(PandaRadius.pill),
        ),
        child: Text(label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              height: 1.45,
              color: ok ? PandaColors.success : PandaColors.deep,
            )),
      );

  // .btn.sky — deep bg, pill, min-height 48, 15.5/800
  Widget _skyButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) =>
      Material(
        color: PandaColors.deep,
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PandaRadius.pill),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 22),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: Colors.white),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          height: 1.45)),
                ),
              ],
            ),
          ),
        ),
      );

  // .storehead — gradient 130deg deep→ink 82%, radius 22, pad 18, sh-2
  Widget _storeHead(Store s) {
    final respShort = s.responseLabel.replaceAll('يرد ', '');
    final respValue = s.responseLabel.contains('ساعتين') ? 'ساعتين' : 'ساعة';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(PandaRadius.lg),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [PandaColors.deep, PandaColors.ink],
          stops: [0, 0.82],
        ),
        boxShadow: _sh2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(_storeInitial(s.name),
                    style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: PandaColors.sky)),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.name,
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            height: 1.4,
                            color: Colors.white)),
                    const SizedBox(height: 3),
                    Text(
                      s.isNew
                          ? '${s.city} · متجر جديد موثّق · ${s.responseLabel}'
                          : '${s.city} · موثّق ${s.yearsLabel} · '
                              'يرد عادة $respShort · متابَع من 2,340 زبون',
                      style: const TextStyle(
                          fontSize: 12.5, height: 1.65, color: _cfe),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // .verified — glass pill, seal-check fill sky 16, 12.5/700
          Material(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(PandaRadius.pill),
            child: InkWell(
              onTap: () => _showVerifiedSheet(s),
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              child: Container(
                constraints: const BoxConstraints(minHeight: 36),
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
                        size: 16, color: PandaColors.sky),
                    const SizedBox(width: 6),
                    const Text('متجر موثّق — شنو يعني؟',
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (s.isNew)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Text(
                'متجر جديد — لسه ما عنداش أرقام ثقة بعد',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.white),
              ),
            )
          else
            Row(
              children: [
                _statCell(_fmt(s.completedOrders), 'طلب مكتمل'),
                const SizedBox(width: 8),
                _statCell(_revAvg, 'تقييم $_revTotal زبون'),
                const SizedBox(width: 8),
                _statCell('${s.onTimePercent}%', 'تسليم في الوقت'),
                const SizedBox(width: 8),
                _statCell(respValue, 'زمن الرد المعتاد'),
              ],
            ),
          // .partnerstrip — sky, radius 15, pad 9/14, logo h34 prominent
          Container(
            margin: const EdgeInsets.only(top: 14),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: PandaColors.sky,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Image.asset(
                    'assets/images/atlas-app-icon-bag.png',
                    height: 34,
                    width: 34,
                    fit: BoxFit.cover,
                    errorBuilder: (a, b, c) => Icon(
                        PhosphorIcons.shoppingBag(PhosphorIconsStyle.fill),
                        size: 34,
                        color: PandaColors.ink),
                  ),
                ),
                const SizedBox(width: 12),
                const Text('متجر شريك على أطلس',
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: PandaColors.ink)),
                const Spacer(),
                const Text('ATLAS / PARTNER',
                    style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                        color: PandaColors.deep)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _skyButton(
                  icon: PhosphorIcons.chatCircle(),
                  label: 'كلّم فريق المتجر',
                  onTap: () => openChat(context, s.name),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Material(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                  child: InkWell(
                    onTap: () {
                      setState(() => _following = !_following);
                      _toast(_following
                          ? 'تمام، بتوصلك عروض المتجر الجديدة.'
                          : 'انشالت المتابعة.');
                    },
                    borderRadius: BorderRadius.circular(PandaRadius.pill),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _following
                                ? PhosphorIcons.heart(PhosphorIconsStyle.fill)
                                : PhosphorIcons.heart(),
                            size: 20,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                                _following ? 'تتابع المتجر' : 'تابع المتجر',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    height: 1.45)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // .statgrid div — white .1, radius 13, pad 10/4, b 15.5, span 10.5
  Widget _statCell(String value, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Column(
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontFeatures: [FontFeature.tabularFigures()])),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10.5, color: _cfe)),
            ],
          ),
        ),
      );

  // .chips — white pill, inset g150, 14/700, min-height 44; .on ink
  Widget _chip({
    required String label,
    required bool on,
    required VoidCallback onTap,
    IconData? icon,
  }) =>
      Material(
        color: on ? PandaColors.ink : Colors.white,
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PandaRadius.pill),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              border:
                  on ? null : Border.all(color: PandaColors.border, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon,
                      size: 18, color: on ? PandaColors.sky : PandaColors.deep),
                  const SizedBox(width: 6),
                ],
                Text(label,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                        color: on ? Colors.white : _g700)),
              ],
            ),
          ),
        ),
      );

  Widget _trustChips() {
    final chips = <(IconData, String)>[
      (PhosphorIcons.sealCheck(PhosphorIconsStyle.fill), 'مورّد موثق'),
      (PhosphorIcons.shieldCheck(), 'حماية طلب'),
      (PhosphorIcons.lightning(), 'شحن سريع'),
      (PhosphorIcons.stack(), 'طلبات جملة بشرائح كمية'),
      (PhosphorIcons.package(), 'عينات قبل الطلب الكبير'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var idx = 0; idx < chips.length; idx++)
          _chip(
            icon: chips[idx].$1,
            label: chips[idx].$2,
            on: _trustChip == idx,
            onTap: () => setState(() => _trustChip = idx),
          ),
      ],
    );
  }

  Widget _filterChips() {
    final filters = <(String, String)>[
      ('all', 'الكل'),
      ('new', 'الأحدث'),
      ('top', 'الأعلى تقييماً'),
      ('photo', 'مع صور'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (key, label) in filters)
          _chip(
            label: label,
            on: _filter == key,
            onTap: () => setState(() => _filter = key),
          ),
      ],
    );
  }

  // .starrow — gap 2, amber fill / g300 regular
  Widget _starsRow(int n, {double size = 15}) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var star = 1; star <= 5; star++) ...[
            if (star > 1) const SizedBox(width: 2),
            Icon(
              star <= n
                  ? PhosphorIcons.star(PhosphorIconsStyle.fill)
                  : PhosphorIcons.star(),
              size: size,
              color: star <= n ? PandaColors.amber : PandaColors.grey300,
            ),
          ],
        ],
      );

  // .revsum — white radius 22 pad 17 sh-1; revbig 44/900 + dist bars
  Widget _revSummary() => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(PandaRadius.lg),
          boxShadow: _sh1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 92,
                  child: Column(
                    children: [
                      Text(_revAvg,
                          style: const TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                              fontFeatures: [FontFeature.tabularFigures()])),
                      const SizedBox(height: 2),
                      _starsRow(5, size: 17),
                      const SizedBox(height: 5),
                      Text('$_revTotal تقييم\nمن طلبات مكتملة',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 11.5, height: 1.6, color: _g500)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      for (var star = 5; star >= 1; star--) ...[
                        if (star < 5) const SizedBox(height: 6),
                        _distRow(star),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final (label, value) in [
                  ('التعامل', '4.9'),
                  ('سرعة الرد', '4.7'),
                  ('التغليف', '4.8'),
                  ('مطابقة الوصف', '4.8'),
                ])
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: PandaColors.softBlue,
                      borderRadius: BorderRadius.circular(PandaRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$label ',
                            style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: _g700)),
                        Text(value,
                            style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: PandaColors.deep,
                                fontFeatures: [FontFeature.tabularFigures()])),
                        const SizedBox(width: 5),
                        Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                            size: 13, color: PandaColors.amber),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      );

  // .distrow — label 11.5/800 min 30, bar h8 g100, fill amber gradient
  Widget _distRow(int star) {
    final pct = (_revDist[star - 1] / _revTotal * 100).round();
    return Row(
      children: [
        SizedBox(
          width: 30,
          child: Row(
            children: [
              Text('$star',
                  style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: _g700)),
              const SizedBox(width: 3),
              Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                  size: 12, color: PandaColors.amber),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(PandaRadius.pill),
            child: Container(
              height: 8,
              color: PandaColors.grey100,
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: pct / 100,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient:
                        LinearGradient(colors: [PandaColors.amber, _distEnd]),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 34,
          child: Text('$pct%',
              textAlign: TextAlign.end,
              style: const TextStyle(
                  fontSize: 11.5, fontWeight: FontWeight.w700, color: _g500)),
        ),
      ],
    );
  }

  Widget _emptyReviews() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _EmptyBox(
            title: 'ما فيش تقييمات توا',
            body: 'المتجر جديد، وأول تقييم يجي من طلب مكتمل. '
                'طلبك محمي بنفس حماية أي متجر.',
          ),
          Padding(
            padding: const EdgeInsets.only(top: 15),
            child: _skyButton(
              icon: PhosphorIcons.star(PhosphorIconsStyle.fill),
              label: _myReview == null
                  ? 'قيّم المتجر واكتب تعليقك'
                  : 'عدّل تقييمك للمتجر',
              onTap: _openRateForm,
            ),
          ),
        ],
      );

  // .review — white radius 22 pad 15/16 mt 11; own = sky inset ring
  Widget _reviewCard(_Review r) {
    final s = widget.store;
    return Container(
      margin: const EdgeInsets.only(top: 11),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(PandaRadius.lg),
        border: r.own
            ? Border.all(
                color: PandaColors.sky.withValues(alpha: _justAdded ? 1 : 0.65),
                width: _justAdded ? 2 : 1.5)
            : null,
        boxShadow: _sh1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: r.own ? PandaColors.ink : PandaColors.softBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(r.initial,
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: r.own ? PandaColors.sky : PandaColors.deep)),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 7,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(r.name,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w800)),
                        if (r.own) _pill('تقييمك', sky: true),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: PandaColors.okBg,
                            borderRadius:
                                BorderRadius.circular(PandaRadius.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                  PhosphorIcons.checkCircle(
                                      PhosphorIconsStyle.fill),
                                  size: 14,
                                  color: PandaColors.success),
                              const SizedBox(width: 5),
                              const Text('طلب مكتمل',
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.45,
                                      color: PandaColors.success)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(r.date,
                        style: const TextStyle(fontSize: 11.5, color: _g500)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _starsRow(r.stars),
            ],
          ),
          if (r.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Text(r.text,
                  style: const TextStyle(
                      fontSize: 13.5, height: 1.85, color: _g700)),
            ),
          if (r.tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final t in r.tags)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: PandaColors.softBlue,
                        borderRadius: BorderRadius.circular(PandaRadius.pill),
                      ),
                      child: Text(t,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: PandaColors.deep)),
                    ),
                ],
              ),
            ),
          if (r.photoUrl != null)
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  r.photoUrl!,
                  width: 118,
                  height: 88,
                  fit: BoxFit.cover,
                  errorBuilder: (a, b, c) => Container(
                    width: 118,
                    height: 88,
                    color: PandaColors.softBlue,
                    child: Icon(
                        PhosphorIcons.headphones(PhosphorIconsStyle.duotone),
                        size: 40,
                        color: PandaColors.deep),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 13),
            child: Row(
              children: [
                _revActButton(
                  icon: r.helped
                      ? PhosphorIcons.thumbsUp(PhosphorIconsStyle.fill)
                      : PhosphorIcons.thumbsUp(),
                  label: 'مفيد (${r.helpful})',
                  on: r.helped,
                  onTap: () => setState(() {
                    r.helped = !r.helped;
                    r.helpful += r.helped ? 1 : -1;
                  }),
                ),
                const Spacer(),
                if (r.own)
                  _revActButton(
                    icon: PhosphorIcons.pencilSimple(),
                    label: 'عدّل تقييمك',
                    on: false,
                    onTap: _openRateForm,
                  )
                else
                  _revActButton(
                    icon: PhosphorIcons.flag(),
                    label: r.reported ? 'تم الإبلاغ' : 'بلّغ',
                    on: false,
                    muted: true,
                    onTap: r.reported ? null : () => _showReportSheet(r),
                  ),
              ],
            ),
          ),
          if (r.replyText != null)
            Container(
              margin: const EdgeInsets.only(top: 13),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
              decoration: BoxDecoration(
                color: PandaColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: PandaColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: PandaColors.ink,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(_storeInitial(s.name),
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: PandaColors.sky)),
                      ),
                      const SizedBox(width: 9),
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text('رد ${s.name}',
                                  style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w900)),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                                PhosphorIcons.sealCheck(
                                    PhosphorIconsStyle.fill),
                                size: 14,
                                color: PandaColors.success),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(r.replyDate ?? '',
                          style: const TextStyle(fontSize: 11, color: _g500)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(r.replyText!,
                      style: const TextStyle(
                          fontSize: 12.5, height: 1.8, color: _g700)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // .revacts button — min-height 40, pad 0/14, 12.5/800, icon 17 deep
  Widget _revActButton({
    required IconData icon,
    required String label,
    required bool on,
    required VoidCallback? onTap,
    bool muted = false,
  }) =>
      Opacity(
        opacity: onTap == null ? 0.6 : 1,
        child: Material(
          color: on ? PandaColors.ink : Colors.white,
          borderRadius: BorderRadius.circular(PandaRadius.pill),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(PandaRadius.pill),
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(PandaRadius.pill),
                border: on
                    ? null
                    : Border.all(color: PandaColors.border, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon,
                      size: 17,
                      color: on
                          ? PandaColors.sky
                          : muted
                              ? _g500
                              : PandaColors.deep),
                  const SizedBox(width: 6),
                  Text(label,
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: on
                              ? Colors.white
                              : muted
                                  ? _g500
                                  : _g700)),
                ],
              ),
            ),
          ),
        ),
      );

  // .sheet — glass white .88 blur 26, radius 28, inset 10, grab 44x5
  Future<void> _glassSheet(Widget child) => showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (sheet) => Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 5,
                          margin: const EdgeInsets.only(top: 2, bottom: 14),
                          decoration: BoxDecoration(
                            color: PandaColors.grey300,
                            borderRadius:
                                BorderRadius.circular(PandaRadius.pill),
                          ),
                        ),
                      ),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _sheetTitle(IconData icon, String title, {Color? iconColor}) => Row(
        children: [
          Icon(icon, size: 24, color: iconColor ?? PandaColors.success),
          const SizedBox(width: 9),
          Expanded(
            child: Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          ),
        ],
      );

  // Verified sheet — the badge explains itself with real numbers.
  void _showVerifiedSheet(Store s) {
    final respShort = s.responseLabel.replaceAll('يرد ', '');
    final since = s.yearsLabel.replaceAll('على المنصة من ', '');
    _glassSheet(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sheetTitle(PhosphorIcons.sealCheck(PhosphorIconsStyle.fill),
            'شنو يعني «متجر موثّق»؟'),
        const SizedBox(height: 10),
        Text(
          '${s.name} موثّق ${s.yearsLabel}، وأرقامه الحقيقية من طلباته المكتملة:',
          style: const TextStyle(fontSize: 14.5, height: 1.85, color: _g700),
        ),
        const SizedBox(height: 12),
        // .truststats — 2 cols gap 8, soft radius 13 pad 11/12
        Row(
          children: [
            _trustStat(since, 'موثّق منذ'),
            const SizedBox(width: 8),
            _trustStat(
                s.isNew ? 'متجر جديد' : _fmt(s.completedOrders), 'طلب مكتمل'),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _trustStat(s.isNew ? 'متجر جديد' : '${s.onTimePercent}%',
                'تسليم في الوقت'),
            const SizedBox(width: 8),
            _trustStat(respShort, 'سرعة الرد المعتادة (آخر 30 يوم)'),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'الشارة ما تنعطاش لأي متجر. قبل ما تظهر، إدارة ATLAS تتحقق من:',
          style: TextStyle(fontSize: 14.5, height: 1.85, color: _g700),
        ),
        const SizedBox(height: 12),
        for (final item in [
          'هوية صاحب المتجر وبيانات نشاطه',
          'عنوان ومكان عمل حقيقي يقدر يستقبل الطلبات',
          'التزامه بالكلام والدفع داخل التطبيق بس',
          'أدائه الفعلي: طلبات مكتملة وتسليم في الوقت وتقييمات زبائن حقيقيين',
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                      PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                      size: 18,
                      color: PandaColors.deep),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(item,
                      style: const TextStyle(
                          fontSize: 14, height: 1.8, color: _g700)),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        const Text(
          'ولو تراجع أداء المتجر أو خالف القواعد، الشارة تنشال. الترتيب '
          'الطبيعي بقواعد وحدة على الكل، وPANDA STORE بلا أولوية مخفية.',
          style: TextStyle(fontSize: 14.5, height: 1.85, color: _g700),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: _skyButton(
            icon: PhosphorIcons.check(PhosphorIconsStyle.fill),
            label: 'تمام، فهمت',
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    ));
  }

  Widget _trustStat(String value, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: PandaColors.softBlue,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: PandaColors.deep)),
              Text(label,
                  style: const TextStyle(
                      fontSize: 11.5, height: 1.6, color: _g700)),
            ],
          ),
        ),
      );

  // Report sheet — reason chips, then 1.8s hold (dangerous action).
  void _showReportSheet(_Review r) {
    String? reason;
    _glassSheet(StatefulBuilder(
      builder: (sheet, setSheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sheetTitle(PhosphorIcons.flag(), 'بلّغ على التعليق',
              iconColor: PandaColors.badgeRed),
          const SizedBox(height: 10),
          const Text(
            'الإدارة تراجع البلاغ، ولو التعليق مخالف ينشال. '
            'صاحب التعليق ما يعرفش من بلّغ.',
            style: TextStyle(fontSize: 14.5, height: 1.85, color: _g700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final label in [
                'إساءة أو ألفاظ جارحة',
                'معلومات مضللة',
                'إعلان أو سبام',
                'سبب ثاني',
              ])
                _chip(
                  label: label,
                  on: reason == label,
                  onTap: () => setSheet(() => reason = label),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _HoldButton(
            icon: PhosphorIcons.flag(),
            label: reason == null ? 'اختر سبباً أولاً' : 'ابعث البلاغ للإدارة',
            hint: reason == null
                ? 'اختر سبباً لتفعيل البلاغ'
                : 'اضغط مطولاً للتأكيد',
            enabled: reason != null,
            onConfirmed: () {
              setState(() => r.reported = true);
              Navigator.of(sheet).pop();
              _toast(
                  'وصل بلاغك للإدارة (معاينة) — بنراجعوا التعليق، ولو مخالف ينشال.');
            },
          ),
          const SizedBox(height: 9),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(PandaRadius.pill),
            child: InkWell(
              onTap: () => Navigator.of(sheet).pop(),
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                  border: Border.all(color: PandaColors.border, width: 1.5),
                ),
                child: const Text('إلغاء',
                    style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        height: 1.45)),
              ),
            ),
          ),
        ],
      ),
    ));
  }
}

/// .empty — white radius 22 pad 34/20, icon 52 g300, h4 16/800
class _EmptyBox extends StatelessWidget {
  const _EmptyBox({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(PandaRadius.lg),
          boxShadow: _sh1,
        ),
        child: Column(
          children: [
            Icon(PhosphorIcons.star(PhosphorIconsStyle.duotone),
                size: 52, color: PandaColors.grey300),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text(body,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 13, height: 1.75, color: _g500)),
          ],
        ),
      );
}

/// .back — white circle 44, icon 20, sh-1
class _CircleButton extends StatelessWidget {
  const _CircleButton(
      {required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Container(
              width: 44,
              height: 44,
              decoration:
                  const BoxDecoration(shape: BoxShape.circle, boxShadow: _sh1),
              child: Icon(icon, size: 20),
            ),
          ),
        ),
      );
}

/// Hold-to-confirm 1.8s for the report (important/dangerous only):
/// red pill, white .32 fill grows from the start side, hint below
/// the label; releasing early cancels.
class _HoldButton extends StatefulWidget {
  const _HoldButton({
    required this.icon,
    required this.label,
    required this.hint,
    required this.enabled,
    required this.onConfirmed,
  });

  final IconData icon;
  final String label;
  final String hint;
  final bool enabled;
  final VoidCallback onConfirmed;

  @override
  State<_HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<_HoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onConfirmed();
          _controller.reset();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: widget.enabled ? 1 : 0.55,
      child: GestureDetector(
        onTapDown: (_) {
          if (widget.enabled) _controller.forward();
        },
        onTapUp: (_) => _controller.reverse(),
        onTapCancel: () => _controller.reverse(),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Container(
            constraints: const BoxConstraints(minHeight: 48),
            decoration: BoxDecoration(
              color: PandaColors.badgeRed,
              borderRadius: BorderRadius.circular(PandaRadius.pill),
            ),
            clipBehavior: Clip.antiAlias,
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: constraints.maxWidth * _controller.value,
                    child:
                        Container(color: Colors.white.withValues(alpha: 0.32)),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(widget.icon, size: 20, color: Colors.white),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(widget.label,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.45)),
                              ),
                            ],
                          ),
                          Text(widget.hint,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  height: 1.5)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rate-the-store flow (`#v-ratings`): hero, store form (big stars,
/// quick tags, comment 400, optional photo), separate ratings that
/// never mix into the store rating, publish in one tap.
class _RateStoreScreen extends StatefulWidget {
  const _RateStoreScreen({
    required this.store,
    required this.currentAvg,
    required this.existing,
  });

  final Store store;
  final String currentAvg;
  final _Review? existing;

  @override
  State<_RateStoreScreen> createState() => _RateStoreScreenState();
}

class _RateStoreScreenState extends State<_RateStoreScreen> {
  static const _starLabels = [
    'اضغط على النجوم للتقييم',
    'ضعيف جداً',
    'ضعيف',
    'مقبول',
    'جيد جداً',
    'ممتاز',
  ];
  static const _quickTags = [
    'تعامل راقي',
    'رد سريع',
    'تغليف ممتاز',
    'مطابق للوصف',
    'سعر مناسب',
    'تأخير في التجهيز',
  ];
  static const _separate = [
    ('المنتج نفسه', 'مطابق للوصف والصور؟'),
    ('التوصيل', 'وقت وحالة الطرد'),
    ('الموظف اللي كلمك', 'أحمد الشريف'),
    ('مساعد AI', 'وضوحه ومساعدته'),
  ];

  int _stars = 0;
  final _tags = <String>{};
  final _comment = TextEditingController();
  bool _photo = false;
  bool _shake = false;
  final _separateStars = [0, 0, 0, 0];

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _stars = e.stars;
      _tags.addAll(e.tags);
      _comment.text = e.text;
      _photo = e.photoUrl != null;
    }
    _comment.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, height: 1.7)),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(22, 0, 22, 104),
          backgroundColor: PandaColors.ink.withValues(alpha: 0.92),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PandaRadius.md)),
        ),
      );

  void _save() {
    if (_stars == 0) {
      setState(() => _shake = true);
      Future<void>.delayed(const Duration(milliseconds: 340), () {
        if (mounted) setState(() => _shake = false);
      });
      _toast('اختر تقييمك بالنجوم أولاً.');
      return;
    }
    Navigator.of(context).pop(_Review(
      id: 'mine',
      name: 'حمزة',
      initial: 'ح',
      date: 'اليوم',
      stars: _stars,
      text: _comment.text.trim(),
      tags: _tags.toList(),
      helpful: 0,
      photoUrl: _photo ? DemoData.products.first.imageUrl : null,
      own: true,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    var i = 0;
    Widget step(Widget child) => StaggeredEntrance(index: i++, child: child);

    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 128),
          children: [
            step(Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CircleButton(
                  icon: PhosphorIcons.arrowRight(),
                  tooltip: 'رجوع',
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_editing ? 'عدّل تقييمك للمتجر' : 'قيّم المتجر',
                          style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              height: 1.35)),
                      const SizedBox(height: 4),
                      Text(
                        _editing
                            ? 'هذا تقييمك على طلبك المكتمل #P-0987 — عدّله '
                                'واحفظ، ويتحدث في صفحة المتجر طول.'
                            : 'طلبك #P-0987 اكتمل — رأيك يساعد زبائن غيرك '
                                'يختاروا صح.',
                        style: const TextStyle(
                            fontSize: 14, height: 1.75, color: _g700),
                      ),
                    ],
                  ),
                ),
              ],
            )),
            const SizedBox(height: 16),
            // .ratehero — gradient 140deg #123A52→ink, radius 22, pad 17
            step(Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(PandaRadius.lg),
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF123A52), PandaColors.ink],
                  stops: [0, 0.78],
                ),
                boxShadow: _sh2,
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(_storeInitial(s.name),
                        style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: PandaColors.sky)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.name,
                            style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                height: 1.45,
                                color: Colors.white)),
                        const SizedBox(height: 3),
                        Text(
                            '${s.city} · متجر موثّق · تقييمه الحالي '
                            '${widget.currentAvg}',
                            style: const TextStyle(
                                fontSize: 12.5, height: 1.65, color: _cfe)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: PandaColors.softBlue,
                      borderRadius: BorderRadius.circular(PandaRadius.pill),
                    ),
                    child: const Text('طلب مكتمل #P-0987',
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            height: 1.45,
                            color: PandaColors.deep)),
                  ),
                ],
              ),
            )),
            // .storeform — white radius 22 pad 17
            step(Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(PandaRadius.lg),
                boxShadow: _sh1,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('شنو تقييمك للمتجر نفسه؟',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 15.5, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  const Text(
                    'التعامل وسرعة الرد والتغليف ومطابقة الوصف — هذا تقييم '
                    'المتجر بروحه، منفصل عن المنتج والتوصيل.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, height: 1.7, color: _g500),
                  ),
                  const SizedBox(height: 13),
                  // .bigstars — 54x54 buttons, icon 38, gap 4
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 80),
                    transform: Matrix4.translationValues(_shake ? 4 : 0, 0, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var n = 1; n <= 5; n++) ...[
                          if (n > 1) const SizedBox(width: 4),
                          Semantics(
                            button: true,
                            label: '$n نجوم',
                            child: InkWell(
                              onTap: () => setState(() => _stars = n),
                              customBorder: const CircleBorder(),
                              child: SizedBox(
                                width: 54,
                                height: 54,
                                child: Icon(
                                  n <= _stars
                                      ? PhosphorIcons.star(
                                          PhosphorIconsStyle.fill)
                                      : PhosphorIcons.star(),
                                  size: 38,
                                  color: n <= _stars
                                      ? PandaColors.amber
                                      : PandaColors.grey300,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    height: 26,
                    child: Text(_starLabels[_stars],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: PandaColors.deep)),
                  ),
                  const SizedBox(height: 13),
                  const Text('شنو عجبك أو ما عجبكش؟ (اختياري)',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: _g700)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in _quickTags)
                        _formChip(t, _tags.contains(t), () {
                          setState(() => _tags.contains(t)
                              ? _tags.remove(t)
                              : _tags.add(t));
                        }),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text('اكتب تعليقك على المتجر',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _g700)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _comment,
                    maxLines: 4,
                    maxLength: 400,
                    style: const TextStyle(fontSize: 15.5, height: 1.8),
                    decoration: InputDecoration(
                      hintText: 'مثال: تعاملهم راقي، ردوا عليّ بسرعة والطلب '
                          'وصل مغلف كويس زي ما طلبته بالضبط...',
                      hintStyle: const TextStyle(
                          fontSize: 15.5, height: 1.8, color: _g500),
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(PandaRadius.md),
                        borderSide: const BorderSide(
                            color: PandaColors.border, width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(PandaRadius.md),
                        borderSide: const BorderSide(
                            color: PandaColors.border, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(PandaRadius.md),
                        borderSide:
                            const BorderSide(color: PandaColors.deep, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text('${_comment.text.length} / 400',
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontSize: 11, color: _g500)),
                  const SizedBox(height: 15),
                  // .photorow — photoadd pill soft, preview 72x56 + x
                  Row(
                    children: [
                      Material(
                        color: PandaColors.softBlue,
                        borderRadius: BorderRadius.circular(PandaRadius.pill),
                        child: InkWell(
                          onTap: () async {
                            final ok =
                                await attachPhotoSheet(context, 'زيد صورة');
                            if (ok && mounted) {
                              setState(() => _photo = true);
                            }
                          },
                          borderRadius: BorderRadius.circular(PandaRadius.pill),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 46),
                            padding: const EdgeInsets.symmetric(horizontal: 17),
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(PandaRadius.pill),
                              border: Border.all(
                                  color:
                                      PandaColors.sky.withValues(alpha: 0.55),
                                  width: 1.5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(PhosphorIcons.camera(),
                                    size: 20, color: PandaColors.deep),
                                const SizedBox(width: 8),
                                const Text('زيد صورة (اختياري)',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: PandaColors.deep)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 11),
                      if (_photo)
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Image.network(
                                DemoData.products.first.imageUrl,
                                width: 72,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (a, b, c) => Container(
                                  width: 72,
                                  height: 56,
                                  color: PandaColors.softBlue,
                                  child: Icon(
                                      PhosphorIcons.headphones(
                                          PhosphorIconsStyle.duotone),
                                      size: 28,
                                      color: PandaColors.deep),
                                ),
                              ),
                            ),
                            PositionedDirectional(
                              end: -8,
                              top: -8,
                              child: Material(
                                color: PandaColors.ink,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => setState(() => _photo = false),
                                  child: SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: Icon(PhosphorIcons.x(),
                                        size: 14, color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          _photo
                              ? (_editing
                                  ? 'هذي صورتك المرفقة — تقدر تحذفها أو تبدلها.'
                                  : 'انرفقت الصورة — بتظهر مع تعليقك في صفحة المتجر.')
                              : 'صورة المنتج بعد ما وصلك تقوّي تعليقك.',
                          style: const TextStyle(
                              fontSize: 11.5, height: 1.65, color: _g500),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )),
            // separate ratings — never mixed into the store rating
            step(Padding(
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 13),
              child: Row(
                children: [
                  Icon(PhosphorIcons.checkSquare(PhosphorIconsStyle.duotone),
                      size: 20, color: PandaColors.deep),
                  const SizedBox(width: 8),
                  const Text('تقييمات منفصلة (اختياري)',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          height: 1.45)),
                ],
              ),
            )),
            step(const Padding(
              padding: EdgeInsets.fromLTRB(2, 0, 2, 11),
              child: Text(
                'هذي ما تخلطش مع تقييم المتجر: المنتج والتوصيل واللي كلمك، '
                'كل واحد بروحه.',
                style: TextStyle(fontSize: 13.5, height: 1.85, color: _note),
              ),
            )),
            for (var idx = 0; idx < _separate.length; idx++)
              step(Container(
                margin: const EdgeInsets.only(bottom: 11),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(PandaRadius.lg),
                  boxShadow: _sh1,
                ),
                child: Column(
                  children: [
                    Text(_separate[idx].$1,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(_separate[idx].$2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 13.5, height: 1.85, color: _note)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var n = 1; n <= 5; n++) ...[
                          if (n > 1) const SizedBox(width: 6),
                          Semantics(
                            button: true,
                            label: '$n نجوم',
                            child: InkWell(
                              onTap: () =>
                                  setState(() => _separateStars[idx] = n),
                              customBorder: const CircleBorder(),
                              child: SizedBox(
                                width: 48,
                                height: 48,
                                child: Icon(
                                  n <= _separateStars[idx]
                                      ? PhosphorIcons.star(
                                          PhosphorIconsStyle.fill)
                                      : PhosphorIcons.star(),
                                  size: 32,
                                  color: n <= _separateStars[idx]
                                      ? PandaColors.amber
                                      : PandaColors.grey300,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              )),
            // publish — one tap (normal action), disabled until stars
            step(Opacity(
              opacity: _stars == 0 ? 0.55 : 1,
              child: Material(
                color: PandaColors.deep,
                borderRadius: BorderRadius.circular(PandaRadius.pill),
                child: InkWell(
                  onTap: _save,
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(PhosphorIcons.star(PhosphorIconsStyle.fill),
                            size: 20, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          _stars == 0
                              ? 'اختر النجوم أولاً'
                              : _editing
                                  ? 'احفظ تعديل التقييم'
                                  : 'انشر تقييم المتجر',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )),
            const SizedBox(height: 9),
            step(Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              child: InkWell(
                onTap: () => Navigator.of(context).maybePop(),
                borderRadius: BorderRadius.circular(PandaRadius.pill),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(PandaRadius.pill),
                    border: Border.all(color: PandaColors.border, width: 1.5),
                  ),
                  child: const Text('مش توا',
                      style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          height: 1.45)),
                ),
              ),
            )),
            step(const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'تقييم واحد لكل طلب مكتمل، وتقدر تعدّل تقييمك في أي وقت من '
                'صفحة المتجر. هذي معاينة — تعليقك يظهر هنا في القائمة بس.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, height: 1.85, color: _note),
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _formChip(String label, bool on, VoidCallback onTap) => Material(
        color: on ? PandaColors.ink : Colors.white,
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PandaRadius.pill),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PandaRadius.pill),
              border:
                  on ? null : Border.all(color: PandaColors.border, width: 1),
            ),
            child: Text(label,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                    color: on ? Colors.white : _g700)),
          ),
        ),
      );
}
