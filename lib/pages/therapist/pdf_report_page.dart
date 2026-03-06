import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../database/database_helper.dart';

/// 📄 PDF Report Page — generates and shares a full therapy progress report
class PdfReportPage extends StatefulWidget {
  final int childId;
  const PdfReportPage({super.key, required this.childId});

  @override
  State<PdfReportPage> createState() => _PdfReportPageState();
}

class _PdfReportPageState extends State<PdfReportPage> {
  final _db = DatabaseHelper.instance;
  Map<String, dynamic>? _child;
  List<Map<String, dynamic>> _sessions = [];
  List<Map<String, dynamic>> _goals = [];
  bool _loading = true;
  bool _generating = false;

  static const _indigo = Color(0xFF5C6BC0);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final c = await _db.getTherapyChildById(widget.childId);
    final s = await _db.getSessionsByChild(widget.childId);
    final g = await _db.getGoalsByChild(widget.childId);
    if (mounted) setState(() { _child = c; _sessions = s; _goals = g; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_child == null) return const Scaffold(body: Center(child: Text('Not found')));
    final c = _child!;
    final acc = (c['accuracy'] as double?) ?? 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_indigo, Color(0xFF191654)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('PDF Report', style: GoogleFonts.outfit(
            fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(children: [
          // Report Preview Card
          _reportPreview(c, acc),
          const SizedBox(height: 24),

          // Generate Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _generating ? null : () => _generatePdf(c, acc),
              icon: _generating
                  ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
              label: Text(_generating ? 'Generating...' : 'Generate & Share PDF',
                  style: GoogleFonts.outfit(
                      fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _indigo,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _reportPreview(Map<String, dynamic> c, double acc) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [BoxShadow(
        color: _indigo.withValues(alpha: 0.1),
        blurRadius: 16, offset: const Offset(0, 6),
      )],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _previewHeader(),
      const Divider(height: 24),
      _previewRow('Child Name', c['name'] as String),
      _previewRow('Age', '${c['age']} years'),
      _previewRow('Therapy Start', c['start_date'] as String),
      _previewRow('Overall Accuracy', '${acc.toStringAsFixed(0)}%'),
      _previewRow('Sessions Completed', '${_sessions.length}'),
      _previewRow('Active Goals', '${_goals.where((g) => g['completed'] == 0).length}'),
      _previewRow('Completed Goals', '${_goals.where((g) => g['completed'] == 1).length}'),
      const Divider(height: 24),
      Text('✅ Strengths: Happy, Surprise, Neutral',
          style: const TextStyle(fontSize: 12, color: Color(0xFF43A047))),
      const SizedBox(height: 4),
      Text('⚠️ Needs Work: Sad, Fear, Angry',
          style: const TextStyle(fontSize: 12, color: Color(0xFFE53935))),
      const Divider(height: 24),
      Text('Recommendations', style: GoogleFonts.outfit(
          fontSize: 13, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      ...['Practice emotion flashcards daily', 'Facial expression comparison activities',
        'Voice tone differentiation exercises'].map((r) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          const Icon(Icons.check, size: 14, color: _indigo),
          const SizedBox(width: 6),
          Text(r, style: const TextStyle(fontSize: 12)),
        ]),
      )),
    ]),
  );

  Widget _previewHeader() => Row(children: [
    Container(
      width: 48, height: 48,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_indigo, Color(0xFF191654)]),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Center(child: Text('🩺', style: TextStyle(fontSize: 24))),
    ),
    const SizedBox(width: 14),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Therapy Progress Report', style: GoogleFonts.outfit(
          fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A2E))),
      Text('Aakaar Therapy Module', style: const TextStyle(fontSize: 12, color: Colors.grey)),
    ]),
  ]);

  Widget _previewRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      SizedBox(width: 140,
          child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey))),
      Expanded(child: Text(value,
          style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600))),
    ]),
  );

  Future<void> _generatePdf(Map<String, dynamic> c, double acc) async {
    setState(() => _generating = true);
    try {
      final pdf = pw.Document();
      pdf.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (ctx) => [
          _pdfHeader(),
          pw.SizedBox(height: 20),
          _pdfSection('Child Information', [
            'Name: ${c['name']}',
            'Age: ${c['age']} years',
            'Start Date: ${c['start_date']}',
            'Parent Contact: ${c['parent_contact']}',
          ]),
          pw.SizedBox(height: 16),
          _pdfSection('Emotion Recognition', [
            'Overall Accuracy: ${acc.toStringAsFixed(0)}%',
            'Strengths: Happy, Surprise, Neutral',
            'Needs Improvement: Sad, Fear, Angry',
          ]),
          pw.SizedBox(height: 16),
          _pdfSection('Session Summary', [
            'Total Sessions: ${_sessions.length}',
            ..._sessions.take(5).map((s) =>
                '• ${s['date']} — ${s['activity']} (${(s['accuracy'] as double).toStringAsFixed(0)}%)'),
          ]),
          pw.SizedBox(height: 16),
          _pdfSection('Therapy Goals', _goals.map((g) =>
              '• ${g['goal_name']}: ${(g['current_pct'] as double).toStringAsFixed(0)}% / ${(g['target_pct'] as double).toStringAsFixed(0)}% ${g['completed'] == 1 ? "✓" : ""}').toList()),
          pw.SizedBox(height: 16),
          _pdfSection('Therapist Recommendations', [
            'Practice emotion flashcards daily for 10 minutes',
            'Introduce facial expression comparison exercises',
            'Add voice tone differentiation activities',
            'Use social stories to explain emotional context',
          ]),
        ],
      ));

      final bytes = await pdf.save();
      await Printing.sharePdf(bytes: Uint8List.fromList(bytes),
          filename: '${c['name']}_therapy_report.pdf');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating PDF: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating),
        );
      }
    }
    if (mounted) setState(() => _generating = false);
  }

  pw.Widget _pdfHeader() => pw.Container(
    padding: const pw.EdgeInsets.all(16),
    decoration: pw.BoxDecoration(
      color: PdfColors.indigo800,
      borderRadius: pw.BorderRadius.circular(12),
    ),
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Text('Therapy Progress Report',
          style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
      pw.SizedBox(height: 4),
      pw.Text('Generated by Aakaar Therapy Module',
          style: pw.TextStyle(fontSize: 12, color: PdfColor(1, 1, 1, 0.7))),
    ]),
  );

  pw.Widget _pdfSection(String title, List<String> items) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(title, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.indigo800)),
      pw.SizedBox(height: 6),
      pw.Container(height: 1, color: PdfColors.grey300),
      pw.SizedBox(height: 8),
      ...items.map((i) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 4),
        child: pw.Text(i, style: const pw.TextStyle(fontSize: 12)),
      )),
    ],
  );
}
