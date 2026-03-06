import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import '../../localization/app_localizations.dart';
import '../../providers/language_provider.dart';
import '../../database/database_helper.dart';

/// 📋 Report Generator — generates PDF reports for a selected student
class ReportGeneratorPage extends StatefulWidget {
  final int teacherId;
  const ReportGeneratorPage({super.key, required this.teacherId});

  @override
  State<ReportGeneratorPage> createState() => _ReportGeneratorPageState();
}

class _ReportGeneratorPageState extends State<ReportGeneratorPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _students = [];
  Map<String, dynamic>? _selectedStudent;
  bool _loading = true;
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final students = await _db.getStudentsByTeacher(widget.teacherId);
    if (mounted) setState(() { _students = students; _loading = false; });
  }

  Future<void> _generateReport(String type) async {
    if (_selectedStudent == null) {
      _showSnack('Please select a student first');
      return;
    }
    setState(() => _generating = true);

    final studentId = _selectedStudent!['id'] as int;
    final studentName = _selectedStudent!['name'] as String? ?? '—';
    final emotionLogs = await _db.getEmotionLogsByUser(studentId);
    final triggers = await _db.getTriggersByStudent(studentId);
    final notes = await _db.getNotesByStudent(studentId);

    final pdf = pw.Document();
    final generatedDate = DateTime.now().toString().substring(0, 16);

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (ctx) => [
        pw.Header(
          level: 0,
          child: pw.Text(
            '${translate('report_generator')} — $type',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text('Student: $studentName'),
        pw.Text('Generated: $generatedDate'),
        pw.Divider(),
        pw.SizedBox(height: 12),

        // Emotion analytics
        pw.Text(translate('emotion_learning_progress'),
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        if (emotionLogs.isEmpty)
          pw.Text(translate('no_activity_recorded'))
        else
          ...emotionLogs.take(10).map((l) => pw.Text(
              '• ${l['emotion']} — ${((l['confidence'] as double? ?? 0.0) * 100).toStringAsFixed(0)}% — ${(l['timestamp'] as String? ?? '').length > 10 ? (l['timestamp'] as String).substring(0, 10) : (l['timestamp'] as String? ?? '')}')),
        pw.SizedBox(height: 16),

        // Behavior triggers
        pw.Text(translate('behavior_trigger_logs'),
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        if (triggers.isEmpty)
          pw.Text(translate('no_triggers_yet'))
        else
          ...triggers.take(10).map((t) => pw.Text(
              '• ${t['trigger_type']} — Reaction: ${t['reaction']} — ${(t['timestamp'] as String? ?? '').length > 10 ? (t['timestamp'] as String).substring(0, 10) : (t['timestamp'] as String? ?? '')}')),
        pw.SizedBox(height: 16),

        // Session notes
        pw.Text(translate('session_notes'),
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        if (notes.isEmpty)
          pw.Text(translate('no_notes_yet'))
        else
          ...notes.take(10).map((n) => pw.Text(
              '• ${n['note']} (${(n['created_at'] as String? ?? '').length > 10 ? (n['created_at'] as String).substring(0, 10) : (n['created_at'] as String? ?? '')})')),
      ],
    ));

    final bytes = await pdf.save();

    setState(() => _generating = false);

    if (mounted) {
      // Use printing package to preview/share the PDF
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'teacher_report_${studentName.replaceAll(' ', '_')}.pdf',
      );
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFF5C6BC0)),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      appBar: AppBar(
        title: Text(translate('report_generator'), style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFF5C6BC0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                FadeInDown(
                  child: DropdownButtonFormField<Map<String, dynamic>>(
                    decoration: InputDecoration(
                      labelText: translate('student_profiles'),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    items: _students
                        .map((s) => DropdownMenuItem(value: s, child: Text(s['name'] as String)))
                        .toList(),
                    onChanged: (s) => setState(() => _selectedStudent = s),
                    hint: Text(_students.isEmpty
                        ? translate('no_students_assigned')
                        : 'Select a student'),
                  ),
                ),
                const SizedBox(height: 24),
                Text(translate('generate_report'),
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                if (_generating)
                  const Center(child: CircularProgressIndicator(color: Color(0xFF5C6BC0)))
                else ...[
                  _reportButton(
                    translate('weekly_report'),
                    Icons.calendar_view_week,
                    () => _generateReport(translate('weekly_report')),
                  ),
                  const SizedBox(height: 12),
                  _reportButton(
                    translate('monthly_report'),
                    Icons.calendar_month,
                    () => _generateReport(translate('monthly_report')),
                  ),
                ],
                const SizedBox(height: 28),
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5C6BC0).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF5C6BC0).withValues(alpha: 0.3)),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('📋 ${translate('report_generator')}:',
                          style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      _bulletPoint(translate('emotion_learning_progress')),
                      _bulletPoint(translate('behavior_trigger_logs')),
                      _bulletPoint(translate('session_notes')),
                      _bulletPoint(
                          '${translate('share_with_parent')} / ${translate('share_with_therapist')}'),
                    ]),
                  ),
                ),
              ]),
            ),
    );
  }

  Widget _reportButton(String label, IconData icon, VoidCallback onTap) => FadeInLeft(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(
              color: const Color(0xFF5C6BC0).withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: const Color(0xFF5C6BC0).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: const Color(0xFF5C6BC0), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(label,
              style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700))),
          const Icon(Icons.picture_as_pdf, color: Color(0xFF5C6BC0)),
        ]),
      ),
    ),
  );

  Widget _bulletPoint(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(children: [
      const Icon(Icons.check_circle, size: 14, color: Color(0xFF5C6BC0)),
      const SizedBox(width: 6),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
    ]),
  );
}
