// thread_post.dart — now fully interactive
// Changes from original:
//   - Accepts MutablePost instead of ThreadPost
//   - Like button toggles red heart + updates count
//   - Repost button toggles green + updates count
//   - Comment button opens a bottom sheet to read & write comments

import 'dart:convert';
import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../utils/profile_image.dart';

// Decoded once at top level — performance optimization
final _ariesBytes = base64Decode(ariesProfileBase64);

class ThreadPostWidget extends StatelessWidget {
  final MutablePost post;
  final bool showDivider;

  const ThreadPostWidget({super.key, required this.post, this.showDivider = true});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final isAries = post.handle == 'ariesmarolina';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar + vertical thread line
              Column(children: [
                isAries ? _AriesAvatar() : _InitialsAvatar(text: post.avatarText),
                const SizedBox(height: 8),
                Container(
                  width: 2,
                  height: post.imageUrl != null ? 110 : 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ]),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(children: [
                      Text(post.username, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, letterSpacing: -0.2, color: Color(0xFF0D0D1A))),
                      const Spacer(),
                      Text(post.timeAgo, style: const TextStyle(color: Color(0xFF9090A8), fontSize: 12.5)),
                      const SizedBox(width: 8),
                      const Icon(Icons.more_horiz, size: 18, color: Color(0xFFB0B0C8)),
                    ]),
                    const SizedBox(height: 5),
                    Text(post.content, style: const TextStyle(fontSize: 14.5, height: 1.5, color: Color(0xFF1A1A2E), letterSpacing: -0.1)),
                    // Images
                    if (post.imageUrl != null) ...[
                      const SizedBox(height: 10),
                      if (post.extraImageUrl != null)
                        Row(children: [
                          Expanded(child: _PostImage(url: post.imageUrl!, height: 155)),
                          const SizedBox(width: 6),
                          Expanded(child: _PostImage(url: post.extraImageUrl!, height: 155)),
                        ])
                      else
                        _PostImage(url: post.imageUrl!, height: 200),
                    ],
                    const SizedBox(height: 12),
                    // Interactive action buttons
                    _ActionRow(post: post, state: state, context: context),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Container(height: 1, decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              const Color(0xFF6C63FF).withOpacity(0.0),
              const Color(0xFF6C63FF).withOpacity(0.12),
              const Color(0xFF6C63FF).withOpacity(0.0),
            ]),
          )),
      ],
    );
  }
}

// ── Avatars ───────────────────────────────────────────────────

class _AriesAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42, height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF6C63FF), width: 2),
        boxShadow: [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: ClipOval(child: Image.memory(_ariesBytes, fit: BoxFit.cover, width: 42, height: 42)),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  final String text;
  const _InitialsAvatar({required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42, height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [Color(0xFF2A2A3A), Color(0xFF1A1A2E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3), width: 1.5),
      ),
      child: Center(child: Text(text, style: const TextStyle(color: Color(0xFFE0E0F0), fontWeight: FontWeight.w600, fontSize: 13, letterSpacing: 0.5))),
    );
  }
}

// ── Post Image ────────────────────────────────────────────────

class _PostImage extends StatelessWidget {
  final String url;
  final double height;
  const _PostImage({required this.url, required this.height});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(height: height, width: double.infinity,
        child: Image.network(url, fit: BoxFit.cover,
          loadingBuilder: (c, child, p) => p == null ? child
              : Container(color: const Color(0xFFF0F0FA), child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF6C63FF)))),
          errorBuilder: (c, e, s) => Container(color: const Color(0xFFF0F0FA), child: const Center(child: Icon(Icons.broken_image_outlined, size: 36, color: Color(0xFFB0B0C8)))),
        ),
      ),
    );
  }
}

// ── Interactive Action Row ────────────────────────────────────

class _ActionRow extends StatelessWidget {
  final MutablePost post;
  final AppState state;
  final BuildContext context;
  const _ActionRow({required this.post, required this.state, required this.context});

  String _fmt(int n) => n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';

