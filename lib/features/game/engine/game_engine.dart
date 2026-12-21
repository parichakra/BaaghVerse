/// Pure Dart: no Flutter or networking imports.
enum Piece { tiger, goat }

/// true: traditional board. false: only the two corner-to-corner diagonals.
const traditionalDiagonals = true;
const totalGoats = 20, goatsToWin = 5;

bool connected(int a, int b) {
  final ar = a ~/ 5, ac = a % 5, br = b ~/ 5, bc = b % 5;
  final dr = (ar - br).abs(), dc = (ac - bc).abs();
  if (dr + dc == 1) return true;
  if (dr != 1 || dc != 1) return false;
  if (traditionalDiagonals) return (ar + ac).isEven;
  return (ar == ac && br == bc) || (ar + ac == 4 && br + bc == 4);
}

class Move {
  const Move(this.to, {this.from});
  final int? from; // null = placing a new goat
  final int to;
  @override
  bool operator ==(Object other) =>
      other is Move && other.from == from && other.to == to;
  @override
  int get hashCode => Object.hash(from, to);
}

class GameState {
  const GameState({required this.board, this.turn = Piece.goat,
      this.placed = 0, this.captured = 0, this.sequence = 0});

  factory GameState.initial() => GameState(board: List.generate(
      25, (i) => const [0, 4, 20, 24].contains(i) ? Piece.tiger : null));

  final List<Piece?> board;
  final Piece turn;
  final int placed, captured, sequence;

  bool get placing => turn == Piece.goat && placed < totalGoats;

  Piece? get winner {
    if (captured >= goatsToWin) return Piece.tiger;
    if (_moves().isNotEmpty) return null;
    return turn == Piece.tiger ? Piece.goat : Piece.tiger;
  }

  List<Move> get legalMoves => winner == null ? _moves() : const [];

  List<Move> _moves() {
    final empty = [for (var i = 0; i < 25; i++) if (board[i] == null) i];
    if (placing) return [for (final i in empty) Move(i)];
    return [
      for (var from = 0; from < 25; from++)
        if (board[from] == turn)
          for (final to in empty)
            if (connected(from, to) || _jumped(from, to) != null)
              Move(to, from: from),
    ];
  }

  /// Index of the goat a tiger would capture going from [from] to [to].
  int? _jumped(int from, int to) {
    if (turn != Piece.tiger) return null;
    final dr = to ~/ 5 - from ~/ 5, dc = to % 5 - from % 5;
    if (![0, 2].contains(dr.abs()) || ![0, 2].contains(dc.abs())) return null;
    if (dr == 0 && dc == 0) return null;
    final mid = (from + to) ~/ 2;
    return board[mid] == Piece.goat && connected(from, mid) && connected(mid, to)
        ? mid
        : null;
  }

  GameState apply(Move move) {
    if (!legalMoves.contains(move)) throw ArgumentError('Illegal move');
    final next = [...board];
    final from = move.from;
    var eaten = 0;
    if (from != null) {
      final mid = _jumped(from, move.to);
      if (mid != null) {
        next[mid] = null;
        eaten = 1;
      }
      next[from] = null;
    }
    next[move.to] = turn;
    return GameState(
      board: next,
      turn: turn == Piece.goat ? Piece.tiger : Piece.goat,
      placed: placed + (from == null ? 1 : 0),
      captured: captured + eaten,
      sequence: sequence + 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'currentTurn': turn.name,
        'goatsPlaced': placed,
        'goatsCaptured': captured,
        'sequence': sequence,
        'board': [for (final p in board) p?.name ?? 'empty'],
      };

  factory GameState.fromJson(Map<String, dynamic> j) => GameState(
        turn: Piece.values.byName(j['currentTurn'] as String),
        placed: j['goatsPlaced'] as int,
        captured: j['goatsCaptured'] as int,
        sequence: j['sequence'] as int,
        board: [
          for (final s in j['board'] as List)
            s == 'empty' ? null : Piece.values.byName(s as String)
        ],
      );
}
