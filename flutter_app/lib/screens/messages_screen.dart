import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';
import '../widgets/motion.dart';

/// Messages list + mixed human/AI chat.
/// Hard rules shown in UI: AI is always labelled as an assistant (never a
/// fake human), AI price is an estimate awaiting human confirmation,
/// yes/no confirms the preliminary request only, phone numbers and links
/// are blocked, chat/payment stay in-app.
/// TODO(codex): conversations, conversation_assignments/transfers,
/// preliminary_requests with the hard server gate before any quote or
/// payment request (db plan §mixed team).
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      children: [
        Text('الرسائل', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        const Text(
          'الكلام والدفع داخل التطبيق بس، باش طلبك يقعد محمي.',
          style: TextStyle(color: PandaColors.mutedText),
        ),
        const SizedBox(height: 14),
        _conversationTile(
          context,
          store: 'متجر التقنية',
          preview: 'مساعد المتجر الذكي: السعر التقديري بانتظار تأكيد الموظف',
          unread: 2,
          ai: true,
        ),
        _conversationTile(
          context,
          store: 'ليبيا ستور',
          preview: 'أحمد من ليبيا ستور: طلبك جاهز عند المتجر والمندوب في الطريق يستلمه',
          unread: 0,
          ai: false,
        ),
        _conversationTile(
          context,
          store: 'دعم PANDA',
          preview: 'أي مشكلة في طلبك؟ احنا هنا',
          unread: 0,
          ai: false,
        ),
      ],
    );
  }

  Widget _conversationTile(
    BuildContext context, {
    required String store,
    required String preview,
    required int unread,
    required bool ai,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: PandaColors.softBlue,
          child: Icon(
            ai ? PhosphorIcons.robot() : PhosphorIcons.storefront(),
            color: PandaColors.deep,
          ),
        ),
        title: Row(
          children: [
            Expanded(child: Text(store)),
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
        subtitle: Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: unread > 0
            ? Badge(
                label: Text('$unread'),
                backgroundColor: PandaColors.badgeRed,
              )
            : null,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => ChatScreen(store: store)),
        ),
      ),
    );
  }
}

class _Message {
  const _Message(this.text, {required this.mine, this.blocked = false});
  final String text;
  final bool mine;
  final bool blocked;
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.store});

  final String store;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final List<_Message> _messages = [
    const _Message(
      'أهلاً بيك في متجر التقنية. أنا مساعد المتجر الذكي، '
      'نقدر ناخد طلبك ونجهزه لين يأكد الموظف السعر النهائي.',
      mine: false,
    ),
    const _Message('نبي سماعات بعزل ضوضاء، كم تكلف مع التوصيل لطرابلس؟',
        mine: true),
    const _Message(
      'السعر التقديري 145 د.ل + التوصيل، وهذا تقدير بانتظار تأكيد '
      'الموظف البشري. تحب نثبت طلب مبدئي بالتفاصيل هذي؟',
      mine: false,
    ),
  ];
  bool _preliminaryAnswered = false;

  static final _phoneOrLink = RegExp(
    r'(\+?218|0)?\s?9\d[\s-]?\d{3}[\s-]?\d{4}|https?://|www\.|\.com|\.ly|واتساب|whatsapp',
    caseSensitive: false,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      if (_phoneOrLink.hasMatch(text)) {
        _messages.add(const _Message('[رسالة محجوبة]',
            mine: true, blocked: true));
        _messages.add(const _Message(
          'حجبنا الرسالة لأن فيها رقم أو رابط خارجي. الكلام والدفع داخل '
          'التطبيق يحمي طلبك ويخليك تقدر تشتكي وتسترجع لو صارت مشكلة. '
          'إتمام الطلب برا المنصة ما تضمناش المنصة.',
          mine: false,
        ));
      } else {
        _messages.add(_Message(text, mine: true));
      }
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.store),
            const Text('مساعد ذكي + فريق المتجر',
                style: TextStyle(fontSize: 12, color: PandaColors.mutedText)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_preliminaryAnswered ? 0 : 1),
              itemBuilder: (context, i) {
                if (i == _messages.length) return _preliminaryCard(context);
                final m = _messages[i];
                return Align(
                  alignment:
                      m.mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      color: m.blocked
                          ? const Color(0xFFFFEBEE)
                          : m.mine
                              ? PandaColors.ink
                              : Colors.white,
                      borderRadius: BorderRadius.circular(PandaRadius.md),
                    ),
                    child: Text(
                      m.text,
                      style: TextStyle(
                        color: m.mine && !m.blocked
                            ? Colors.white
                            : PandaColors.ink,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'اكتب رسالتك داخل التطبيق...',
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'ابعت',
                    onPressed: _send,
                    icon: Icon(PhosphorIcons.paperPlaneRight()),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _preliminaryCard(BuildContext context) {
    return Card(
      color: PandaColors.softBlue,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(PhosphorIcons.robot(), color: PandaColors.deep),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('طلب مبدئي — السعر تقديري',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'موافقتك هنا على الطلب المبدئي بس، مش على السعر. '
              'الموظف البشري يأكد السعر النهائي قبل أي دفع.',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  // Hold-to-confirm; yes = preliminary only, never price.
                  child: HoldToConfirmButton(
                    label: 'نعم، ثبت الطلب',
                    onConfirmed: () => setState(() {
                      _preliminaryAnswered = true;
                      _messages.add(const _Message(
                        'تمام، ثبتنا الطلب المبدئي. الموظف يأكد السعر '
                        'النهائي ويرجعلك هنا.',
                        mine: false,
                      ));
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        setState(() => _preliminaryAnswered = true),
                    child: const Text('لا، شكراً'),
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
