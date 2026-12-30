import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/motion.dart';

/// Messages list + mixed human/AI chat — matched element-by-element to the
/// approved ATLAS preview (chats + chat views) and Desing.md §7.10.
/// Hard rules: AI always labelled «AI — مش إنسان» (never a fake human),
/// AI covers the absent employee and never confirms a price — estimate
/// only, yes/no on the preliminary request only (Hold 1.8s), private
/// negotiation offers accepted by Hold with saved agreement versions,
/// phone numbers/links blocked with «[انحجب رقم أو رابط خارجي لحمايتك]»,
/// courier chat opens only after pickup, chat/payment stay in-app.
/// TODO(codex): conversations, conversation_assignments/transfers,
/// preliminary_requests hard server gate, negotiation_offers +
/// agreement_versions (db plan §mixed team).
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      _row(
        context,
        avatar: 'ي',
        title: 'يوسف — مندوب طلبك #A-1042',
        preview: 'استلمت طلبيتك ومتوجه بيها ليك',
        unread: 1,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CourierChatScreen()),
        ),
      ),
      _row(
        context,
        avatar: 'ن',
        title: 'متجر النور للإلكترونيات',
        preview: 'أحمد من فريق المتجر: تمام، نجهزلك العرض...',
        unread: 2,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
              builder: (_) => const ChatScreen(store: 'متجر النور للإلكترونيات')),
        ),
      ),
      _row(
        context,
        avatar: 'د',
        soft: true,
        title: 'دار الأناقة',
        preview: 'مساعد AI للمتجر رد عليك وانتظر تأكيد الموظف',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
              builder: (_) => const ChatScreen(store: 'دار الأناقة')),
        ),
      ),
      _row(
        context,
        icon: PhosphorIcons.headset(PhosphorIconsStyle.fill),
        deepAvatar: true,
        title: 'دعم ATLAS',
        preview: 'طلب، دفع، توصيل أو إرجاع — افتح تذكرة وردنا يوصلك هنا',
        pill: 'يرد خلال دقائق',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
              builder: (_) => const ChatScreen(store: 'دعم ATLAS')),
        ),
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      children: [
        const StaggeredEntrance(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الرسائل',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              SizedBox(height: 4),
              Text(
                'محادثاتك مع المتاجر، ومحادثة المندوب بعد ما يستلم طلبيتك — كلها داخل التطبيق بس، وبكذا اتفاقاتك محفوظة وحقك مضمون.',
                style: TextStyle(
                    fontSize: 13, height: 1.7, color: PandaColors.grey500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < rows.length; i++)
          StaggeredEntrance(index: i + 1, child: rows[i]),
        const StaggeredEntrance(
          index: 5,
          child: _SysNote(
            text:
                'الأرقام والروابط الخارجية محجوبة تلقائياً في المحادثات لحمايتك، وإتمام أي اتفاق خارج المنصة لا تضمنه المنصة.',
          ),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context, {
    String? avatar,
    IconData? icon,
    bool soft = false,
    bool deepAvatar = false,
    required String title,
    required String preview,
    int unread = 0,
    String? pill,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(PandaRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(PandaRadius.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: deepAvatar
                        ? PandaColors.deep
                        : soft
                            ? PandaColors.softBlue
                            : PandaColors.ink,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  alignment: Alignment.center,
                  child: icon != null
                      ? Icon(icon, size: 23, color: Colors.white)
                      : Text(avatar!,
                          style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: soft
                                  ? PandaColors.deep
                                  : PandaColors.sky)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              height: 1.45)),
                      Text(preview,
                          style: const TextStyle(
                              fontSize: 12,
                              height: 1.65,
                              color: PandaColors.grey500)),
                    ],
                  ),
                ),
                if (unread > 0)
                  Container(
                    constraints:
                        const BoxConstraints(minWidth: 21, minHeight: 21),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: PandaColors.badgeRed,
                      borderRadius: BorderRadius.circular(PandaRadius.pill),
                    ),
                    alignment: Alignment.center,
                    child: Text('$unread',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800)),
                  ),
                if (pill != null) _Pill(pill, sky: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, {this.sky = false, this.ok = false, this.warn = false});
  final String label;
  final bool sky;
  final bool ok;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final bg = ok
        ? PandaColors.okBg
        : warn
            ? PandaColors.warnBg
            : PandaColors.softBlue;
    final fg = ok
        ? PandaColors.success
        : warn
            ? PandaColors.warn
            : PandaColors.deep;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(PandaRadius.pill)),
      child: Text(label,
          style:
              TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: fg)),
    );
  }
}

