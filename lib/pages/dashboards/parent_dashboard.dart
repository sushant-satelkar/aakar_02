import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../localization/app_localizations.dart';
import '../parent/parent_home_tab.dart';
import '../parent/parent_videos_tab.dart';
import '../parent/parent_messages_tab.dart';
import '../parent/parent_reports_tab.dart';

/// 👨‍👩‍👧 Parent Dashboard — bottom-nav shell with full localization
class ParentDashboard extends StatefulWidget {
  const ParentDashboard({super.key});
  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  int _index = 0;
  final _tts = FlutterTts();

  static const _purple = Color(0xFF7C4DFF);
  static const _navy   = Color(0xFF1A1A2E);

  @override
  void initState() {
    super.initState();
    _welcome();
  }

  Future<void> _welcome() async {
    await Future.delayed(const Duration(milliseconds: 700));
    final lang = context.read<LanguageProvider>().languageCode;
    await _tts.setLanguage(lang == 'hi' ? 'hi-IN' : 'en-US');
    await _tts.setSpeechRate(0.4);
    await _tts.speak(translate('parent_dashboard'));
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listen to language changes so tab labels re-render
    context.watch<LanguageProvider>();
    final auth     = context.watch<AuthProvider>();
    final userName = auth.currentUser?.fullName ?? 'Parent';

    final tabs = [
      ParentHomeTab(userName: userName),
      const ParentVideosTab(),
      const ParentMessagesTab(),
      const ParentReportsTab(),
    ];

    final titles = [
      translate('parent_dashboard'),
      translate('learning_videos'),
      translate('therapist_messages'),
      translate('progress_reports'),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0FF),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_purple, _navy],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text(titles[_index],
            style: GoogleFonts.outfit(
                fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.pushNamedAndRemoveUntil(
                  context, '/login', (_) => false);
            },
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: _purple,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle:
            GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 11),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 11),
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home_rounded),
              label: translate('home')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.play_circle_rounded),
              label: translate('videos')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.chat_bubble_rounded),
              label: translate('messages')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.bar_chart_rounded),
              label: translate('reports')),
        ],
      ),
    );
  }
}
