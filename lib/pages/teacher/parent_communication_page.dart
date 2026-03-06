import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/language_provider.dart';
import '../../database/database_helper.dart';

/// 💬 Parent Communication — teachers send messages reusing existing parent_messages table
class ParentCommunicationPage extends StatefulWidget {
  final int teacherId;
  const ParentCommunicationPage({super.key, required this.teacherId});

  @override
  State<ParentCommunicationPage> createState() => _ParentCommunicationPageState();
}

class _ParentCommunicationPageState extends State<ParentCommunicationPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _messages = [];
  List<Map<String, dynamic>> _students = [];
  final _msgCtrl = TextEditingController();
  Map<String, dynamic>? _selectedStudent;
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final students = await _db.getStudentsByTeacher(widget.teacherId);
    if (_selectedStudent == null && students.isNotEmpty) {
      _selectedStudent = students.first;
    }
    final msgs = _selectedStudent != null
        ? await _db.getMessagesByChild(_selectedStudent!['id'] as int)
        : <Map<String, dynamic>>[];
    if (mounted) setState(() { _students = students; _messages = msgs; _loading = false; });
  }

  Future<void> _send() async {
    final txt = _msgCtrl.text.trim();
    if (txt.isEmpty || _selectedStudent == null) return;
    setState(() => _sending = true);
    await _db.insertTeacherMessageToParent(_selectedStudent!['id'] as int, txt);
    _msgCtrl.clear();
    await _load();
    setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      appBar: AppBar(
        title: Text(translate('parent_communication'), style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFFAD1457),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _students.isEmpty
              ? Center(child: Text(translate('no_students_assigned'), style: GoogleFonts.outfit(color: Colors.grey)))
              : Column(children: [
                  // Student selector
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: DropdownButtonFormField<Map<String, dynamic>>(
                      value: _selectedStudent,
                      decoration: InputDecoration(
                        labelText: translate('student_profiles'),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      items: _students.map((s) => DropdownMenuItem(
                          value: s, child: Text(s['name'] as String))).toList(),
                      onChanged: (s) { setState(() => _selectedStudent = s); _load(); },
                    ),
                  ),
                  // Messages list
                  Expanded(
                    child: _messages.isEmpty
                        ? Center(child: Text(translate('no_messages_yet'),
                            style: GoogleFonts.inter(color: Colors.grey)))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _messages.length,
                            itemBuilder: (_, i) {
                              final m = _messages[i];
                              return FadeInUp(
                                delay: Duration(milliseconds: i * 40),
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 10, left: 40),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFAD1457),
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(16),
                                        topRight: Radius.circular(16),
                                        bottomLeft: Radius.circular(16),
                                      ),
                                    ),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(m['message'] as String? ?? '',
                                          style: const TextStyle(color: Colors.white, fontSize: 14)),
                                      const SizedBox(height: 4),
                                      Text(
                                        (m['sent_date'] as String? ?? '').length > 16
                                            ? (m['sent_date'] as String).substring(0, 16)
                                            : (m['sent_date'] as String? ?? ''),
                                        style: const TextStyle(color: Colors.white60, fontSize: 10),
                                      ),
                                    ]),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  // Input bar
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, -2))],
                    ),
                    child: Row(children: [
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          decoration: InputDecoration(
                            hintText: translate('message_hint'),
                            filled: true,
                            fillColor: const Color(0xFFF5F5F5),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _sending
                          ? const SizedBox(width: 44, height: 44, child: CircularProgressIndicator(strokeWidth: 2))
                          : IconButton(
                              onPressed: _send,
                              icon: const Icon(Icons.send_rounded),
                              color: const Color(0xFFAD1457),
                              iconSize: 28,
                            ),
                    ]),
                  ),
                ]),
    );
  }
}
