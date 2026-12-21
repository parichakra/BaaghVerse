import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/link.dart';

const _quick = [
  'Good move!', 'Your turn!', 'Well played!', 'Interesting move!', "Let's rematch!",
];

class ChatPanel extends ConsumerStatefulWidget {
  const ChatPanel({super.key});

  @override
  ConsumerState<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends ConsumerState<ChatPanel> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final link = ref.read(linkProvider);
    if (!link.connected) return;
    link.sendChat(_input.text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final link = ref.watch(linkProvider);
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SafeArea(
        child: SizedBox(
          height: (media.size.height - keyboard) * .5,
          child: Column(children: [
            Expanded(
              // Reversed, so the newest message stays in view.
              child: ListView(reverse: true, children: [
                for (final m in link.chat.reversed)
                  ListTile(
                    dense: true,
                    title: Text(m.text,
                        textAlign: m.mine ? TextAlign.right : TextAlign.left),
                    subtitle: Text(
                        '${m.sender}  ${TimeOfDay.fromDateTime(m.time).format(context)}',
                        textAlign: m.mine ? TextAlign.right : TextAlign.left),
                  ),
              ]),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final q in _quick)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ActionChip(
                        label: Text(q),
                        onPressed: link.connected ? () => link.sendChat(q) : null),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                controller: _input,
                enabled: link.connected,
                maxLength: maxChat,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: link.connected ? 'Message' : 'Opponent disconnected',
                  suffixIcon: IconButton(
                      tooltip: 'Send',
                      icon: const Icon(Icons.send),
                      onPressed: _send),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
