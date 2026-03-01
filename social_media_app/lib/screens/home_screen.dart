// home_screen.dart
// Changes from original:
//   - Reads posts from AppState (MutablePost list) instead of dummyPosts
//   - Added FAB (+) button that opens a "New Post" bottom sheet
//   - New posts appear instantly at the top of the feed

import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/thread_post.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFF),
      appBar: _buildAppBar(),
      body: ListView.builder(
        physics: const BouncingScrollPhysics(),
        itemCount: state.posts.length,
        itemBuilder: (context, index) {
          return ThreadPostWidget(
            post: state.posts[index], // ← MutablePost from state
            showDivider: index < state.posts.length - 1,
          );
        },
      ),
      // Floating button to create a new post
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreatePostSheet(context, state),
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 6,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFFAFAFF),
      elevation: 0,
      centerTitle: true,
      title: ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)]).createShader(bounds),
        child: const Text('Arxx', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -1.5, color: Colors.white)),
      ),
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
    );
  }

  // ── New Post Sheet ────────────────────────────────────────
  void _showCreatePostSheet(BuildContext context, AppState state) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFAFAFF),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(margin: const EdgeInsets.only(top: 12), width: 40, height: 4,
                decoration: BoxDecoration(color: const Color(0xFFB0B0C8), borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(children: [
                const Text('New Post', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF0D0D1A))),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    if (ctrl.text.trim().isNotEmpty) {
                      state.createPost(ctrl.text.trim()); // ← adds to feed + profile
                      Navigator.pop(ctx);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)]),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 3))],
                    ),
                    child: const Text('Post', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                  ),
                ),
              ]),
            ),
            Divider(height: 1, color: const Color(0xFF6C63FF).withOpacity(0.1)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: TextField(
                controller: ctrl,
                autofocus: true,
                maxLines: 5,
                minLines: 3,
                style: const TextStyle(fontSize: 16, color: Color(0xFF0D0D1A), height: 1.5),
                decoration: const InputDecoration(
                  hintText: "What's on your mind?",
                  hintStyle: TextStyle(color: Color(0xFFB0B0C8), fontSize: 16),
                  border: InputBorder.none,
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}