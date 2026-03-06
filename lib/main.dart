import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'dart:io' show Platform;
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'theme.dart';
import 'pages/splash_screen.dart';
import 'pages/auth/role_selection_page.dart';
import 'pages/auth/login_page.dart';
import 'pages/auth/signup_page.dart';
import 'pages/detect_page.dart';
import 'pages/results_page.dart';
import 'pages/about_page.dart';
import 'pages/dashboards/child_dashboard.dart';
import 'pages/dashboards/parent_dashboard.dart';
import 'pages/dashboards/teacher_dashboard.dart';
import 'pages/dashboards/therapist_dashboard.dart';
import 'pages/admin/admin_dashboard.dart';
// Therapist sub-pages
import 'pages/therapist/session_history_page.dart' show SessionHistoryPage;
import 'pages/therapist/emotion_analytics_page.dart' show EmotionAnalyticsPage;
import 'pages/therapist/replay_library_page.dart' show ReplayLibraryPage;
import 'pages/therapist/ai_recommendations_page.dart' show AiRecommendationsPage;
import 'pages/therapist/therapy_goals_page.dart' show TherapyGoalsPage;
import 'pages/therapist/parent_messages_page.dart' show ParentMessagesPage;
import 'pages/therapist/pdf_report_page.dart' show PdfReportPage;
import 'pages/parent/therapy_centers_page.dart' show TherapyCentersPage;
import 'package:aakar_app/pages/games/game_menu_page.dart';
import 'package:aakar_app/pages/games/face_emotion_game.dart';
import 'package:aakar_app/pages/games/memory_game_page.dart';
import 'package:aakar_app/pages/games/scenario_game_page.dart';
import 'package:aakar_app/pages/games/rewards_page.dart';
// Basic game screens
import 'package:aakar_app/pages/games/basic/letter_tracing_game.dart';
import 'package:aakar_app/pages/games/basic/uppercase_lowercase_game.dart';
import 'package:aakar_app/pages/games/basic/flash_cards_game.dart';
import 'package:aakar_app/pages/games/basic/spellings_game.dart';
import 'package:aakar_app/pages/games/basic/jigsaw_game.dart';
import 'package:aakar_app/pages/games/basic/maze_game.dart';
import 'package:aakar_app/pages/games/basic/block_designs_game.dart';
import 'package:aakar_app/pages/games/basic/patterns_game.dart';
import 'package:aakar_app/pages/games/basic/match_pictures_game.dart';
import 'package:aakar_app/pages/games/basic/fluent_matching_game.dart';
import 'package:aakar_app/pages/games/basic/puzzle_frame_game.dart';
import 'package:aakar_app/pages/games/basic/sorting_game.dart';
import 'pages/chatbot/chatbot_page.dart';
import 'pages/guide/behavior_guide_page.dart';
import 'pages/analytics/analytics_page.dart';
import 'pages/zen_zone_page.dart';
import 'pages/settings_page.dart';
import 'pages/camera_page.dart';
import 'pages/extras/calm_mode_page.dart';
import 'pages/extras/breathing_exercise_page.dart';
import 'pages/onboarding/onboarding_page.dart';
import 'pages/onboarding/language_selection_screen.dart';
import 'pages/onboarding/welcome_screen.dart';
import 'providers/role_provider.dart';
import 'providers/emotion_history_provider.dart';
import 'providers/game_provider.dart';
import 'providers/chatbot_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/onboarding_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/language_provider.dart';
import 'models/mood_entry.dart';
import 'pages/mood_journal_page.dart';
import 'pages/drawing_page.dart';
import 'pages/social_story_page.dart';
import 'models/quest.dart';
import 'pages/kindness_quest_page.dart';
import 'services/ml_service.dart';

// Camera is only supported on mobile platforms
bool get isMobilePlatform =>
    !kIsWeb && (Platform.isAndroid || Platform.isIOS);

/// Global cameras list — populated only on mobile platforms
List<CameraDescription> cameras = [];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SQLite FFI for Windows / Linux / macOS desktop
  // sqflite only supports Android/iOS natively; FFI is required on desktop.
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Initialize Hive for local storage (session + domain data)
  await Hive.initFlutter();
  Hive.registerAdapter(MoodEntryAdapter());
  Hive.registerAdapter(QuestAdapter());

  // Camera only available on mobile
  if (isMobilePlatform) {
    try {
      cameras = await availableCameras();
    } catch (e) {
      debugPrint('Error initializing cameras: $e');
    }
  }

  // Initialize ML service
  final mlService = MLService();
  await mlService.initialize();

  // Load persisted language choice before the widget tree builds
  final languageProvider = LanguageProvider();
  await languageProvider.loadLanguage();

  runApp(MyApp(languageProvider: languageProvider));
}

