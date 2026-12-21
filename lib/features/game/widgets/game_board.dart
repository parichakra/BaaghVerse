import 'package:flutter/material.dart';
import '../engine/game_engine.dart';

class GameBoard extends StatelessWidget {
  const GameBoard({super.key, required this.game, this.selected, required this.onTap});
  final GameState game;
  final int? selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(builder: (context, box) {
          final cell = box.maxWidth / 5;
          final targets = {
            for (final m in game.legalMoves)
              if (game.placing || m.from == selected) m.to
          };
          return ColoredBox(
            color: const Color(0xFFC69A5B),
            child: CustomPaint(
              painter: _Lines(),
              child: GridView.count(
                crossAxisCount: 5,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < 25; i++)
                    Semantics(
                      button: true,
                      label: 'Row ${i ~/ 5 + 1}, column ${i % 5 + 1}, '
                          '${game.board[i]?.name ?? "empty"}',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(i),
                        child: Center(child: _point(i, cell, targets.contains(i))),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      );

  Widget _point(int i, double cell, bool target) {
    final piece = game.board[i];
    if (piece == null) {
      return target
          ? CircleAvatar(radius: cell * .12, backgroundColor: const Color(0x9924352A))
          : const SizedBox.shrink();
    }
    final tiger = piece == Piece.tiger;
    return Container(
      width: cell * .7,
      height: cell * .7,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tiger ? const Color(0xFF30251C) : const Color(0xFFF4E9D5),
        border: Border.all(
            width: i == selected ? 4 : 1,
            color: i == selected ? Colors.white : const Color(0xFF30251C)),
      ),
      child: Text(tiger ? '🐅' : '🐐', style: TextStyle(fontSize: cell * .36)),
    );
  }
}

class _Lines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 5;
    Offset at(int i) => Offset((i % 5 + .5) * cell, (i ~/ 5 + .5) * cell);
    final paint = Paint()
      ..color = const Color(0xFF30251C)
      ..strokeWidth = 2;
    for (var a = 0; a < 25; a++) {
      for (var b = a + 1; b < 25; b++) {
        if (connected(a, b)) canvas.drawLine(at(a), at(b), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Lines old) => false;
}
