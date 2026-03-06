import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../providers/language_provider.dart';
import '../../providers/auth_provider.dart';
import '../../localization/app_localizations.dart';
import '../../theme.dart';

/// 🎉 Welcome Screen
/// Shown after Language Selection. Plays a TTS greeting and leads to dashboard.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();

  late AnimationController _bounceCtrl;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();

    // Bounce animation for the emoji mascot
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _bounceAnim = Tween<double>(begin: 0, end: -14).animate(
      CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut),
    );

    // Delay TTS slightly so the screen renders first
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speak();
    });
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _speak() async {
    final lang = context.read<LanguageProvider>().languageCode;
    await _tts.setSpeechRate(0.4);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.1);

    if (lang == 'hi') {
      await _tts.setLanguage('hi-IN');
      await _tts.speak('नमस्ते दोस्त! आकर में आपका स्वागत है');
    } else {
      await _tts.setLanguage('en-US');
      await _tts.speak('Hi friend! Welcome to Aakar');
    }
  }

  void _goToDashboard() {
    _tts.stop();
    final role = context.read<AuthProvider>().currentUser?.role ?? '';
    switch (role) {
      case 'child':
        Navigator.pushNamedAndRemoveUntil(
            context, '/child-dashboard', (_) => false);
        break;
      case 'parent':
        Navigator.pushNamedAndRemoveUntil(
            context, '/parent-dashboard', (_) => false);
        break;
      case 'teacher':
      case 'therapist':
        Navigator.pushNamedAndRemoveUntil(
            context, '/teacher-dashboard', (_) => false);
        break;
      case 'admin':
        Navigator.pushNamedAndRemoveUntil(
            context, '/admin-dashboard', (_) => false);
        break;
      default:
        Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>().languageCode;
    final isHindi = lang == 'hi';

    final startLearning = translate('start_learning');
    final letsStart = translate('lets_start');

    return Scaffold(
      body: AuroraBackground(
        colors: const [
          Color(0x1A7C4DFF),
          Color(0x1403DAC6),
          Color(0x1AFF9800),
        ],
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Animated mascot ────────────────────────────
                  FadeInDown(
                    duration: const Duration(milliseconds: 700),
                    child: AnimatedBuilder(
                      animation: _bounceAnim,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(0, _bounceAnim.value),
                        child: child,
                      ),
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.4),
                              blurRadius: 30,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '🤗',
                            style: TextStyle(fontSize: 72),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // ── Greeting ───────────────────────────────────
                  FadeInUp(
                    delay: const Duration(milliseconds: 300),
                    child: Text(
                      isHindi ? 'नमस्ते दोस्त! 👋' : 'Hi friend! 👋',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(
                        fontSize: isHindi ? 28 : 32,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ── Welcome title ──────────────────────────────
                  FadeInUp(
                    delay: const Duration(milliseconds: 450),
                    child: ShaderMask(
                      shaderCallback: (b) =>
                          AppColors.primaryGradient.createShader(b),
                      child: Text(
                        isHindi
                            ? 'आकर में आपका स्वागत है'
                            : 'Welcome to Aakar',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: isHindi ? 22 : 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Sub-text ───────────────────────────────────
                  FadeInUp(
                    delay: const Duration(milliseconds: 600),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Text(
                        startLearning,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: isHindi ? 15 : 16,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 52),

                  // ── Let's Start button ─────────────────────────
                  FadeInUp(
                    delay: const Duration(milliseconds: 750),
                    child: SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: _goToDashboard,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.primary.withValues(alpha: 0.40),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  letsStart,
                                  style: GoogleFonts.outfit(
                                    fontSize: isHindi ? 20 : 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Icon(Icons.rocket_launch_rounded,
                                    color: Colors.white, size: 22),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Replay TTS hint ────────────────────────────
                  FadeInUp(
                    delay: const Duration(milliseconds: 900),
                    child: TextButton.icon(
                      onPressed: _speak,
                      icon: const Icon(Icons.volume_up_rounded,
                          color: AppColors.primary, size: 18),
                      label: Text(
                        isHindi ? 'फिर से सुनें' : 'Hear again',
                        style: GoogleFonts.inter(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
