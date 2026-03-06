import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/game_provider.dart';
import '../../../models/game_progress_model.dart';
import '../../../repositories/game_repository.dart';

/// 🎮 BasicGameShell — shared scaffold for all basic games.
///
/// Handles: timer, score display, completion overlay, XP award, SQLite save.
/// Child widgets implement the actual gameplay via [gameContent].
class BasicGameShell extends StatefulWidget {
  final String gameTitle;
  final String gameEmoji;
  final int pointsPerCorrect;
  final Color accentColor;
  final Widget Function(
    BuildContext context,
    void Function(int scoreDelta, {double accuracy}) onCorrect,
    void Function() onGameOver,
  ) gameContent;

  const BasicGameShell({
    super.key,
    required this.gameTitle,
    required this.gameEmoji,
    required this.pointsPerCorrect,
    required this.accentColor,
    required this.gameContent,
  });

  @override
  State<BasicGameShell> createState() => _BasicGameShellState();
}

class _BasicGameShellState extends State<BasicGameShell>
    with SingleTickerProviderStateMixin {
  int _score = 0;
  double _accuracy = 0.0;
  int _correctCount = 0;
  int _totalAttempts = 0;
  bool _isComplete = false;
  late DateTime _startTime;
  late AnimationController _celebrationCtrl;
  late Animation<double> _celebrationAnim;

  final _gameRepo = GameRepository();

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _celebrationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _celebrationAnim = CurvedAnimation(
      parent: _celebrationCtrl,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _celebrationCtrl.dispose();
    super.dispose();
  }

  void _onCorrect(int scoreDelta, {double accuracy = 100.0}) {
    setState(() {
      _score += scoreDelta;
      _correctCount++;
      _totalAttempts++;
      _accuracy = _totalAttempts > 0
          ? (_correctCount / _totalAttempts) * 100
          : 0.0;
    });
  }

  Future<void> _onGameOver() async {
    if (_isComplete) return;
    setState(() => _isComplete = true);
    _celebrationCtrl.forward();

    final elapsed = DateTime.now().difference(_startTime).inSeconds;

    // Award XP via GameProvider
    final gameProvider = context.read<GameProvider>();
    final xpBonus = _accuracy > 90 ? 10 : 0;
    final totalXp = _score + xpBonus;
    gameProvider.addXP(totalXp);

    // Save to SQLite
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      await _gameRepo.saveGameProgress(GameProgress(
        userId: userId,
        gameName: widget.gameTitle,
        level: 'basic',
        score: _score,
        accuracy: _accuracy,
        completionTime: elapsed,
        createdAt: DateTime.now(),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: Row(children: [
          Text(widget.gameEmoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Text(widget.gameTitle,
              style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E1E2E))),
        ]),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: widget.accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(children: [
              const Text('⭐', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              Text('$_score pts',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: widget.accentColor)),
            ]),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE5E7EB)),
        ),
      ),
      body: Stack(
        children: [
          widget.gameContent(context, _onCorrect, _onGameOver),
          if (_isComplete) _buildCompletionOverlay(),
        ],
      ),
    );
  }

  Widget _buildCompletionOverlay() {
    final xpBonus = _accuracy > 90 ? 10 : 0;
    return ScaleTransition(
      scale: _celebrationAnim,
      child: Container(
        color: Colors.black.withValues(alpha: 0.6),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                    color: widget.accentColor.withValues(alpha: 0.3),
                    blurRadius: 30,
                    offset: const Offset(0, 10)),
              ],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('🎉', style: const TextStyle(fontSize: 60)),
              const SizedBox(height: 12),
              Text('Great Job!',
                  style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF1E1E2E))),
              const SizedBox(height: 20),
              _statRow('⭐ Score', '$_score pts', widget.accentColor),
              const SizedBox(height: 8),
              _statRow('🎯 Accuracy', '${_accuracy.toStringAsFixed(1)}%',
                  const Color(0xFF10B981)),
              if (xpBonus > 0) ...[
                const SizedBox(height: 8),
                _statRow('🔥 Accuracy Bonus', '+$xpBonus XP',
                    const Color(0xFFF59E0B)),
              ],
              const SizedBox(height: 24),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                        side: BorderSide(color: widget.accentColor),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: Text('Exit',
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w700,
                            color: widget.accentColor)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _score = 0;
                        _correctCount = 0;
                        _totalAttempts = 0;
                        _accuracy = 0;
                        _isComplete = false;
                        _startTime = DateTime.now();
                      });
                      _celebrationCtrl.reset();
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: widget.accentColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: Text('Play Again',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _statRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF6B7280))),
        Text(value,
            style: GoogleFonts.outfit(
                fontSize: 15, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }
}
