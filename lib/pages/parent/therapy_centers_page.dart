import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/language_provider.dart';
import '../../localization/app_localizations.dart';

/// 🏥 Therapy Centers Page — find professional help
class TherapyCentersPage extends StatefulWidget {
  const TherapyCentersPage({super.key});
  @override
  State<TherapyCentersPage> createState() => _TherapyCentersPageState();
}

class _TherapyCentersPageState extends State<TherapyCentersPage> {
  final _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _playIntro();
  }

  Future<void> _playIntro() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.4);
    await _tts.speak(
        'Here you can find professional therapy centers that help children with autism. '
        'Tap on a center to visit their website and learn more.');
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open link')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF8),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF43C6AC), Color(0xFF191654)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(translate('find_professional_help_page'),
            style: GoogleFonts.outfit(
                fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
            onPressed: _playIntro,
            tooltip: 'Read aloud',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF43C6AC).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFF43C6AC).withOpacity(0.4)),
            ),
            child: Row(children: [
              const Text('ℹ️', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(child: Text(translate('centers_info'),
                style: const TextStyle(fontSize: 13, height: 1.4))),
            ]),
          ),
          const SizedBox(height: 20),

          // Center cards
          ..._centers.map((c) => _centerCard(c)),
        ],
      ),
    );
  }

  Widget _centerCard(_Center c) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [BoxShadow(
        color: Colors.black.withValues(alpha: 0.06),
        blurRadius: 10,
        offset: const Offset(0, 4),
      )],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 50, height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFF43C6AC).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
              child: Text(c.emoji, style: const TextStyle(fontSize: 26))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(c.name,
              style: GoogleFonts.outfit(
                  fontSize: 14, fontWeight: FontWeight.w800,
                  color: const Color(0xFF1A1A2E))),
          if (c.location != null)
            Text('📍 ${c.location}',
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ])),
      ]),
      const SizedBox(height: 10),
      Text(c.description,
          style: const TextStyle(fontSize: 13, color: Colors.grey, height: 1.4)),
      const SizedBox(height: 14),
      Row(children: c.buttons.map((b) {
        final isFirst = c.buttons.indexOf(b) == 0;
        return Expanded(child: Padding(
          padding: EdgeInsets.only(right: isFirst && c.buttons.length > 1 ? 8 : 0),
          child: ElevatedButton(
            onPressed: () => _launch(b.url),
            style: ElevatedButton.styleFrom(
              backgroundColor: isFirst
                  ? const Color(0xFF43C6AC)
                  : const Color(0xFF43C6AC).withValues(alpha: 0.1),
              foregroundColor: isFirst ? Colors.white : const Color(0xFF43C6AC),
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(b.label,
                style: GoogleFonts.outfit(
                    fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ));
      }).toList()),
    ]),
  );

  static final _centers = [
    _Center(
      emoji: '🏥',
      name: 'Ummeed Child Development Center',
      description:
          'A leading child development center in Mumbai providing therapy and support for children with autism and other developmental disabilities.',
      location: 'Mumbai',
      buttons: [
        _Btn('Visit Website', 'https://www.ummeed.org/'),
      ],
    ),
    _Center(
      emoji: '🏨',
      name: 'Kokilaben Hospital — Autism Clinic',
      description:
          'A multidisciplinary clinic offering diagnosis and therapy services for children with autism.',
      location: 'Mumbai',
      buttons: [
        _Btn('Visit Website',
            'https://www.kokilabenhospital.com/departments/clinicsatkh/autismclinic.html'),
      ],
    ),
    _Center(
      emoji: '🦋',
      name: 'Butterfly Learnings Therapy Center',
      description:
          'Provides behavioral therapy, speech therapy, and occupational therapy for children with autism.',
      location: null,
      buttons: [
        _Btn('Visit Website', 'https://www.butterflylearnings.com/'),
      ],
    ),
    _Center(
      emoji: '🎮',
      name: 'Play and Heal Occupational Therapy',
      description:
          'Specializes in occupational therapy and developmental therapy for children with special needs.',
      location: null,
      buttons: [
        _Btn('Visit Website', 'https://playandheal.in/'),
      ],
    ),
    _Center(
      emoji: '🩺',
      name: 'Practo Therapist Directory',
      description:
          'A trusted healthcare platform where parents can find verified speech therapists, psychologists, and pediatric specialists.',
      location: 'Mumbai',
      buttons: [
        _Btn('Find Therapists', 'https://www.practo.com/mumbai/speech-therapist'),
      ],
    ),
  ];
}

class _Center {
  final String emoji, name, description;
  final String? location;
  final List<_Btn> buttons;
  const _Center({
    required this.emoji, required this.name,
    required this.description, required this.location,
    required this.buttons,
  });
}

class _Btn {
  final String label, url;
  const _Btn(this.label, this.url);
}
