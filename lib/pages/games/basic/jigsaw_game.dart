import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// 🧩 Jigsaw Game — slide tiles to complete the picture, 20 pts per puzzle
///
/// A 3×3 sliding puzzle (8 tiles + 1 blank space).
class JigsawGame extends StatefulWidget {
  const JigsawGame({super.key});
  @override
  State<JigsawGame> createState() => _JigsawGameState();
}

class _JigsawGameState extends State<JigsawGame> {
  static const _size = 3; // 3×3 grid
  static final _emojis = ['🌈','⭐','🌙','🌸','🎈','🦋','🐬','🦁'];
  final _rng = Random();
  List<int> _tiles = [];
  int _puzzle = 0;
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    _shuffle();
  }

  void _shuffle() {
    _tiles = List.generate(_size * _size, (i) => i)..shuffle(_rng);
    while (_isSolved()) _tiles.shuffle(_rng);
    _solved = false;
  }

  bool _isSolved() {
    for (int i = 0; i < _tiles.length; i++) {
      if (_tiles[i] != i) return false;
    }
    return true;
  }

  void _tap(int tileIndex) {
    final blank = _tiles.indexOf(_size * _size - 1);
    final row = tileIndex ~/ _size, col = tileIndex % _size;
    final br = blank ~/ _size, bc = blank % _size;
    final adjacent = (row == br && (col - bc).abs() == 1) ||
        (col == bc && (row - br).abs() == 1);
    if (!adjacent) return;
    setState(() {
      _tiles[blank] = _tiles[tileIndex];
      _tiles[tileIndex] = _size * _size - 1;
      _solved = _isSolved();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BasicGameShell(
      gameTitle: 'Jigsaw Puzzle',
      gameEmoji: '🧩',
      pointsPerCorrect: 20,
      accentColor: const Color(0xFF3B82F6),
      gameContent: (ctx, onCorrect, onGameOver) {
        return Column(children: [
          const SizedBox(height: 16),
          Text('Slide tiles to solve!',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF374151))),
          Text('Puzzle ${_puzzle + 1} / 3',
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _size, crossAxisSpacing: 4, mainAxisSpacing: 4),
                itemCount: _size * _size,
                itemBuilder: (_, i) {
                  final v = _tiles[i];
                  final isBlank = v == _size * _size - 1;
                  return GestureDetector(
                    onTap: () => _tap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: isBlank ? const Color(0xFFF3F4F6) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isBlank ? Colors.transparent : const Color(0xFF3B82F6).withValues(alpha: 0.3),
                        ),
                        boxShadow: isBlank ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 4)],
                      ),
                      child: isBlank ? null : Center(child: Text(
                          _emojis[v % _emojis.length],
                          style: const TextStyle(fontSize: 36))),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (_solved) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text('🎉 Puzzle Solved! +20 pts',
                  style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF10B981))),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                onCorrect(20, accuracy: 100);
                setState(() {
                  if (_puzzle < 2) { _puzzle++; _shuffle(); } else { onGameOver(); }
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6), foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              child: Text(_puzzle < 2 ? 'Next Puzzle ➜' : 'Finish!',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ] else
            TextButton.icon(
              onPressed: () => setState(_shuffle),
              icon: const Icon(Icons.shuffle_rounded),
              label: Text('Shuffle', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
              style: TextButton.styleFrom(foregroundColor: const Color(0xFF3B82F6)),
            ),
        ]);
      },
    );
  }
}
