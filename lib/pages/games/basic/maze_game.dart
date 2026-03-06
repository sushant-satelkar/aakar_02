import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// 🌀 Maze Game — navigate the dot to the exit, 15 pts per maze
class MazeGame extends StatefulWidget {
  const MazeGame({super.key});
  @override
  State<MazeGame> createState() => _MazeGameState();
}

class _MazeGameState extends State<MazeGame> {
  static const _cols = 7, _rows = 7;
  // 0 = path, 1 = wall
  static const _mazes = [
    [
      [0,1,0,0,0,1,0],
      [0,1,0,1,0,1,0],
      [0,0,0,1,0,0,0],
      [1,1,0,1,1,1,0],
      [0,0,0,0,0,1,0],
      [0,1,1,1,0,1,0],
      [0,0,0,0,0,0,0],
    ],
    [
      [0,0,0,1,0,0,0],
      [1,1,0,1,0,1,0],
      [0,0,0,0,0,1,0],
      [0,1,1,1,1,1,0],
      [0,0,0,0,0,0,0],
      [1,1,0,1,1,0,1],
      [0,0,0,0,0,0,0],
    ],
  ];

  int _mazeIndex = 0;
  int _px = 0, _py = 0; // player position
  bool _won = false;

  void _move(int dx, int dy) {
    if (_won) return;
    final nx = _px + dx, ny = _py + dy;
    if (nx < 0 || nx >= _cols || ny < 0 || ny >= _rows) return;
    if (_mazes[_mazeIndex][ny][nx] == 1) return;
    setState(() {
      _px = nx; _py = ny;
      if (_px == _cols - 1 && _py == _rows - 1) _won = true;
    });
  }

  void _resetMaze() {
    setState(() { _px = 0; _py = 0; _won = false; });
  }

  @override
  Widget build(BuildContext context) {
    return BasicGameShell(
      gameTitle: 'Maze',
      gameEmoji: '🌀',
      pointsPerCorrect: 15,
      accentColor: const Color(0xFFEF4444),
      gameContent: (ctx, onCorrect, onGameOver) {
        final maze = _mazes[_mazeIndex];
        return Column(children: [
          const SizedBox(height: 12),
          Text('Guide 🟢 to the exit 🏁!',
              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF374151))),
          Text('Maze ${_mazeIndex + 1} / ${_mazes.length}',
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
          const SizedBox(height: 16),
          // Maze grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _cols, crossAxisSpacing: 2, mainAxisSpacing: 2),
                itemCount: _cols * _rows,
                itemBuilder: (_, i) {
                  final col = i % _cols, row = i ~/ _cols;
                  final isWall = maze[row][col] == 1;
                  final isPlayer = col == _px && row == _py;
                  final isExit = col == _cols - 1 && row == _rows - 1;
                  return Container(
                    decoration: BoxDecoration(
                      color: isWall ? const Color(0xFF374151) : Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Center(child: isPlayer
                        ? const Text('🟢', style: TextStyle(fontSize: 16))
                        : isExit ? const Text('🏁', style: TextStyle(fontSize: 14))
                        : null),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          // D-pad controls
          Column(children: [
            _dpadBtn(Icons.arrow_upward_rounded, () => _move(0, -1)),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _dpadBtn(Icons.arrow_back_rounded, () => _move(-1, 0)),
              const SizedBox(width: 48),
              _dpadBtn(Icons.arrow_forward_rounded, () => _move(1, 0)),
            ]),
            const SizedBox(height: 4),
            _dpadBtn(Icons.arrow_downward_rounded, () => _move(0, 1)),
          ]),
          if (_won) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                onCorrect(15, accuracy: 100);
                setState(() {
                  if (_mazeIndex < _mazes.length - 1) { _mazeIndex++; _resetMaze(); } else { onGameOver(); }
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444), foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              child: Text(_mazeIndex < _mazes.length - 1 ? 'Next Maze ➜' : 'Finish! 🎉',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ],
          TextButton.icon(
            onPressed: _resetMaze,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: Text('Reset', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFEF4444)),
          ),
        ]);
      },
    );
  }

  Widget _dpadBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52, height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6)],
        ),
        child: Icon(icon, color: const Color(0xFFEF4444), size: 24),
      ),
    );
  }
}