class _SysNote extends StatelessWidget {
  const _SysNote({required this.text, this.shield = false});
  final String text;
  final bool shield;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF6E9),
        borderRadius: BorderRadius.circular(PandaRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
              shield
                  ? PhosphorIcons.shieldCheck(PhosphorIconsStyle.fill)
                  : PhosphorIcons.info(PhosphorIconsStyle.fill),
              size: 19,
              color: PandaColors.warn),
          const SizedBox(width: 9),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 13.5, height: 1.85, color: PandaColors.grey700)),
          ),
        ],
      ),
    );
  }
}

enum _Sender { me, human, ai, courier }

class _Message {
  const _Message(this.text, {required this.sender, this.who});
  final String text;
  final _Sender sender;
  final String? who;
}

/// Same contact blocking as the preview CONTACT_RE (numbers incl. Arabic
/// digits, links), plus WhatsApp diversion words.
final _contactRe = RegExp(
  r'(\+?[0-9٠-٩][0-9٠-٩\s\-]{6,}[0-9٠-٩])|(https?://)|(www\.)|(\.com|\.ly|\.net)|واتساب|whatsapp',
  caseSensitive: false,
);

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.store});

  final String store;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<_Message> _messages = [
    const _Message(
      'أهلاً بيك! السماعات متوفرة، وتقدر تختار اللون والتغليف من صفحة المنتج.',
      sender: _Sender.human,
      who: 'أحمد الشريف',
    ),
    const _Message('تمام، نبي زوز سماعات بتغليف هدية، تقدر تديرلي سعر خاص؟',
        sender: _Sender.me),
  ];
  bool _prelimAnswered = false;
  bool _offerAnswered = false;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final blocked = _contactRe.hasMatch(text);
    setState(() {
      _messages.add(_Message(
        blocked ? '[انحجب رقم أو رابط خارجي لحمايتك]' : text,
        sender: _Sender.me,
      ));
      _controller.clear();
    });
    if (blocked) {
      _toast('انحجب الرقم أو الرابط: الكلام والدفع داخل التطبيق بس، وبكذا حقك مضمون.');
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BackButton(onTap: () => Navigator.of(context).pop()),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.store,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w900)),
                        const Text(
                          'فريق مختلط: موظفون ومساعد AI موسوم بوضوح — والمساعد ما يؤكدش أي سعر، التأكيد للموظف بس',
                          style: TextStyle(
                              fontSize: 12.5,
                              height: 1.65,
                              color: PandaColors.grey500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                children: [
                  const StaggeredEntrance(index: 0, child: _TeamCard()),
                  const SizedBox(height: 12),
                  for (var i = 0; i < _messages.length; i++) ...[
                    StaggeredEntrance(
                        index: i + 1, child: _Bubble(message: _messages[i])),
                    const SizedBox(height: 11),
                  ],
                  if (!_prelimAnswered) _prelimBubble(),
                  if (_prelimAnswered && !_offerAnswered) ...[
                    const SizedBox(height: 11),
                    _offerBubble(),
                  ],
                  const SizedBox(height: 12),
                  const _SysNote(
                    shield: true,
                    text:
                        'الأرقام والروابط الخارجية محجوبة تلقائياً لحمايتك، والاتفاقات تنحفظ هنا. جرّب تكتب رقم هاتف في رسالتك وشوف الحجب.',
                  ),
                ],
              ),
            ),
            _ChatBar(
              controller: _controller,
              hint: 'اكتب رسالتك هنا...',
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }

  Widget _prelimBubble() {
    return _Bubble(
      message: const _Message('', sender: _Sender.ai, who: 'مساعد المتجر'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text.rich(
            TextSpan(children: [
              TextSpan(
                  text:
                      'أحمد مشغول توا وأنا نغطي مكانه مؤقتاً. جهزتلك '),
              TextSpan(
                  text: 'طلب مبدئي',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              TextSpan(text: ': سماعتان بتغليف هدية، والسعر '),
              TextSpan(
                  text: 'تقديري حوالي 690 د.ل بانتظار تأكيد أحمد بنفسه',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              TextSpan(text: ' — ما فيش دفع قبل تأكيده.'),
            ]),
            style: TextStyle(fontSize: 14.5, height: 1.85),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: HoldToConfirmButton(
                  label: 'نعم، كمّل الطلب المبدئي',
                  height: 54,
                  backgroundColor: PandaColors.deep,
                  onConfirmed: () {
                    setState(() => _prelimAnswered = true);
                    _toast(
                        'تمام، الطلب المبدئي ماشي لأحمد للتأكيد — ما فيش دفع قبل تأكيده بنفسه (معاينة).');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(PandaRadius.pill)),
                  ),
                  onPressed: () {
                    setState(() {
                      _prelimAnswered = true;
                      _offerAnswered = true;
                    });
                    _toast(
                        'تمام، ألغينا الطلب المبدئي. تقدر تكمل كلامك مع الفريق هنا.');
                  },
                  child: const Text('لا، شكراً',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Private negotiation offer (Desing.md §7.10): price/qty/specs/validity,
  /// accepted by Hold, every version saved as an agreement version.
  Widget _offerBubble() {
    return _Bubble(
      message: const _Message('', sender: _Sender.human, who: 'أحمد الشريف'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'رجعتلك وأكدت السعر بنفسي. هذا عرض خاص ليك داخل المحادثة: سماعتان بتغليف هدية بـ 660 د.ل بدل 690، والصلاحية لنهاية اليوم. قبولك ينحفظ كنسخة اتفاق هنا، والدفع داخل التطبيق بس.',
            style: TextStyle(fontSize: 14.5, height: 1.85),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: HoldToConfirmButton(
                  label: 'اقبل العرض الخاص',
                  height: 54,
                  backgroundColor: PandaColors.deep,
                  onConfirmed: () {
                    setState(() => _offerAnswered = true);
                    _toast(
                        'انقبل العرض وانحفظت نسخة الاتفاق في المحادثة (معاينة) — بيتحول لعرض سعر ثم طلب دفع داخل التطبيق.');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(PandaRadius.pill)),
                  ),
                  onPressed: () {
                    setState(() => _offerAnswered = true);
                    _toast(
                        'تمام، العرض الخاص ما تقبلش. تقدر تفاوض أو تكمل كلامك مع الفريق هنا.');
                  },
                  child: const Text('لا، شكراً',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(PandaRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(PhosphorIcons.usersThree(PhosphorIconsStyle.duotone),
                  size: 17, color: PandaColors.deep),
              const SizedBox(width: 7),
              const Text('فريق المتجر اللي يكلمك',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: PandaColors.grey500)),
            ],
          ),
          const SizedBox(height: 6),
          _member(
            avatar: const Text('أ',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: PandaColors.sky)),
            avatarBg: PandaColors.ink,
            name: 'أحمد الشريف',
            pill: const _Pill('موظف', ok: true),
            detail: 'قسم المبيعات · 4 سنوات خدمة موثقة · تقييم 4.9',
            status: const _Pill('مشغول توا', warn: true),
          ),
          const Divider(height: 1, color: PandaColors.grey100),
          _member(
            avatar: Icon(PhosphorIcons.robot(PhosphorIconsStyle.fill),
                size: 23, color: Colors.white),
            avatarBg: PandaColors.deep,
            name: 'مساعد المتجر',
            pill: const _Pill('AI', sky: true),
            detail: 'وظيفته الرد والمساعدة · مفعّل منذ مارس 2026 · تقييم 4.7',
            status: const _Pill('يغطي غياب الموظف', sky: true),
          ),
        ],
      ),
    );
  }

  Widget _member({
    required Widget avatar,
    required Color avatarBg,
    required String name,
    required Widget pill,
    required String detail,
    required Widget status,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: avatarBg, borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.center,
            child: avatar,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(name,
                          style: const TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 6),
                    pill,
                  ],
                ),
                Text(detail,
                    style: const TextStyle(
                        fontSize: 13,
                        height: 1.65,
                        color: Color(0xFF405767))),
              ],
            ),
          ),
          const SizedBox(width: 8),
          status,
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, this.child});
  final _Message message;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final mine = message.sender == _Sender.me;
    final ai = message.sender == _Sender.ai;
    return Align(
      alignment:
          mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.86),
        child: Column(
          crossAxisAlignment:
              mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (message.who != null) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message.who!,
                      style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: PandaColors.grey500)),
                  const SizedBox(width: 6),
                  if (ai)
                    const _Pill('AI — مش إنسان', sky: true)
                  else if (message.sender == _Sender.courier)
                    const _Pill('استلم الطلبية', ok: true)
                  else
                    const _Pill('موظف', ok: true),
                ],
              ),
              const SizedBox(height: 5),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: mine
                    ? PandaColors.ink
                    : ai
                        ? PandaColors.softBlue
                        : Colors.white,
                border: ai
                    ? Border.all(color: PandaColors.border)
                    : null,
                borderRadius: BorderRadiusDirectional.only(
                  topStart: Radius.circular(mine ? 18 : 6),
                  topEnd: Radius.circular(mine ? 6 : 18),
                  bottomStart: const Radius.circular(18),
                  bottomEnd: const Radius.circular(18),
                ),
              ),
              child: child ??
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 1.85,
                      color: mine ? Colors.white : PandaColors.ink,
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(PhosphorIcons.arrowRight(), size: 20),
        ),
      ),
    );
  }
}