  @override
  Widget build(BuildContext ctx) {
    return Row(children: [
      // ── Like button ── taps toggle heart red / grey
      GestureDetector(
        onTap: () => state.toggleLike(post.id),
        child: Row(children: [
          Icon(
            post.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 20,
            color: post.isLiked ? const Color(0xFFFF4D6D) : const Color(0xFF9090A8),
          ),
          const SizedBox(width: 4),
          Text(_fmt(post.likes), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500,
              color: post.isLiked ? const Color(0xFFFF4D6D) : const Color(0xFF9090A8))),
        ]),
      ),
      const SizedBox(width: 18),
      // ── Comment button ── opens bottom sheet
      GestureDetector(
        onTap: () => _openCommentSheet(context),
        child: Row(children: [
          const Icon(Icons.chat_bubble_outline_rounded, size: 20, color: Color(0xFF9090A8)),
          const SizedBox(width: 4),
          Text(_fmt(post.comments), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Color(0xFF9090A8))),
        ]),
      ),
      const SizedBox(width: 18),
      // ── Repost button ── taps toggle green / grey
      GestureDetector(
        onTap: () => state.toggleRepost(post.id),
        child: Row(children: [
          Icon(Icons.repeat_rounded, size: 20,
              color: post.isReposted ? const Color(0xFF00C896) : const Color(0xFF9090A8)),
          const SizedBox(width: 4),
          Text(_fmt(post.reposts), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500,
              color: post.isReposted ? const Color(0xFF00C896) : const Color(0xFF9090A8))),
        ]),
      ),
      const SizedBox(width: 18),
      const Icon(Icons.ios_share_outlined, size: 20, color: Color(0xFF9090A8)),
    ]);
  }

  void _openCommentSheet(BuildContext ctx) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (sheetCtx, setSheet) {
          final appState = AppStateProvider.of(ctx);
          return Container(
            height: MediaQuery.of(sheetCtx).size.height * 0.75,
            decoration: const BoxDecoration(
              color: Color(0xFFFAFAFF),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(children: [
              // Handle bar
              Container(margin: const EdgeInsets.only(top: 12), width: 40, height: 4,
                  decoration: BoxDecoration(color: const Color(0xFFB0B0C8), borderRadius: BorderRadius.circular(2))),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: Row(children: [
                  const Text('Comments', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF0D0D1A))),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: const Color(0xFF6C63FF).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                    child: Text('${post.comments}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF6C63FF))),
                  ),
                ]),
              ),
              Divider(height: 1, color: const Color(0xFF6C63FF).withOpacity(0.1)),
              // Comments list
              Expanded(
                child: post.commentList.isEmpty
                    ? const Center(child: Text('No comments yet.\nBe the first!', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9090A8), fontSize: 14, height: 1.6)))
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: post.commentList.length,
                  itemBuilder: (_, i) {
                    final c = post.commentList[i];
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(width: 36, height: 36,
                            decoration: BoxDecoration(shape: BoxShape.circle,
                                gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)])),
                            child: Center(child: Text(c.avatarText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)))),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Text(c.username, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF0D0D1A))),
                            const SizedBox(width: 6),
                            Text(c.timeAgo, style: const TextStyle(fontSize: 11, color: Color(0xFF9090A8))),
                          ]),
                          const SizedBox(height: 3),
                          Text(c.content, style: const TextStyle(fontSize: 13.5, color: Color(0xFF1A1A2E), height: 1.4)),
                        ])),
                      ]),
                    );
                  },
                ),
              ),
              // Input row
              Padding(
                padding: EdgeInsets.only(left: 16, right: 16, top: 8, bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 16),
                child: Row(children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.25), width: 1.5),
                      ),
                      child: TextField(
                        controller: ctrl,
                        style: const TextStyle(fontSize: 14, color: Color(0xFF0D0D1A)),
                        decoration: const InputDecoration(
                          hintText: 'Write a comment...',
                          hintStyle: TextStyle(color: Color(0xFFB0B0C8), fontSize: 14),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      if (ctrl.text.trim().isNotEmpty) {
                        appState.addComment(post.id, ctrl.text.trim());
                        ctrl.clear();
                        setSheet(() {}); // Rebuild the sheet to show new comment
                      }
                    },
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
        },
      ),
    );
  }
}