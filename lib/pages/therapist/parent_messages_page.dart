import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/database_helper.dart';

/// 📩 Parent Messages Page — compose & send therapy recommendations
class ParentMessagesPage extends StatefulWidget {
  final int childId;
  final String childName;
  const ParentMessagesPage({super.key, required this.childId, required this.childName});

  @override
  State<ParentMessagesPage> createState() => _ParentMessagesPageState();
}

class _ParentMessagesPageState extends State<ParentMessagesPage> {
  final _db = DatabaseHelper.instance;
  final _msgCtrl = TextEditingController();
  List<Map<String, dynamic>> _messages = [];
  bool _loading = true;

  static const _pink = Color(0xFFE91E63);

  final _suggestions = [
    'Practice emotion flashcards daily for 10 minutes',
    'Encourage the child to identify emotions in cartoons',
    'Repeat voice emotion exercises twice per week',
    'Read social-story books with your child before bedtime',
    'Use mirror exercises to practice facial expressions',
  ];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final m = await _db.getMessagesByChild(widget.childId);
    if (mounted) setState(() { _messages = m; _loading = false; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF0F4FF),
    appBar: AppBar(
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_pink, Color(0xFF191654)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Parent Messages', style: GoogleFonts.outfit(
            fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
        Text(widget.childName, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ]),
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    body: Column(children: [
      // Compose area
      Container(
        color: Colors.white,
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Quick Suggestions', style: GoogleFonts.outfit(
              fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
          const SizedBox(height: 8),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _suggestions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => _msgCtrl.text = _suggestions[i],
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _pink.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _pink.withValues(alpha: 0.3)),
                  ),
                  child: Text(_suggestions[i].split(' ').take(4).join(' ') + '...',
                      style: TextStyle(fontSize: 11, color: _pink, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: TextField(
              controller: _msgCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Type recommendation message...',
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.all(14),
              ),
            )),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_pink, Color(0xFF9C27B0)]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
              ),
            ),
          ]),
        ]),
      ),

      // History
      Expanded(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: _pink))
            : _messages.isEmpty
                ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('📩', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    Text('No messages sent yet', style: GoogleFonts.outfit(
                        fontSize: 15, color: Colors.grey, fontWeight: FontWeight.w600)),
                  ]))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) => _msgCard(_messages[i]),
                  ),
      ),
    ]),
  );

  Widget _msgCard(Map<String, dynamic> m) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 8, offset: const Offset(0, 3),
      )],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _pink.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text('Sent to Parent',
              style: TextStyle(fontSize: 11, color: _pink, fontWeight: FontWeight.w600)),
        ),
        const Spacer(),
        Text(
          (m['sent_date'] as String).length > 10
              ? (m['sent_date'] as String).substring(0, 10)
              : m['sent_date'] as String,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ]),
      const SizedBox(height: 8),
      Text(m['message'] as String,
          style: const TextStyle(fontSize: 13, color: Color(0xFF333333), height: 1.4)),
    ]),
  );

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    await _db.insertParentMessage({
      'child_id': widget.childId,
      'message': text,
      'sent_date': DateTime.now().toIso8601String(),
    });
    _msgCtrl.clear();
    _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Message sent to parent ✓'),
          backgroundColor: _pink,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
}
