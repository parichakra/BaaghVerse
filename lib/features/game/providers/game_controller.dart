import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/link.dart';
import '../engine/game_engine.dart';

typedef Session = ({GameState game, int? selected});

class GameController extends Notifier<Session> {
  @override
  Session build() => (game: GameState.initial(), selected: null);

  void tap(int i) {
    final game = state.game;
    final link = ref.read(linkProvider);
    if (link.host != null && (!link.connected || game.turn != link.side)) return;
    final move = Move(i, from: game.placing ? null : state.selected);
    if ((game.placing || state.selected != null) &&
        game.legalMoves.contains(move)) {
      if (link.host == false) {
        link.send({
          'type': 'MOVE_INTENT',
          'gameId': link.gameId,
          'sequence': game.sequence,
          'from': move.from,
          'to': move.to,
        });
        state = (game: game, selected: null);
      } else {
        play(move);
        link.sync();
      }
    } else if (!game.placing && game.board[i] == game.turn) {
      state = (game: game, selected: i);
    }
  }

  void play(Move move) {
    if (state.game.legalMoves.contains(move)) load(state.game.apply(move));
  }

  void load(GameState game) => state = (game: game, selected: null);

  void reset() => load(GameState.initial());

  void restart() {
    final link = ref.read(linkProvider);
    if (link.host == true) link.gameId = '${DateTime.now().microsecondsSinceEpoch}';
    reset();
    link.sync();
  }
}

final gameProvider =
    NotifierProvider<GameController, Session>(GameController.new);