class _ChatBar extends StatelessWidget {
  const _ChatBar({
    required this.controller,
    required this.hint,
    required this.onSend,
  });
  final TextEditingController controller;
  final String hint;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(PandaRadius.pill),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: hint,
                    border: InputBorder.none,
                    contentPadding:
                        const EdgeInsetsDirectional.only(start: 13),
                  ),
                  style: const TextStyle(fontSize: 14),
                  onSubmitted: (_) => onSend(),
                ),
              ),
              Material(
                color: PandaColors.ink,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onSend,
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: Transform.flip(
                      flipX: true,
                      child: Icon(
                          PhosphorIcons.paperPlaneRight(
                              PhosphorIconsStyle.fill),
                          size: 19,
                          color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Courier chat — opens only after pickup (preview courier-chat view).
class CourierChatScreen extends StatefulWidget {
  const CourierChatScreen({super.key});

  @override
  State<CourierChatScreen> createState() => _CourierChatScreenState();
}

class _CourierChatScreenState extends State<CourierChatScreen> {
  final _controller = TextEditingController();
  final List<_Message> _messages = [
    const _Message(
      'أهلاً بيك، أنا يوسف. استلمت طلبيتك من متجر النور ومتوجه بيها ليك توا. لو في أي ملاحظة على العنوان قولّي هنا.',
      sender: _Sender.courier,
      who: 'يوسف — المندوب',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sendText(String text) {
    final blocked = _contactRe.hasMatch(text);
    setState(() {
      _messages.add(_Message(
        blocked ? '[انحجب رقم أو رابط خارجي لحمايتك]' : text,
        sender: _Sender.me,
      ));
    });
    if (blocked) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'انحجب الرقم أو الرابط: الكلام والدفع داخل التطبيق بس، وبكذا حقك مضمون.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PandaColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BackButton(onTap: () => Navigator.of(context).pop()),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('محادثة المندوب',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w900)),
                        Text(
                          'طلب #A-1042 · التواصل مفتوح لأن المندوب استلم طلبيتك من المتجر',
                          style: TextStyle(
                              fontSize: 12.5,
                              height: 1.65,
                              color: PandaColors.grey500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(PandaRadius.lg),
                ),
                child: Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: PandaColors.ink,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: const Text('ي',
                              style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                  color: PandaColors.sky)),
                        ),
                        PositionedDirectional(
                          end: -4,
                          bottom: -4,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: PandaColors.deep,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                                PhosphorIcons.moped(
                                    PhosphorIconsStyle.fill),
                                size: 13,
                                color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('يوسف بن عمر',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800)),
                              SizedBox(width: 6),
                              _Pill('مندوبك', ok: true),
                            ],
                          ),
                          Text('تقييم 4.9 · دراجة توصيل زرقاء · في الطريق إليك',
                              style: TextStyle(
                                  fontSize: 12,
                                  height: 1.65,
                                  color: PandaColors.grey500)),
                        ],
                      ),
                    ),
                    Material(
                      color: PandaColors.deep,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () =>
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'يتصل داخل التطبيق — رقمك ورقمه ما يظهروش (معاينة).'))),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                              PhosphorIcons.phone(PhosphorIconsStyle.fill),
                              size: 20,
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                children: [
                  for (var i = 0; i < _messages.length; i++) ...[
                    StaggeredEntrance(
                        index: i, child: _Bubble(message: _messages[i])),
                    const SizedBox(height: 11),
                  ],
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _quick(PhosphorIcons.mapPin(PhosphorIconsStyle.duotone),
                          'وين وصلت؟'),
                      _quick(PhosphorIcons.house(PhosphorIconsStyle.duotone),
                          'نبعثلك العنوان'),
                      _quick(PhosphorIcons.phone(PhosphorIconsStyle.duotone),
                          'اتصل لما توصل'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _SysNote(
                    shield: true,
                    text:
                        'المراسلة والمكالمة داخل التطبيق بس: رقمك ورقم المندوب ما يظهروش لبعضكم، والأرقام والروابط الخارجية محجوبة تلقائياً. جرّب تكتب رقم هاتف وشوف الحجب.',
                  ),
                ],
              ),
            ),
            _ChatBar(
              controller: _controller,
              hint: 'اكتب رسالتك للمندوب...',
              onSend: () {
                final text = _controller.text.trim();
                if (text.isEmpty) return;
                _controller.clear();
                _sendText(text);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _quick(IconData icon, String label) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PandaRadius.pill)),
      ),
      onPressed: () => _sendText(label),
      icon: Icon(icon, size: 17, color: PandaColors.deep),
      label: Text(label,
          style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: PandaColors.grey700)),
    );
  }
}
