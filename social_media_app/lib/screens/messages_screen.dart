// messages_screen.dart
// Changes from original:
//   - Reads conversations from AppState instead of dummyMessages
//   - Tapping a tile marks it as read + opens a full ChatScreen
//   - Compose (pencil) button opens a contact picker sheet
//   - Unread badge on nav auto-decrements when conversations are opened

import 'package:flutter/material.dart';
import '../state/app_state.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    // Split into unread / read sections — same as original UI
    final unreadIdx = <int>[];
    final readIdx = <int>[];
    for (int i = 0; i < state.conversations.length; i++) {
      if (state.conversations[i].unreadCount > 0) unreadIdx.add(i);
      else readIdx.add(i);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFF),
        elevation: 0,
        centerTitle: false,
        title: const Text('Messages', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF0D0D1A), letterSpacing: -0.8)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => _showContactPicker(context, state),
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)]),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              const Color(0xFF6C63FF).withOpacity(0.0),
              const Color(0xFF6C63FF).withOpacity(0.25),
              const Color(0xFF6C63FF).withOpacity(0.0),
            ]),
          )),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          if (unreadIdx.isNotEmpty) ...[
            _SectionLabel(label: 'Unread', count: unreadIdx.length),
            ...unreadIdx.map((i) => _MessageTile(
              item: state.conversations[i],
              onTap: () => _openChat(context, state, i),
            )),
            const SizedBox(height: 8),
          ],
          if (readIdx.isNotEmpty) ...[
            _SectionLabel(label: 'All Messages', count: readIdx.length),
            ...readIdx.map((i) => _MessageTile(
              item: state.conversations[i],
              onTap: () => _openChat(context, state, i),
            )),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Opens chat + marks conversation as read (badge decrements)
  void _openChat(BuildContext context, AppState state, int index) {
    state.markConversationRead(index); // ← clears unread count
    Navigator.push(context, MaterialPageRoute(
      // AppStateProvider must be passed through Navigator so ChatScreen can access state
      builder: (_) => AppStateProvider(state: state, child: ChatScreen(index: index)),
    ));
  }

  // Shows list of all conversations to start a new message
  void _showContactPicker(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: 360,
        decoration: const BoxDecoration(color: Color(0xFFFAFAFF), borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(children: [
          Container(margin: const EdgeInsets.only(top: 12), width: 40, height: 4,
              decoration: BoxDecoration(color: const Color(0xFFB0B0C8), borderRadius: BorderRadius.circular(2))),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: Align(alignment: Alignment.centerLeft, child: Text('New Message', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF0D0D1A)))),
          ),
          Divider(height: 1, color: const Color(0xFF6C63FF).withOpacity(0.1)),
          Expanded(
            child: ListView.builder(
              itemCount: state.conversations.length,
              itemBuilder: (_, i) => ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                leading: Container(width: 42, height: 42,
                    decoration: BoxDecoration(shape: BoxShape.circle,
                        gradient: const LinearGradient(colors: [Color(0xFF2A2A3A), Color(0xFF1A1A2E)]),
                        border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3), width: 1.5)),
                    child: Center(child: Text(state.conversations[i].initials, style: const TextStyle(color: Color(0xFFE0E0F0), fontWeight: FontWeight.w600, fontSize: 13)))),
                title: Text(state.conversations[i].name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5, color: Color(0xFF0D0D1A))),
                onTap: () {
                  Navigator.pop(ctx);
                  _openChat(context, state, i);
                },
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Full Chat Screen ──────────────────────────────────────────
// Opened when a conversation tile is tapped.
// Displays message history and an input bar to send new messages.

class ChatScreen extends StatefulWidget {
  final int index; // Index into state.conversations
  const ChatScreen({super.key, required this.index});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(AppState state) {
    if (_ctrl.text.trim().isEmpty) return;
    state.sendMessage(widget.index, _ctrl.text.trim()); // ← adds to conversation
    _ctrl.clear();
    // Scroll to bottom after rebuild
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final conv = state.conversations[widget.index];

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: Color(0xFF0D0D1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(children: [
          Stack(children: [
            Container(width: 36, height: 36,
                decoration: BoxDecoration(shape: BoxShape.circle,
                    gradient: const LinearGradient(colors: [Color(0xFF2A2A3A), Color(0xFF1A1A2E)]),
                    border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3), width: 1.5)),
                child: Center(child: Text(conv.initials, style: const TextStyle(color: Color(0xFFE0E0F0), fontWeight: FontWeight.w600, fontSize: 12)))),
            if (conv.isOnline)
              Positioned(bottom: 0, right: 0,
                  child: Container(width: 10, height: 10,
                      decoration: BoxDecoration(color: const Color(0xFF00C896), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)))),
          ]),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(conv.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF0D0D1A), letterSpacing: -0.2)),
            if (conv.isOnline)
              const Text('Online', style: TextStyle(fontSize: 11, color: Color(0xFF00C896), fontWeight: FontWeight.w500)),
          ]),
        ]),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              const Color(0xFF6C63FF).withOpacity(0.0),
              const Color(0xFF6C63FF).withOpacity(0.25),
              const Color(0xFF6C63FF).withOpacity(0.0),
            ]),
          )),
        ),
      ),
      body: Column(children: [
        // Messages list
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: conv.messages.length,
            itemBuilder: (_, i) {
              final msg = conv.messages[i];
              final isMine = msg.isMine;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Their avatar on the left
                    if (!isMine) ...[
                      Container(width: 28, height: 28,
                          decoration: BoxDecoration(shape: BoxShape.circle,
                              gradient: const LinearGradient(colors: [Color(0xFF2A2A3A), Color(0xFF1A1A2E)]),
                              border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3), width: 1)),
                          child: Center(child: Text(conv.initials, style: const TextStyle(color: Color(0xFFE0E0F0), fontSize: 9, fontWeight: FontWeight.w600)))),
                      const SizedBox(width: 6),
                    ],
                    // Message bubble
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: isMine ? const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)]) : null,
                          color: isMine ? null : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(18),
                            topRight: const Radius.circular(18),
                            bottomLeft: Radius.circular(isMine ? 18 : 4),
                            bottomRight: Radius.circular(isMine ? 4 : 18),
                          ),
                          boxShadow: [BoxShadow(
                            color: isMine ? const Color(0xFF6C63FF).withOpacity(0.25) : Colors.black.withOpacity(0.05),
                            blurRadius: 8, offset: const Offset(0, 2),
                          )],
                        ),
                        child: Text(msg.text,
                            style: TextStyle(fontSize: 14, color: isMine ? Colors.white : const Color(0xFF0D0D1A), height: 1.4)),
                      ),
                    ),
                    if (isMine) const SizedBox(width: 4),
                  ],
                ),
              );
            },
          ),
        ),
        // Input bar
        Container(
          padding: EdgeInsets.only(left: 16, right: 16, top: 10, bottom: MediaQuery.of(context).padding.bottom + 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFF),
            border: Border(top: BorderSide(color: const Color(0xFF6C63FF).withOpacity(0.1), width: 1)),
          ),
          child: Row(children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.2), width: 1.5),
                ),
                child: TextField(
                  controller: _ctrl,
                  maxLines: null,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF0D0D1A)),
                  decoration: const InputDecoration(
                    hintText: 'Message...',
                    hintStyle: TextStyle(color: Color(0xFFB0B0C8), fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onSubmitted: (_) => _send(state),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _send(state),
              child: Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)]),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ── Supporting widgets ────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  final int count;
  const _SectionLabel({required this.label, required this.count});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Row(children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF9090A8), letterSpacing: 0.4)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
          decoration: BoxDecoration(color: const Color(0xFF6C63FF).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
          child: Text('$count', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF6C63FF))),
        ),
      ]),
    );
  }
}

