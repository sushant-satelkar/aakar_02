import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// 🟩 Puzzle with Square Border Frame — place pieces into the framed grid, 20 pts per puzzle
class PuzzleFrameGame extends StatefulWidget {
  const PuzzleFrameGame({super.key});
  @override
  State<PuzzleFrameGame> createState() => _PuzzleFrameGameState();
}

class _PuzzleFrameGameState extends State<PuzzleFrameGame> {
  static const _size = 3; // 3×3
  static const _pieceEmojis = <List<String>>[
    ['🌸','🌼','🌻'],
    ['🦋','🐝','🌈'],
    ['⭐','🌙','☀️'],
  ];

  int _puzzle = 0;
  List<String> _pieces = [];
  List<String?> _slots = [];
  final _rng = Random();

  @override
  void initState() {
    super.initState();
    _setupPuzzle();
  }

  void _setupPuzzle() {
    final all = <String>[];
    for (final row in _pieceEmojis[_puzzle % _pieceEmojis.length]) {
      all.add(row); // row is String since inner list is List<String>
    }
    _pieces = all.toList()..shuffle(_rng);
    _slots = List.filled(_size * _size, null);
  }

  bool get _isSolved {
    final innerList = _pieceEmojis[_puzzle % _pieceEmojis.length];
    final target = <String>[...innerList];
    for (int i = 0; i < _slots.length; i++) {
      if (_slots[i] != target[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return BasicGameShell(
      gameTitle: 'Puzzle Frame',
      gameEmoji: '🟩',
      pointsPerCorrect: 20,
      accentColor: const Color(0xFF7C3AED),
      gameContent: (ctx, onCorrect, onGameOver) {
        final target = <String>[..._pieceEmojis[_puzzle % _pieceEmojis.length]];
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Text('Place pieces into the frame!',
                style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.w700, color: const Color(0xFF374151))),
            Text('Puzzle ${_puzzle + 1} / 3',
                style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
            const SizedBox(height: 20),
            // Bordered frame grid (target)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF7C3AED), width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _size, crossAxisSpacing: 4, mainAxisSpacing: 4),
                itemCount: _size * _size,
                itemBuilder: (_, i) {
                  final slotVal = _slots[i];
                  final isCorrect = slotVal == target[i];
                  return DragTarget<String>(
                    onAcceptWithDetails: (details) => setState(() {
                      final piece = details.data;
                      // remove from other slot if exists
                      final oldIdx = _slots.indexOf(piece);
                      if (oldIdx >= 0) _slots[oldIdx] = null;
                      // put back the displaced piece
                      final displaced = _slots[i];
                      _slots[i] = piece;
                      if (displaced != null) _pieces.add(displaced);
                      _pieces.remove(piece);
                    }),
                    builder: (_, __, ___) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: slotVal == null ? const Color(0xFFF3F4F6) :
                               isCorrect ? const Color(0xFF10B981).withValues(alpha: 0.15) :
                               const Color(0xFFEF4444).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: slotVal == null ? const Color(0xFF7C3AED).withValues(alpha: 0.3) :
                                 isCorrect ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                      child: Center(child: slotVal != null
                          ? Draggable<String>(
                              data: slotVal,
                              feedback: Text(slotVal, style: const TextStyle(fontSize: 30)),
                              childWhenDragging: const SizedBox(),
                              child: Text(slotVal, style: const TextStyle(fontSize: 30)))
                          : const Text('?', style: TextStyle(fontSize: 22, color: Color(0xFF9CA3AF)))),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Text('Available Pieces', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: const Color(0xFF6B7280))),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12, runSpacing: 12,
              alignment: WrapAlignment.center,
              children: _pieces.map((p) => Draggable<String>(
                data: p,
                feedback: Text(p, style: const TextStyle(fontSize: 36)),
                childWhenDragging: Opacity(opacity: 0.3, child: _pieceChip(p)),
                child: _pieceChip(p),
              )).toList(),
            ),
            const SizedBox(height: 24),
            if (_isSolved) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text('🎉 Puzzle Complete! +20 pts',
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF10B981))),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  onCorrect(20, accuracy: 100);
                  setState(() {
                    if (_puzzle < 2) { _puzzle++; _setupPuzzle(); } else { onGameOver(); }
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                ),
                child: Text(_puzzle < 2 ? 'Next Puzzle ➜' : 'Finish! 🎉',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ],
          ]),
        );
      },
    );
  }

  Widget _pieceChip(String emoji) {
    return Container(
      width: 60, height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.4)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6)],
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 30))),
    );
  }
}