class MyApp extends StatelessWidget {
  final LanguageProvider languageProvider;
  const MyApp({super.key, required this.languageProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RoleProvider()),
        ChangeNotifierProvider(create: (_) => EmotionHistoryProvider()),
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => ChatbotProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => OnboardingProvider()),
        ChangeNotifierProvider<LanguageProvider>.value(value: languageProvider),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          title: 'A.A.K.A.R - Autism Assistive Kit',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          debugShowCheckedModeBanner: false,
          home: const AuthWrapper(),
          routes: {
          '/splash': (_) => const SplashScreen(),
          '/login': (_) => const LoginPage(),
          '/signup': (_) => const SignUpPage(),
          '/role-selection': (_) => const RoleSelectionPage(),
          '/child-dashboard': (_) => const ChildDashboardPage(),
          '/parent-dashboard': (_) => const ParentDashboard(),
          '/teacher-dashboard': (_) => const TeacherDashboard(),
          '/therapist-dashboard': (_) => const TherapistDashboard(),
          '/admin-dashboard': (_) => const AdminDashboard(),
          '/detect': (_) => const DetectPage(),
          '/camera': (_) => const CameraPage(),
          '/results': (_) => const ResultsPage(),
          '/game-menu': (_) => const GameMenuPage(),
          '/face-game': (context) => const FaceEmotionGame(),
          '/memory-game': (context) => const MemoryGamePage(),
          '/scenario-game': (context) => const ScenarioGamePage(),
          '/zen-zone': (context) => const ZenZonePage(),
          '/mood-journal': (context) => const MoodJournalPage(),
          '/drawing': (context) => const DrawingPage(),
          '/social-stories': (context) => const SocialStoryHubPage(),
          '/kindness-quests': (context) => const KindnessQuestPage(),
          '/rewards': (context) => const RewardsPage(),
          // ── Basic Games ──────────────────────────────────────
          '/basic-letter-tracing':      (_) => const LetterTracingGame(),
          '/basic-uppercase-lowercase': (_) => const UppercaseLowercaseGame(),
          '/basic-flash-cards':         (_) => const FlashCardsGame(),
          '/basic-spellings':           (_) => const SpellingsGame(),
          '/basic-jigsaw':              (_) => const JigsawGame(),
          '/basic-maze':                (_) => const MazeGame(),
          '/basic-block-designs':       (_) => const BlockDesignsGame(),
          '/basic-patterns':            (_) => const PatternsGame(),
          '/basic-match-pictures':      (_) => const MatchPicturesGame(),
          '/basic-fluent-matching':     (_) => const FluentMatchingGame(),
          '/basic-puzzle-frame':        (_) => const PuzzleFrameGame(),
          '/basic-sorting':             (_) => const SortingGame(),
          '/chatbot': (_) => const ChatbotPage(),
          '/behavior-guide': (_) => const BehaviorGuidePage(),
          '/analytics': (_) => const AnalyticsPage(),
          '/settings': (_) => const SettingsPage(),
          '/calm-mode': (_) => const CalmModePage(),
          '/breathing-exercise': (_) => const BreathingExercisePage(),
          '/about': (_) => const AboutPage(),
          '/onboarding': (_) => const OnboardingPage(),
          '/language-selection': (_) => const LanguageSelectionScreen(),
          '/welcome': (_) => const WelcomeScreen(),
          // ── Therapist sub-pages ──────────────────────────────────
          '/therapist/emotion-analytics': (_) => const EmotionAnalyticsPage(childId: 0, childName: ''),
          '/therapist/replay-library': (_) => const ReplayLibraryPage(),
          '/therapist/recommendations': (_) => const AiRecommendationsPage(),
          '/therapist/pdf-report': (_) => PdfReportPage(childId: 0),
          '/therapist/sessions': (_) => const SessionHistoryPage(childId: 0, childName: ''),
          '/therapist/goals': (_) => const TherapyGoalsPage(childId: 0, childName: ''),
          '/therapist/parent-messages': (_) => const ParentMessagesPage(childId: 0, childName: ''),
          '/parent/therapy-centers': (_) => const TherapyCentersPage(),
        },
        ),
      ),
    );
  }
}

/// 🔐 AuthWrapper — checks persisted session on launch and routes accordingly
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Check if a user session is already saved (via Hive)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().checkSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, LanguageProvider>(
      builder: (context, auth, language, _) {
        // Show splash while checking session
        if (auth.isLoading) {
          return const SplashScreen();
        }

        // Not logged in → go to login page
        if (!auth.isLoggedIn) {
          return const LoginPage();
        }

        // Logged in but no language saved → go to language selection
        if (!language.hasLanguage) {
          return const LanguageSelectionScreen();
        }

        // Logged in + language saved → route to correct dashboard
        final role = auth.currentUser?.role ?? '';
        switch (role) {
          case 'child':
            return const ChildDashboardPage();
          case 'parent':
            return const ParentDashboard();
          case 'teacher':
            return const TeacherDashboard();
          case 'therapist':
            return const TherapistDashboard();
          case 'admin':
            return const AdminDashboard();
          default:
            return const LoginPage();
        }
      },
    );
  }
}