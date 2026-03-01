// notifications_screen.dart
// Changes from original:
//   - Follow/Following button wired to state.toggleFollowBack()
//   - Button state (followed or not) read from state.followedBackNames

import 'package:flutter/material.dart';
import '../state/app_state.dart';

class NotificationItem {
  final String name;
  final String initials;
  final String action;
  final String timeAgo;
  final String? postPreview;
  const NotificationItem({required this.name, required this.initials, required this.action, required this.timeAgo, this.postPreview});
}

final List<NotificationItem> dummyNotifications = [
  NotificationItem(name: 'Theo Nakamura', initials: 'TN', action: 'started following you', timeAgo: '2m'),
  NotificationItem(name: 'Lyra Osei', initials: 'LO', action: 'started following you', timeAgo: '14m'),
  NotificationItem(name: 'Kaspar Wells', initials: 'KW', action: 'liked your post', timeAgo: '1h', postPreview: 'Finally upgraded my gaming setup...'),
  NotificationItem(name: 'Soren Adler', initials: 'SA', action: 'started following you', timeAgo: '2h'),
  NotificationItem(name: 'Ida Crane', initials: 'IC', action: 'commented on your post', timeAgo: '3h', postPreview: 'Finally upgraded my gaming setup...'),
  NotificationItem(name: 'Marco Reyes', initials: 'MR', action: 'started following you', timeAgo: '5h'),
  NotificationItem(name: 'Zara Kim', initials: 'ZK', action: 'liked your post', timeAgo: '7h', postPreview: 'Constraints are a gift...'),
  NotificationItem(name: 'Felix Ortega', initials: 'FO', action: 'started following you', timeAgo: '1d'),
  NotificationItem(name: 'Nina Wolff', initials: 'NW', action: 'reposted your post', timeAgo: '1d', postPreview: 'Every redesign starts with someone...'),
  NotificationItem(name: 'Dean Park', initials: 'DP', action: 'started following you', timeAgo: '2d'),
];

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final followers = dummyNotifications.where((n) => n.action == 'started following you').toList();
    final activity = dummyNotifications.where((n) => n.action != 'started following you').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFF),
        elevation: 0,
        centerTitle: false,
        title: const Text('Activity', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF0D0D1A), letterSpacing: -0.8)),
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
          _SectionHeader(icon: Icons.person_add_rounded, label: 'New Followers', count: followers.length),
          ...followers.map((n) => _FollowerTile(
            item: n,
            // Read live follow state from AppState
            followedBack: state.followedBackNames.contains(n.name),
            // Write: toggle and rebuild
            onFollowBack: () => state.toggleFollowBack(n.name),
          )),
          const SizedBox(height: 8),
          _SectionHeader(icon: Icons.favorite_rounded, label: 'Likes & Replies', count: activity.length),
          ...activity.map((n) => _ActivityTile(item: n)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  const _SectionHeader({required this.icon, required this.label, required this.count});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(children: [
        Container(width: 30, height: 30,
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)]), borderRadius: BorderRadius.circular(9)),
            child: Icon(icon, color: Colors.white, size: 16)),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF0D0D1A), letterSpacing: -0.3)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: const Color(0xFF6C63FF).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
          child: Text('$count', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF6C63FF))),
        ),
      ]),
    );
  }
}

class _FollowerTile extends StatelessWidget {
  final NotificationItem item;
  final bool followedBack;
  final VoidCallback onFollowBack;
  const _FollowerTile({required this.item, required this.followedBack, required this.onFollowBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.08), width: 1),
        boxShadow: [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          Stack(children: [
            _NotifAvatar(initials: item.initials),
            Positioned(bottom: 0, right: 0,
                child: Container(width: 14, height: 14,
                    decoration: BoxDecoration(color: const Color(0xFF6C63FF), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                    child: const Icon(Icons.person_add_rounded, size: 8, color: Colors.white))),
          ]),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF0D0D1A))),
              const SizedBox(width: 6),
              Text(item.timeAgo, style: const TextStyle(fontSize: 12, color: Color(0xFF9090A8))),
            ]),
            const SizedBox(height: 2),
            const Text('started following you', style: TextStyle(fontSize: 13, color: Color(0xFF6060A0))),
          ])),
          const SizedBox(width: 10),
          // Animated follow/following toggle button
          GestureDetector(
            onTap: onFollowBack,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                gradient: followedBack ? null : const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)]),
                border: followedBack ? Border.all(color: const Color(0xFF6C63FF).withOpacity(0.4), width: 1.5) : null,
                borderRadius: BorderRadius.circular(10),
                boxShadow: followedBack ? [] : [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: Text(
                followedBack ? 'Following' : 'Follow',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: followedBack ? const Color(0xFF6C63FF) : Colors.white),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final NotificationItem item;
  const _ActivityTile({required this.item});

  IconData get _icon {
    if (item.action.contains('liked')) return Icons.favorite_rounded;
    if (item.action.contains('comment')) return Icons.chat_bubble_rounded;
    if (item.action.contains('reposted')) return Icons.repeat_rounded;
    return Icons.notifications_rounded;
  }

  Color get _iconColor {
    if (item.action.contains('liked')) return const Color(0xFFFF4D6D);
    if (item.action.contains('comment')) return const Color(0xFF6C63FF);
    if (item.action.contains('reposted')) return const Color(0xFF00C896);
    return const Color(0xFF9090A8);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [
          _NotifAvatar(initials: item.initials),
          Positioned(bottom: 0, right: 0,
              child: Container(width: 16, height: 16,
                  decoration: BoxDecoration(color: _iconColor, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                  child: Icon(_icon, size: 9, color: Colors.white))),
        ]),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF0D0D1A))),
            const SizedBox(width: 6),
            Text(item.timeAgo, style: const TextStyle(fontSize: 12, color: Color(0xFF9090A8))),
          ]),
          const SizedBox(height: 2),
          Text(item.action, style: const TextStyle(fontSize: 13, color: Color(0xFF6060A0))),
          if (item.postPreview != null) ...[
            const SizedBox(height: 4),
            Text(item.postPreview!, style: const TextStyle(fontSize: 12.5, color: Color(0xFFB0B0C8), fontStyle: FontStyle.italic),
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
          const SizedBox(height: 10),
          Container(height: 1, color: const Color(0xFF6C63FF).withOpacity(0.06)),
        ])),
      ]),
    );
  }
}

class _NotifAvatar extends StatelessWidget {
  final String initials;
  const _NotifAvatar({required this.initials});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46, height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [Color(0xFF2A2A3A), Color(0xFF1A1A2E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3), width: 1.5),
      ),
      child: Center(child: Text(initials, style: const TextStyle(color: Color(0xFFE0E0F0), fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 0.5))),
    );
  }
}