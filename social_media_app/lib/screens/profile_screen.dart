// profile_screen.dart
// Changes from original:
//   - Reads profile + posts from AppState instead of dummyProfile
//   - Edit Profile button opens a functional bottom sheet
//   - Name, handle, bio, followers, following update live after saving

import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/profile_header.dart';
import '../widgets/thread_post.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFF),
        elevation: 0,
        centerTitle: true,
        title: const Text('Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0D0D1A), letterSpacing: -0.3)),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 12),
              child: Icon(Icons.tune_rounded, color: Colors.grey.shade500, size: 22)),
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
          // ProfileHeader now reads from live state and opens the edit sheet
          ProfileHeader(
            profile: state.profile, // ← live MutableProfile
            onEditTap: () => _showEditSheet(context, state), // ← opens edit sheet
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              _TabItem(label: 'Threads', isActive: true),
              const SizedBox(width: 24),
              _TabItem(label: 'Replies', isActive: false),
            ]),
          ),
          const SizedBox(height: 4),
          // Posts from state — includes any newly created posts
          ...state.myPosts.asMap().entries.map((entry) {
            return ThreadPostWidget(
              post: entry.value,
              showDivider: entry.key < state.myPosts.length - 1,
            );
          }),
        ],
      ),
    );
  }

  // ── Edit Profile Sheet ────────────────────────────────────
  void _showEditSheet(BuildContext context, AppState state) {
    // Pre-fill fields with current profile values
    final nameCtrl = TextEditingController(text: state.profile.name);
    final handleCtrl = TextEditingController(text: state.profile.handle);
    final bioCtrl = TextEditingController(text: state.profile.bio);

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
                const Text('Edit Profile', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF0D0D1A))),
                const Spacer(),
                // Save button — calls state.updateProfile()
                GestureDetector(
                  onTap: () {
                    if (nameCtrl.text.trim().isNotEmpty) {
                      state.updateProfile(
                        name: nameCtrl.text.trim(),
                        handle: handleCtrl.text.trim(),
                        bio: bioCtrl.text.trim(),
                      );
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
                    child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                  ),
                ),
              ]),
            ),
            Divider(height: 1, color: const Color(0xFF6C63FF).withOpacity(0.1)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(children: [
                _editField(ctrl: nameCtrl, label: 'Name', hint: 'Your display name'),
                const SizedBox(height: 14),
                _editField(ctrl: handleCtrl, label: 'Username', hint: 'your_handle', prefix: '@'),
                const SizedBox(height: 14),
                _editField(ctrl: bioCtrl, label: 'Bio', hint: 'Tell people about yourself', maxLines: 4),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _editField({required TextEditingController ctrl, required String label, required String hint, String? prefix, int maxLines = 1}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF6C63FF), letterSpacing: 0.3)),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.2), width: 1.5),
        ),
        child: TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 14.5, color: Color(0xFF0D0D1A)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFB0B0C8), fontSize: 14),
            prefixText: prefix,
            prefixStyle: const TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.w600, fontSize: 14.5),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ),
    ]);
  }
}

class _TabItem extends StatelessWidget {
  final String label;
  final bool isActive;
  const _TabItem({required this.label, required this.isActive});
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(label, style: TextStyle(fontWeight: isActive ? FontWeight.w700 : FontWeight.w500, fontSize: 15,
          color: isActive ? const Color(0xFF0D0D1A) : const Color(0xFFB0B0C8))),
      const SizedBox(height: 6),
      if (isActive)
        Container(width: 48, height: 2.5, decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)]),
          borderRadius: BorderRadius.circular(2),
        )),
    ]);
  }
}