import 'package:baag_chaal/features/game/engine/game_engine.dart';
import 'package:flutter_test/flutter_test.dart';

GameState make(Map<int, Piece> pieces, Piece turn, {int placed = 20, int captured = 0}) =>
    GameState(board: List.generate(25, (i) => pieces[i]),
        turn: turn, placed: placed, captured: captured);

void main() {
  test('initial position', () {
    final s = GameState.initial();
    expect(s.board.where((p) => p == Piece.tiger).length, 4);
    expect(s.legalMoves.length, 21);
  });

  test('tiger captures in a straight line', () {
    final s = make({0: Piece.tiger, 1: Piece.goat}, Piece.tiger)
        .apply(const Move(2, from: 0));
    expect(s.board[1], isNull);
    expect(s.captured, 1);
  });

  test('no diagonal from an odd point', () => expect(connected(1, 5), isFalse));

  test('goats cannot move while placing', () {
    expect(() => make({1: Piece.goat}, Piece.goat, placed: 1)
        .apply(const Move(2, from: 1)), throwsArgumentError);
  });

  test('fifth capture wins', () {
    final s = make({0: Piece.tiger, 1: Piece.goat}, Piece.tiger, captured: 4)
        .apply(const Move(2, from: 0));
    expect(s.winner, Piece.tiger);
    expect(s.legalMoves, isEmpty);
  });

  test('trapped tiger means goats win', () {
    final goats = {for (final i in [1, 2, 5, 10, 6, 12]) i: Piece.goat};
    expect(make({0: Piece.tiger, ...goats}, Piece.tiger).winner, Piece.goat);
  });

  test('state survives JSON', () {
    final s = GameState.initial().apply(const Move(12));
    expect(GameState.fromJson(s.toJson()).toJson(), s.toJson());
  });
}
