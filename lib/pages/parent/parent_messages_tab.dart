import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../../database/database_helper.dart';
import '../../providers/language_provider.dart';
import '../../localization/app_localizations.dart';

/// 💬 Parent Messages Tab — therapist messages + parent replies
class ParentMessagesTab extends StatefulWidget {
  const ParentMessagesTab({super.key});

  @override
  State<ParentMessagesTab> createState() => _ParentMessagesTabState();
}

class _ParentMessagesTabState extends State<ParentMessagesTab> {
  final _db      = DatabaseHelper.instance;
  final _ctrl    = TextEditingController();
  final _tts     = FlutterTts();
  final _scroll  = ScrollController();
  List<_ChatItem> _items = [];
  bool _loading  = true;
  bool _sending  = false;

  static const _purple = Color(0xFF7C4DFF);

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.4);
    _load();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final therapistMsgs = await _db.getAllParentMessages();
    final parentReplies = await _db.getAllParentReplies();

    final items = [
      ...therapistMsgs.map((m) => _ChatItem(
            text: m['message'] as String,
            date: m['sent_date'] as String,
            fromTherapist: true,
          )),
      ...parentReplies.map((m) => _ChatItem(
            text: m['message'] as String,
            date: m['sent_date'] as String,
            fromTherapist: false,
          )),
    ]..sort((a, b) => a.date.compareTo(b.date));

    if (mounted) setState(() { _items = items; _loading = false; });
    _scrollToBottom();
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    await _db.insertParentReply(text);
    _ctrl.clear();
    await _load();
    setState(() => _sending = false);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: _purple));
    }

    return Column(
      children: [
        // ── Header hint ──────────────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: _purple.withValues(alpha: 0.08),
          child: Text(translate('messages_hint'),
            style: GoogleFonts.inter(fontSize: 12, color: _purple)),
        ),

        // ── Chat list ────────────────────────────────────────────────────
        Expanded(
          child: _items.isEmpty
              ? _emptyState()
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  itemCount: _items.length,
                  itemBuilder: (_, i) => _buildBubble(_items[i]),
                ),
        ),

        // ── Compose box ──────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, -2),
            )],
          ),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: translate('type_message'),
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                  filled: true,
                  fillColor: const Color(0xFFF5F0FF),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _sending ? null : _send,
              child: Container(
                width: 46, height: 46,
                decoration: BoxDecoration(
                  color: _purple,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: _sending
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.send_rounded,
                        color: Colors.white, size: 20),
              ),
            ),
          ]),
        ),
      ],
    );
  }

  Widget _buildBubble(_ChatItem item) {
    final isTherapist = item.fromTherapist;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isTherapist ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isTherapist) ...[
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: _purple.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                  child: Text('🩺', style: TextStyle(fontSize: 16))),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isTherapist
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isTherapist
                        ? Colors.white
                        : _purple.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(14),
                      topRight: const Radius.circular(14),
                      bottomLeft: Radius.circular(isTherapist ? 4 : 14),
                      bottomRight: Radius.circular(isTherapist ? 14 : 4),
                    ),
                    boxShadow: [BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                    )],
                  ),
                  child: Text(item.text,
                      style: const TextStyle(fontSize: 13, height: 1.4)),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.date.length >= 10 ? item.date.substring(0, 10) : item.date,
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                    if (isTherapist) ...[
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => _speak(item.text),
                        child: const Icon(Icons.volume_up_rounded,
                            size: 14, color: Colors.grey),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!isTherapist) ...[
            const SizedBox(width: 8),
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: _purple.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                  child: Text('👨‍👩‍👧', style: TextStyle(fontSize: 16))),
            ),
          ],
        ],
      ),
    );
  }

  Widget _emptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('💬', style: TextStyle(fontSize: 52)),
        const SizedBox(height: 14),
        Text(translate('no_messages_yet'),
            style: GoogleFonts.outfit(
                fontSize: 17, fontWeight: FontWeight.w700,
                color: Colors.grey)),
        const SizedBox(height: 6),
        Text(translate('messages_empty_subtitle'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.5),
        ),
      ]),
    ),
  );
}

// ── Data model ─────────────────────────────────────────────────────────────

class _ChatItem {
  final String text, date;
  final bool fromTherapist;
  const _ChatItem(
      {required this.text, required this.date, required this.fromTherapist});
}
