import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/database_helper.dart';

/// 🔁 Replay Library — stored emotion samples from emotion_logs table
class ReplayLibraryPage extends StatefulWidget {
  const ReplayLibraryPage({super.key});
  @override
  State<ReplayLibraryPage> createState() => _ReplayLibraryPageState();
}

class _ReplayLibraryPageState extends State<ReplayLibraryPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _logs = [];
  bool _loading = true;
  String? _replayingEmotion;

  static const _orange = Color(0xFFFF9800);

  static const _emojiMap = {
    'happy': '😊', 'sad': '😢', 'angry': '😠', 'fear': '😨',
    'surprise': '😲', 'disgust': '🤢', 'neutral': '😐',
    'anxious': '😰', 'confused': '😕',
  };

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final logs = await _db.getAllEmotionLogs();
    if (mounted) setState(() { _logs = logs; _loading = false; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF0F4FF),
    appBar: AppBar(
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_orange, Color(0xFF191654)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text('Emotion Replay Library', style: GoogleFonts.outfit(
          fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: _orange))
        : _logs.isEmpty
            ? _empty()
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _logs.length,
                itemBuilder: (_, i) => _logCard(_logs[i]),
              ),
  );

  Widget _logCard(Map<String, dynamic> log) {
    final emotion = (log['emotion'] as String? ?? 'neutral').toLowerCase();
    final emoji = _emojiMap[emotion] ?? '🎭';
    final conf = (log['confidence'] as double?) ?? 0.0;
    final name = log['child_name'] as String? ?? 'Unknown';
    final replaying = _replayingEmotion == log['id'].toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10, offset: const Offset(0, 3),
        )],
        border: replaying
            ? Border.all(color: _orange, width: 2)
            : null,
      ),
      child: Row(children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            color: _orange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 30))),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(emotion[0].toUpperCase() + emotion.substring(1),
              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700)),
          Text('$name  •  ${(conf * 100).toStringAsFixed(0)}% confidence',
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: conf),
            duration: const Duration(milliseconds: 600),
            builder: (_, v, __) => ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: v, minHeight: 6,
                backgroundColor: _orange.withValues(alpha: 0.15),
                valueColor: const AlwaysStoppedAnimation(_orange),
              ),
            ),
          ),
        ])),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () => _replay(log, emoji, emotion),
          style: ElevatedButton.styleFrom(
            backgroundColor: replaying ? Colors.grey : _orange,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          child: Text(replaying ? 'Playing' : 'Replay',
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ),
      ]),
    );
  }

  void _replay(Map<String, dynamic> log, String emoji, String emotion) {
    setState(() => _replayingEmotion = log['id'].toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(28),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(emoji, style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 16),
          Text('What emotion is this?', style: GoogleFonts.outfit(
              fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('Can you identify the expression above?',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _showAnswer(emoji, emotion);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _orange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(double.infinity, 48),
            ),
            child: const Text('Show Answer', style: TextStyle(color: Colors.white)),
          ),
        ]),
      ),
    ).then((_) => setState(() => _replayingEmotion = null));
  }

  void _showAnswer(String emoji, String emotion) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.check_circle_rounded, color: Color(0xFF43A047), size: 48),
          const SizedBox(height: 12),
          Text('The answer is:', style: GoogleFonts.inter(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 4),
          Text('$emoji ${emotion[0].toUpperCase()}${emotion.substring(1)}',
              style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ]),
      ),
    );
  }

  Widget _empty() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Text('🎭', style: TextStyle(fontSize: 48)),
    const SizedBox(height: 12),
    Text('No emotion recordings yet', style: GoogleFonts.outfit(
        fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w600)),
    const SizedBox(height: 6),
    const Text('Emotion samples appear here\nafter detection sessions',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: Colors.grey)),
  ]));
}