class _MessageTile extends StatelessWidget {
  final MutableConversation item;
  final VoidCallback onTap;
  const _MessageTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasUnread = item.unreadCount > 0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        decoration: BoxDecoration(
          color: hasUnread ? Colors.white : const Color(0xFFFAFAFF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: hasUnread ? const Color(0xFF6C63FF).withOpacity(0.15) : Colors.transparent, width: 1),
          boxShadow: hasUnread ? [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.07), blurRadius: 12, offset: const Offset(0, 2))] : [],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            Stack(children: [
              Container(width: 48, height: 48,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [Color(0xFF2A2A3A), Color(0xFF1A1A2E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3), width: 1.5)),
                  child: Center(child: Text(item.initials, style: const TextStyle(color: Color(0xFFE0E0F0), fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 0.5)))),
              if (item.isOnline)
                Positioned(bottom: 1, right: 1,
                    child: Container(width: 12, height: 12,
                        decoration: BoxDecoration(color: const Color(0xFF00C896), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
            ]),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(item.name, style: TextStyle(fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w600, fontSize: 14.5, color: const Color(0xFF0D0D1A))),
                const Spacer(),
                Text(item.timeAgo, style: TextStyle(fontSize: 12, color: hasUnread ? const Color(0xFF6C63FF) : const Color(0xFF9090A8), fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w400)),
              ]),
              const SizedBox(height: 3),
              Row(children: [
                Expanded(child: Text(item.lastMessage,
                    style: TextStyle(fontSize: 13.5, color: hasUnread ? const Color(0xFF3A3A5C) : const Color(0xFFB0B0C8), fontWeight: hasUnread ? FontWeight.w500 : FontWeight.w400),
                    maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (hasUnread) ...[
                  const SizedBox(width: 8),
                  Container(width: 20, height: 20,
                      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)]), shape: BoxShape.circle),
                      child: Center(child: Text('${item.unreadCount}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)))),
                ],
              ]),
            ])),
          ]),
        ),
      ),
    );
  }
}