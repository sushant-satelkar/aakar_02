import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// 🟦 Block Designs Game — recreate the shown block pattern, 20 pts per design
class BlockDesignsGame extends StatefulWidget {
  const BlockDesignsGame({super.key});
  @override
  State<BlockDesignsGame> createState() => _BlockDesignsGameState();
}

class _BlockDesignsGameState extends State<BlockDesignsGame> {
  static const _size = 4; // 4×4 grid
  static const _designs = [
    [1,0,1,0, 0,1,0,1, 1,0,1,0, 0,1,0,1], // checkerboard
    [1,1,0,0, 1,1,0,0, 0,0,1,1, 0,0,1,1], // quadrant
    [0,1,1,1, 1,0,1,1, 1,1,0,1, 1,1,1,0], // diagonal holes
    [1,0,0,1, 0,1,1,0, 0,1,1,0, 1,0,0,1], // X pattern
  ];

  int _round = 0;
  List<bool> _userGrid = List.filled(_size * _size, false);
  bool _checked = false;
  bool _correct = false;

  void _resetGrid() {
    setState(() {
      _userGrid = List.filled(_size * _size, false);
      _checked = false; _correct = false;
    });
  }

  void _check() {
    final target = _designs[_round];
    bool match = true;
    for (int i = 0; i < _size * _size; i++) {
      if ((_userGrid[i] ? 1 : 0) != target[i]) { match = false; break; }
    }
    setState(() { _checked = true; _correct = match; });
  }

  @override
  Widget build(BuildContext context) {
    final target = _designs[_round];
    return BasicGameShell(
      gameTitle: 'Block Designs',
      gameEmoji: '🟦',
      pointsPerCorrect: 20,
      accentColor: const Color(0xFFF97316),
      gameContent: (ctx, onCorrect, onGameOver) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Text('Recreate the pattern!',
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF374151))),
            Text('Design ${_round + 1} / ${_designs.length}',
                style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: Column(children: [
                Text('Target', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: const Color(0xFF6B7280))),
                const SizedBox(height: 8),
                _buildGrid(target.map((v) => v == 1).toList(), readOnly: true),
              ])),
              const SizedBox(width: 16),
              Expanded(child: Column(children: [
                Text('Your Design', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: const Color(0xFF6B7280))),
                const SizedBox(height: 8),
                _buildGrid(_userGrid, readOnly: false),
              ])),
            ]),
            const SizedBox(height: 20),
            if (_checked)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _correct ? const Color(0xFF10B981).withValues(alpha: 0.1) : const Color(0xFFEF4444).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(_correct ? '✅ Perfect match! +20 pts' : '❌ Not quite! Try again.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700,
                        color: _correct ? const Color(0xFF10B981) : const Color(0xFFEF4444))),
              ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: _resetGrid,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFF97316)),
                  foregroundColor: const Color(0xFFF97316),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text('Clear', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
              )),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(
                onPressed: _checked && _correct ? () {
                  onCorrect(20, accuracy: 100);
                  setState(() {
                    if (_round < _designs.length - 1) { _round++; _resetGrid(); } else { onGameOver(); }
                  });
                } : (!_checked ? _check : _resetGrid),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF97316), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  _checked && _correct ? (_round < _designs.length - 1 ? 'Next ➜' : 'Finish!') :
                  (_checked ? 'Try Again' : 'Check'),
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
              )),
            ]),
          ]),
        );
      },
    );
  }

  Widget _buildGrid(List<bool> grid, {required bool readOnly}) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _size, crossAxisSpacing: 3, mainAxisSpacing: 3),
      itemCount: _size * _size,
      itemBuilder: (_, i) {
        final filled = grid[i];
        return GestureDetector(
          onTap: readOnly ? null : () => setState(() => _userGrid[i] = !_userGrid[i]),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: filled
                  ? (readOnly ? const Color(0xFFF97316) : const Color(0xFFF97316).withValues(alpha: 0.8))
                  : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: readOnly ? Colors.transparent : const Color(0xFFF97316).withValues(alpha: 0.2)),
            ),
          ),
        );
      },
    );
  }
}
