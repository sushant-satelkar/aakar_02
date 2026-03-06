import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../providers/emotion_history_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../localization/app_localizations.dart';

/// 📊 Parent Reports Tab — emotion analytics + PDF export
class ParentReportsTab extends StatefulWidget {
  const ParentReportsTab({super.key});
  @override
  State<ParentReportsTab> createState() => _ParentReportsTabState();
}

class _ParentReportsTabState extends State<ParentReportsTab> {
  bool _generating = false;
  static const _purple = Color(0xFF7C4DFF);

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>(); // rebuild on language change
    final history      = context.watch<EmotionHistoryProvider>();
    final distribution = history.getEmotionDistribution();
    final total        = history.history.length;
    final auth         = context.watch<AuthProvider>();
    final userName     = auth.currentUser?.fullName ?? 'Parent';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _summaryBanner(total, distribution),
        const SizedBox(height: 24),
        Text(translate('emotion_distribution'),
            style: GoogleFonts.outfit(
                fontSize: 16, fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1A2E))),
        const SizedBox(height: 12),
        _buildDistribution(distribution, total),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity, height: 56,
          child: ElevatedButton.icon(
            onPressed: _generating
                ? null
                : () => _generatePdf(userName, distribution, total),
            icon: _generating
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
            label: Text(_generating ? translate('generating') : translate('export_pdf'),
                style: GoogleFonts.outfit(
                    fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _purple,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (distribution.isNotEmpty) _insightsCard(distribution),
      ]),
    );
  }

  Widget _summaryBanner(int total, Map<String, int> dist) {
    final mostCommon = dist.isEmpty ? 'N/A'
        : (dist.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_purple, Color(0xFF1A1A2E)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(children: [
        const Text('📈', style: TextStyle(fontSize: 40)),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$total Total Scans',
              style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
          Text('Most common: $mostCommon',
              style: const TextStyle(fontSize: 13, color: Colors.white70)),
        ])),
      ]),
    );
  }

  Widget _buildDistribution(Map<String, int> dist, int total) {
    const emotions = [
      ('😊','Happy',Color(0xFFFFB300)),('😢','Sad',Color(0xFF42A5F5)),
      ('😡','Angry',Color(0xFFEF5350)),('😐','Neutral',Color(0xFF66BB6A)),
      ('😲','Surprise',Color(0xFFAB47BC)),('😨','Fear',Color(0xFF78909C)),
    ];
    if (total == 0) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)]),
        child: const Center(child: Text(
          'No scans recorded yet.\nStart emotion detection to see progress.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
        )),
      );
    }
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0,3))]),
      child: Column(children: emotions.map((e) {
        final count = dist[e.$2] ?? 0;
        final pct = total > 0 ? count / total : 0.0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(children: [
            Text(e.$1, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(e.$2, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('$count (${(pct*100).toStringAsFixed(0)}%)',
                    style: TextStyle(fontSize: 12, color: e.$3, fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 5),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: pct),
                duration: const Duration(milliseconds: 900),
                builder: (_, v, __) => ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: v, minHeight: 9,
                    backgroundColor: e.$3.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation(e.$3),
                  ),
                ),
              ),
            ])),
          ]),
        );
      }).toList()),
    );
  }

  Widget _insightsCard(Map<String, int> dist) {
    final sorted = dist.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.first.key;
    final bottom = sorted.last.key;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0,3))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(translate('key_insights'), style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A2E))),
        const SizedBox(height: 12),
        ...[  translate('most_recognized') + ': $top',
          translate('least_recognized') + ': $bottom',
          translate('practice_regularly'),
          translate('flashcards_tip'),
        ].map((t) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(margin: const EdgeInsets.only(top: 5), width: 5, height: 5,
                decoration: const BoxDecoration(color: _purple, shape: BoxShape.circle)),
            const SizedBox(width: 10),
            Expanded(child: Text(t, style: const TextStyle(fontSize: 13, height: 1.4))),
          ]),
        )),
      ]),
    );
  }

  Future<void> _generatePdf(String name, Map<String, int> dist, int total) async {
    setState(() => _generating = true);
    try {
      final pdf = pw.Document();
      pdf.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (ctx) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(color: PdfColors.indigo800,
                borderRadius: pw.BorderRadius.circular(12)),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text('Child Progress Report',
                  style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
              pw.SizedBox(height: 4),
              pw.Text('Generated by Aakaar Parent Dashboard',
                  style: pw.TextStyle(fontSize: 12, color: PdfColor(1,1,1,0.7))),
            ]),
          ),
          pw.SizedBox(height: 20),
          pw.Text('Parent: $name', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.Text('Total Emotion Scans: $total'),
          pw.SizedBox(height: 16),
          pw.Text('Emotion Distribution',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.indigo800)),
          pw.SizedBox(height: 6),
          pw.Container(height: 1, color: PdfColors.grey300),
          pw.SizedBox(height: 8),
          ...dist.entries.map((e) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Text('${e.key}: ${e.value} scans'),
          )),
          pw.SizedBox(height: 16),
          pw.Text('Recommendations',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.indigo800)),
          pw.SizedBox(height: 6),
          pw.Container(height: 1, color: PdfColors.grey300),
          pw.SizedBox(height: 8),
          ...[
            'Practice emotion flashcards daily for 10 minutes',
            'Use social stories to explain emotional context',
            'Reward positive recognition attempts',
            'Consult therapist for exercises targeting weak areas',
          ].map((r) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Text('• $r', style: const pw.TextStyle(fontSize: 12)),
          )),
        ],
      ));
      final bytes = await pdf.save();
      await Printing.sharePdf(
          bytes: Uint8List.fromList(bytes),
          filename: '${name.replaceAll(' ','_')}_progress_report.pdf');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'), backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
    if (mounted) setState(() => _generating = false);
  }
}
