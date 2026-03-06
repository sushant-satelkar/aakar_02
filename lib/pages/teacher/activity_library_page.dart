import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../localization/app_localizations.dart';
import '../../providers/language_provider.dart';

/// 🎮 Activity Library — pre-built classroom activities with TTS
class ActivityLibraryPage extends StatefulWidget {
  const ActivityLibraryPage({super.key});

  @override
  State<ActivityLibraryPage> createState() => _ActivityLibraryPageState();
}

class _ActivityLibraryPageState extends State<ActivityLibraryPage> {
  FlutterTts? _tts;
  bool _ttsInitialized = false;
  String? _speakingActivity;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      _tts = FlutterTts();
      await _tts!.setLanguage('en-US');
      await _tts!.setSpeechRate(0.5);
      await _tts!.setVolume(1.0);
      if (mounted) setState(() => _ttsInitialized = true);
    } catch (_) {
      // TTS not available on all platforms — silently skip
    }
  }

  @override
  void dispose() {
    _tts?.stop();
    super.dispose();
  }

  Future<void> _speak(String text, String languageCode, String activityKey) async {
    if (!_ttsInitialized || _tts == null) return;
    setState(() => _speakingActivity = activityKey);
    final lang = languageCode == 'hi' ? 'hi-IN' : 'en-US';
    await _tts!.setLanguage(lang);
    await _tts!.speak(text);
    setState(() => _speakingActivity = null);
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = context.watch<LanguageProvider>();
    final langCode = langProvider.languageCode;

    final activities = [
      _Activity(
        key: 'flashcards',
        emoji: '🃏',
        title: translate('emotion_flashcards'),
        instruction: translate('emotion_flashcards'),
        color: Colors.blue,
        description: 'Show emotion flashcards to students. Ask them to name the feeling they see.',
      ),
      _Activity(
        key: 'expression_mimic',
        emoji: '🎭',
        title: translate('expression_mimic'),
        instruction: translate('expression_mimic'),
        color: Colors.purple,
        description: 'Teacher makes a facial expression; students try to mimic and name it.',
      ),
      _Activity(
        key: 'storytelling',
        emoji: '📖',
        title: translate('emotion_storytelling'),
        instruction: translate('emotion_storytelling'),
        color: Colors.orange,
        description: 'Tell a short story and ask students to identify emotions of each character.',
      ),
      _Activity(
        key: 'voice_tone',
        emoji: '🎤',
        title: translate('voice_tone_recognition'),
        instruction: translate('voice_tone_recognition'),
        color: Colors.green,
        description: 'Play audio clips in different tones — happy, sad, angry — for students to identify.',
      ),
      _Activity(
        key: 'face_match',
        emoji: '🤝',
        title: translate('face_expression_match'),
        instruction: translate('face_expression_match'),
        color: Colors.red,
        description: 'Match printed face cards with corresponding emotion word cards.',
      ),
      _Activity(
        key: 'gesture',
        emoji: '👐',
        title: translate('gesture_imitation'),
        instruction: translate('gesture_imitation'),
        color: Colors.teal,
        description: 'Teacher performs a gesture; students identify and imitate the emotion expressed.',
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      appBar: AppBar(
        title: Text(translate('activity_library'), style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.78,
        ),
        itemCount: activities.length,
        itemBuilder: (_, i) {
          final a = activities[i];
          final isSpeaking = _speakingActivity == a.key;
          return FadeInUp(
            delay: Duration(milliseconds: i * 80),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: a.color.withValues(alpha: 0.15), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                        color: a.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14)),
                    child: Center(child: Text(a.emoji, style: const TextStyle(fontSize: 26))),
                  ),
                  const SizedBox(height: 8),
                  Text(a.title,
                      style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, height: 1.2)),
                  const SizedBox(height: 6),
                  Expanded(child: Text(a.description,
                      style: GoogleFonts.inter(fontSize: 11, color: Colors.grey.shade600, height: 1.4))),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: a.color,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                        icon: Icon(isSpeaking ? Icons.stop : Icons.volume_up, color: Colors.white, size: 16),
                        label: Text(translate('launch_activity'),
                            style: const TextStyle(color: Colors.white, fontSize: 11)),
                        onPressed: () => _speak(a.instruction, langCode, a.key),
                      ),
                    ),
                  ]),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Activity {
  final String key, emoji, title, instruction, description;
  final Color color;
  const _Activity({
    required this.key,
    required this.emoji,
    required this.title,
    required this.instruction,
    required this.color,
    required this.description,
  });
}
