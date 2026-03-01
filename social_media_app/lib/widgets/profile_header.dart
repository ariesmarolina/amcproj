// profile_header.dart
// Changes from original:
//   - Accepts MutableProfile instead of UserProfile
//   - Edit Profile button now calls onEditTap callback (wired in profile_screen)
//   - Stats display name/handle/bio/followers/following from live state

import 'dart:convert';
import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../utils/profile_image.dart';

class ProfileHeader extends StatelessWidget {
  final MutableProfile profile;
  final VoidCallback onEditTap; // Called when Edit Profile is tapped

  const ProfileHeader({super.key, required this.profile, required this.onEditTap});

  String _fmt(int n) => n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';

  @override
  Widget build(BuildContext context) {
    final imageBytes = base64Decode(ariesProfileBase64);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name — updates live when edited
                  Text(profile.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: Color(0xFF0D0D1A))),
                  const SizedBox(height: 3),
                  // Handle — updates live when edited
                  Text('@${profile.handle}', style: const TextStyle(fontSize: 14, color: Color(0xFF6C63FF), fontWeight: FontWeight.w600)),
                ],
              )),
              // Profile photo with purple glow ring
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.4), blurRadius: 16, spreadRadius: 2)]),
                child: Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF6C63FF), width: 2.5)),
                  child: ClipOval(child: Image.memory(imageBytes, fit: BoxFit.cover)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Bio — updates live when edited
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(profile.bio, style: const TextStyle(fontSize: 14.5, height: 1.5, color: Color(0xFF3A3A5C), letterSpacing: -0.1)),
        ),
        const SizedBox(height: 16),
        // Stats row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            _StatChip(value: _fmt(profile.followers), label: 'followers'),
            const SizedBox(width: 16),
            _StatChip(value: _fmt(profile.following), label: 'following'),
          ]),
        ),
        const SizedBox(height: 18),
        // Edit Profile button — now calls onEditTap
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GestureDetector(
            onTap: onEditTap, // ← wired to open the edit sheet
            child: Container(
              width: double.infinity, height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.35), width: 1.5),
                boxShadow: [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.07), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.edit_rounded, size: 16, color: Color(0xFF6C63FF)),
                SizedBox(width: 7),
                Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF6C63FF))),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Container(height: 1, decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            const Color(0xFF6C63FF).withOpacity(0.0),
            const Color(0xFF6C63FF).withOpacity(0.3),
            const Color(0xFF6C63FF).withOpacity(0.0),
          ]),
        )),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String value;
  final String label;
  const _StatChip({required this.value, required this.label});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF0D0D1A))),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 14, color: Color(0xFF9090A8), fontWeight: FontWeight.w500)),
    ]);
  }
}