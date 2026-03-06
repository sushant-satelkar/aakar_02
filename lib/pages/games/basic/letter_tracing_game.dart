import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// ✏️ Letter Tracing Game — trace letters with finger, 5 pts per letter
class LetterTracingGame extends StatefulWidget {
  const LetterTracingGame({super.key});
  @override
  State<LetterTracingGame> createState() => _LetterTracingGameState();
}

class _LetterTracingGameState extends State<LetterTracingGame> {
  static const _letters = ['A','B','C','D','E','F','G','H','I','J'];
  int _currentIndex = 0;
  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];
  bool _traced = false;

  @override
  Widget build(BuildContext context) {
    return BasicGameShell(
      gameTitle: 'Letter Tracing',
      gameEmoji: '✏️',
      pointsPerCorrect: 5,
      accentColor: const Color(0xFF6366F1),
      gameContent: (ctx, onCorrect, onGameOver) {
        final letter = _letters[_currentIndex];
        return Column(children: [
          const SizedBox(height: 16),
          Text('Trace the letter!',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF374151))),
          const SizedBox(height: 8),
          Text('${ _currentIndex + 1} / ${_letters.length}',
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
          const SizedBox(height: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: GestureDetector(
                onPanStart: (d) => setState(() => _currentStroke = [d.localPosition]),
                onPanUpdate: (d) => setState(() => _currentStroke.add(d.localPosition)),
                onPanEnd: (_) {
                  setState(() {
                    _strokes.add(List.from(_currentStroke));
                    _currentStroke = [];
                    _traced = true;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.3), width: 2),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12)],
                  ),
                  child: Stack(children: [
                    Center(child: Text(letter,
                        style: TextStyle(fontSize: 160, fontWeight: FontWeight.w900,
                            color: const Color(0xFF6366F1).withValues(alpha: 0.08)))),
                    CustomPaint(
                      painter: _TracePainter(_strokes, _currentStroke),
                      child: Container(),
                    ),
                  ]),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() { _strokes.clear(); _traced = false; }),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text('Clear', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    side: const BorderSide(color: Color(0xFF6366F1)),
                    foregroundColor: const Color(0xFF6366F1),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _traced ? () {
                    onCorrect(5);
                    setState(() {
                      _strokes.clear();
                      _traced = false;
                      if (_currentIndex < _letters.length - 1) {
                        _currentIndex++;
                      } else {
                        onGameOver();
                      }
                    });
                  } : null,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: Text(_currentIndex < _letters.length - 1 ? 'Next ➜' : 'Finish!',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
            ]),
          ),
        ]);
      },
    );
  }
}

class _TracePainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;

  _TracePainter(this.strokes, this.currentStroke);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6366F1)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final pt in stroke.skip(1)) { path.lineTo(pt.dx, pt.dy); }
      canvas.drawPath(path, paint);
    }
    if (currentStroke.length >= 2) {
      final path = Path()..moveTo(currentStroke.first.dx, currentStroke.first.dy);
      for (final pt in currentStroke.skip(1)) { path.lineTo(pt.dx, pt.dy); }
      canvas.drawPath(path, paint..color = const Color(0xFF6366F1).withValues(alpha: 0.6));
    }
  }

  @override
  bool shouldRepaint(_TracePainter old) => true;
}
