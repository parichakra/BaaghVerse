import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/link.dart';
import '../../chat/chat_panel.dart';
import '../engine/game_engine.dart';
import '../providers/game_controller.dart';
import '../widgets/game_board.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:game, :selected) = ref.watch(gameProvider);
    final controller = ref.read(gameProvider.notifier);
    final link = ref.watch(linkProvider);
    final winner = game.winner;
    var status = winner != null
        ? (winner == Piece.tiger ? 'Tigers win' : 'Goats win')
        : game.turn == Piece.tiger
            ? 'Tiger: move or capture'
            : game.placing ? 'Goat: place a goat' : 'Goat: move a goat';
    if (link.host != null && winner == null && game.turn != link.side) {
      status = 'Waiting for opponent';
    }
    if (link.host != null && !link.connected) status = link.message;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) link.leave();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('बाघ चाल'), actions: [
          if (link.host != null)
            IconButton(
              tooltip: 'Chat',
              icon: Badge(
                isLabelVisible: link.unread > 0,
                label: Text('${link.unread}'),
                child: const Icon(Icons.chat),
              ),
              onPressed: () {
                link.openChat(true);
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  barrierColor: Colors.black26,
                  builder: (_) => const ChatPanel(),
                ).whenComplete(() => link.openChat(false));
              },
            ),
        ]),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Text('Goats to place: ${totalGoats - game.placed}    '
                  'Captured: ${game.captured} of $goatsToWin'),
              Expanded(
                child: Center(
                  child: GameBoard(
                      game: game, selected: selected, onTap: controller.tap),
                ),
              ),
              Text(status, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (link.host != false)
                FilledButton(
                  onPressed: controller.restart,
                  child: Text(winner != null ? 'Rematch' : 'Restart'),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
