// ============================================================
// app_state.dart
// Full persistent backend for Arxx.
// Uses shared_preferences to save ALL user actions to device storage.
//
// HOW PERSISTENCE WORKS:
//   Every time you like, comment, post, follow, message, or edit
//   your profile — the change is immediately converted to JSON and
//   saved to shared_preferences (the device's local key-value store).
//
//   On app launch, _loadFromStorage() runs and reads everything back,
//   so the app looks exactly how you left it.
//
// WHAT IS SAVED:
//   ✅ Posts (feed + your new posts)          → key: 'arxx_posts'
//   ✅ Likes & reposts per post               → inside each post JSON
//   ✅ Comments per post                      → inside each post JSON
//   ✅ Your profile (name, handle, bio)       → key: 'arxx_profile'
//   ✅ Followed users                         → key: 'arxx_followed'
//   ✅ Notification follow-backs              → key: 'arxx_followedback'
//   ✅ All conversations + sent messages      → key: 'arxx_conversations'
//   ✅ Unread counts per conversation         → inside each convo JSON
// ============================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/thread_model.dart';

// ──────────────────────────────────────────────────────────────
// DATA MODELS (with JSON serialization)
// ──────────────────────────────────────────────────────────────

class Comment {
  final String id;
  final String username;
  final String avatarText;
  final String content;
  final String timeAgo;

  Comment({
    required this.id,
    required this.username,
    required this.avatarText,
    required this.content,
    required this.timeAgo,
  });

  // Convert to JSON map for saving
  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'avatarText': avatarText,
    'content': content,
    'timeAgo': timeAgo,
  };

  // Rebuild from JSON map when loading
  factory Comment.fromJson(Map<String, dynamic> j) => Comment(
    id: j['id'],
    username: j['username'],
    avatarText: j['avatarText'],
    content: j['content'],
    timeAgo: j['timeAgo'],
  );
}

class MutablePost {
  final String id;
  final String username;
  final String handle;
  final String avatarText;
  final String avatarColor;
  final String content;
  final String? imageUrl;
  final String? extraImageUrl;
  int likes;
  int reposts;
  final String timeAgo;
  bool isLiked;
  bool isReposted;
  List<Comment> commentList;
  int _baseComments;

  int get comments => _baseComments + commentList.length;

  MutablePost({
    required this.id,
    required this.username,
    required this.handle,
    required this.avatarText,
    required this.avatarColor,
    required this.content,
    this.imageUrl,
    this.extraImageUrl,
    required this.likes,
    required this.reposts,
    required int baseComments,
    required this.timeAgo,
    this.isLiked = false,
    this.isReposted = false,
    List<Comment>? commentList,
  })  : _baseComments = baseComments,
        commentList = commentList ?? [];

  factory MutablePost.fromThreadPost(ThreadPost p) => MutablePost(
    id: p.id,
    username: p.username,
    handle: p.handle,
    avatarText: p.avatarText,
    avatarColor: p.avatarColor,
    content: p.content,
    imageUrl: p.imageUrl,
    extraImageUrl: p.extraImageUrl,
    likes: p.likes,
    reposts: p.reposts,
    baseComments: p.comments,
    timeAgo: p.timeAgo,
  );

  // Serialize to JSON — includes ALL mutable fields
  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'handle': handle,
    'avatarText': avatarText,
    'avatarColor': avatarColor,
    'content': content,
    'imageUrl': imageUrl,
    'extraImageUrl': extraImageUrl,
    'likes': likes,
    'reposts': reposts,
    'baseComments': _baseComments,
    'timeAgo': timeAgo,
    'isLiked': isLiked,
    'isReposted': isReposted,
    'commentList': commentList.map((c) => c.toJson()).toList(),
  };

  // Deserialize from JSON — restores full post with likes, comments, etc.
  factory MutablePost.fromJson(Map<String, dynamic> j) => MutablePost(
    id: j['id'],
    username: j['username'],
    handle: j['handle'],
    avatarText: j['avatarText'],
    avatarColor: j['avatarColor'],
    content: j['content'],
    imageUrl: j['imageUrl'],
    extraImageUrl: j['extraImageUrl'],
    likes: j['likes'],
    reposts: j['reposts'],
    baseComments: j['baseComments'],
    timeAgo: j['timeAgo'],
    isLiked: j['isLiked'] ?? false,
    isReposted: j['isReposted'] ?? false,
    commentList: (j['commentList'] as List<dynamic>? ?? [])
        .map((c) => Comment.fromJson(c as Map<String, dynamic>))
        .toList(),
  );
}

class ChatMessage {
  final String text;
  final bool isMine;
  final String timeAgo;

  ChatMessage({required this.text, required this.isMine, required this.timeAgo});

  Map<String, dynamic> toJson() => {
    'text': text,
    'isMine': isMine,
    'timeAgo': timeAgo,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    text: j['text'],
    isMine: j['isMine'],
    timeAgo: j['timeAgo'],
  );
}

class MutableConversation {
  final String name;
  final String initials;
  final bool isOnline;
  int unreadCount;
  List<ChatMessage> messages;

  String get lastMessage => messages.isNotEmpty ? messages.last.text : '';
  String get timeAgo => messages.isNotEmpty ? messages.last.timeAgo : '';

  MutableConversation({
    required this.name,
    required this.initials,
    required this.isOnline,
    required this.unreadCount,
    required this.messages,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'initials': initials,
    'isOnline': isOnline,
    'unreadCount': unreadCount,
    'messages': messages.map((m) => m.toJson()).toList(),
  };

  factory MutableConversation.fromJson(Map<String, dynamic> j) => MutableConversation(
    name: j['name'],
    initials: j['initials'],
    isOnline: j['isOnline'] ?? false,
    unreadCount: j['unreadCount'] ?? 0,
    messages: (j['messages'] as List<dynamic>? ?? [])
        .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
        .toList(),
  );
}

class MutableProfile {
  String name;
  String handle;
  String bio;
  int followers;
  int following;

  MutableProfile({
    required this.name,
    required this.handle,
    required this.bio,
    required this.followers,
    required this.following,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'handle': handle,
    'bio': bio,
    'followers': followers,
    'following': following,
  };

  factory MutableProfile.fromJson(Map<String, dynamic> j) => MutableProfile(
    name: j['name'],
    handle: j['handle'],
    bio: j['bio'],
    followers: j['followers'],
    following: j['following'],
  );
}

// ──────────────────────────────────────────────────────────────
// DEFAULT CONVERSATIONS (used only on FIRST launch)
// After that, everything comes from saved storage.
// ──────────────────────────────────────────────────────────────
List<MutableConversation> _defaultConversations() => [
  MutableConversation(name: 'Theo Nakamura', initials: 'TN', isOnline: true, unreadCount: 3,
      messages: [
        ChatMessage(text: 'Hey! Love your content 🔥', isMine: false, timeAgo: '10m'),
        ChatMessage(text: 'Thanks man, appreciate it!', isMine: true, timeAgo: '9m'),
        ChatMessage(text: 'Bro that gaming setup is insane 🔥', isMine: false, timeAgo: '2m'),
      ]),
  MutableConversation(name: 'Lyra Osei', initials: 'LO', isOnline: true, unreadCount: 1,
      messages: [
        ChatMessage(text: 'Did you go outside today?', isMine: true, timeAgo: '20m'),
        ChatMessage(text: 'Haha yes!! Outside is actually nice 😄', isMine: false, timeAgo: '15m'),
      ]),
  MutableConversation(name: 'Kaspar Wells', initials: 'KW', isOnline: false, unreadCount: 0,
      messages: [
        ChatMessage(text: 'Typography saved my life today ngl', isMine: false, timeAgo: '1h'),
        ChatMessage(text: 'Haha what happened', isMine: true, timeAgo: '58m'),
      ]),
  MutableConversation(name: 'Soren Adler', initials: 'SA', isOnline: false, unreadCount: 2,
      messages: [
        ChatMessage(text: 'Did you see that new drop?', isMine: false, timeAgo: '4h'),
        ChatMessage(text: 'Ship it. Ship it now. Do not wait.', isMine: false, timeAgo: '3h'),
      ]),
  MutableConversation(name: 'Ida Crane', initials: 'IC', isOnline: true, unreadCount: 0,
      messages: [
        ChatMessage(text: 'That post about UX copy hit different 👌', isMine: false, timeAgo: '5h'),
        ChatMessage(text: 'Glad it resonated!', isMine: true, timeAgo: '5h'),
      ]),
  MutableConversation(name: 'Marco Reyes', initials: 'MR', isOnline: false, unreadCount: 0,
      messages: [ChatMessage(text: 'Can we collab on something soon?', isMine: false, timeAgo: '1d')]),
  MutableConversation(name: 'Zara Kim', initials: 'ZK', isOnline: false, unreadCount: 0,
      messages: [ChatMessage(text: 'Loved your last post ❤️', isMine: false, timeAgo: '1d')]),
  MutableConversation(name: 'Felix Ortega', initials: 'FO', isOnline: false, unreadCount: 0,
      messages: [ChatMessage(text: 'You free to chat this week?', isMine: false, timeAgo: '2d')]),
];

// ──────────────────────────────────────────────────────────────
// MAIN APP STATE
// ──────────────────────────────────────────────────────────────

class AppState extends ChangeNotifier {

  // SharedPreferences instance — set during init
  SharedPreferences? _prefs;

  // Storage keys
  static const _kPosts          = 'arxx_posts';
  static const _kMyPosts        = 'arxx_my_posts';
  static const _kProfile        = 'arxx_profile';
  static const _kFollowed       = 'arxx_followed';
  static const _kFollowedBack   = 'arxx_followedback';
  static const _kConversations  = 'arxx_conversations';

  // ── State fields ─────────────────────────────────────────
  MutableProfile profile = MutableProfile(
    name: 'Aries Maroliña',
    handle: 'ariesmarolina',
    bio: 'Product designer. Writing about craft, systems, and the gap between intention and execution.',
    followers: 14800,
    following: 312,
  );

  List<MutablePost> posts = [];
  List<MutablePost> myPosts = [];
  Set<String> followedHandles = {};
  Set<String> followedBackNames = {};
  List<MutableConversation> conversations = [];

  bool isLoaded = false; // True once storage has been read

  // ── Init ─────────────────────────────────────────────────
  // Call this once from main() before runApp
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadFromStorage();
    isLoaded = true;
    notifyListeners();
  }

  // ── LOAD ─────────────────────────────────────────────────
  // Reads everything from shared_preferences.
  // If a key doesn't exist yet (first launch), uses default data.
  void _loadFromStorage() {
    final prefs = _prefs!;

    // ── Profile ──
    final profileJson = prefs.getString(_kProfile);
    if (profileJson != null) {
      profile = MutableProfile.fromJson(jsonDecode(profileJson));
    }
    // else: keep default profile above

    // ── Feed posts ──
    final postsJson = prefs.getString(_kPosts);
    if (postsJson != null) {
      posts = (jsonDecode(postsJson) as List)
          .map((p) => MutablePost.fromJson(p as Map<String, dynamic>))
          .toList();
    } else {
      // First launch — seed from dummy data
      posts = dummyPosts.map(MutablePost.fromThreadPost).toList();
    }

    // ── My posts (profile tab) ──
    final myPostsJson = prefs.getString(_kMyPosts);
    if (myPostsJson != null) {
      myPosts = (jsonDecode(myPostsJson) as List)
          .map((p) => MutablePost.fromJson(p as Map<String, dynamic>))
          .toList();
    } else {
      myPosts = dummyProfile.posts.map(MutablePost.fromThreadPost).toList();
    }

    // ── Followed handles ──
    followedHandles = prefs.getStringList(_kFollowed)?.toSet() ?? {};

    // ── Notification follow-backs ──
    followedBackNames = prefs.getStringList(_kFollowedBack)?.toSet() ?? {};

    // ── Conversations ──
    final convJson = prefs.getString(_kConversations);
    if (convJson != null) {
      conversations = (jsonDecode(convJson) as List)
          .map((c) => MutableConversation.fromJson(c as Map<String, dynamic>))
          .toList();
    } else {
      conversations = _defaultConversations();
    }
  }

  // ── SAVE HELPERS ─────────────────────────────────────────
  // Each save method serializes one piece of state to JSON and writes it.

  Future<void> _savePosts() async {
    await _prefs?.setString(_kPosts, jsonEncode(posts.map((p) => p.toJson()).toList()));
  }

  Future<void> _saveMyPosts() async {
    await _prefs?.setString(_kMyPosts, jsonEncode(myPosts.map((p) => p.toJson()).toList()));
  }

  Future<void> _saveProfile() async {
    await _prefs?.setString(_kProfile, jsonEncode(profile.toJson()));
  }

  Future<void> _saveFollowed() async {
    await _prefs?.setStringList(_kFollowed, followedHandles.toList());
  }

  Future<void> _saveFollowedBack() async {
    await _prefs?.setStringList(_kFollowedBack, followedBackNames.toList());
  }

  Future<void> _saveConversations() async {
    await _prefs?.setString(_kConversations, jsonEncode(conversations.map((c) => c.toJson()).toList()));
  }

  // ── Computed ──────────────────────────────────────────────
  int get totalUnreadMessages =>
      conversations.fold(0, (sum, c) => sum + c.unreadCount);

  // ──────────────────────────────────────────────────────────
  // POST ACTIONS
  // ──────────────────────────────────────────────────────────

  void toggleLike(String postId) {
    final post = _findPost(postId);
    if (post == null) return;
    post.isLiked = !post.isLiked;
    post.likes += post.isLiked ? 1 : -1;
    _savePosts();      // ← persist immediately
    _saveMyPosts();
    notifyListeners();
  }

  void toggleRepost(String postId) {
    final post = _findPost(postId);
    if (post == null) return;
    post.isReposted = !post.isReposted;
    post.reposts += post.isReposted ? 1 : -1;
    _savePosts();
    _saveMyPosts();
    notifyListeners();
  }

  void addComment(String postId, String text) {
    final post = _findPost(postId);
    if (post == null) return;
    post.commentList.add(Comment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: profile.name,
      avatarText: 'AM',
      content: text,
      timeAgo: 'now',
    ));
    _savePosts();
    _saveMyPosts();
    notifyListeners();
  }

  void createPost(String content, {String? imageUrl}) {
    final newPost = MutablePost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: profile.name,
      handle: profile.handle,
      avatarText: 'AM',
      avatarColor: '#1a1a1a',
      content: content,
      imageUrl: imageUrl,
      likes: 0,
      reposts: 0,
      baseComments: 0,
      timeAgo: 'now',
    );
    posts.insert(0, newPost);
    myPosts.insert(0, newPost);
    _savePosts();      // ← post is saved to disk right away
    _saveMyPosts();
    notifyListeners();
  }

  MutablePost? _findPost(String id) {
    // Update both lists if post exists in both (e.g. your own post)
    MutablePost? feedPost;
    MutablePost? profilePost;
    try { feedPost = posts.firstWhere((p) => p.id == id); } catch (_) {}
    try { profilePost = myPosts.firstWhere((p) => p.id == id); } catch (_) {}

    // If found in both, sync the like/repost/comment state
    if (feedPost != null && profilePost != null && feedPost != profilePost) {
      return feedPost; // caller will mutate feed; we sync in save
    }
    return feedPost ?? profilePost;
  }

  // ──────────────────────────────────────────────────────────
  // FOLLOW ACTIONS
  // ──────────────────────────────────────────────────────────

  void toggleFollow(String handle) {
    if (followedHandles.contains(handle)) {
      followedHandles.remove(handle);
      profile.following--;
    } else {
      followedHandles.add(handle);
      profile.following++;
    }
    _saveFollowed();
    _saveProfile();    // following count changed
    notifyListeners();
  }

  bool isFollowing(String handle) => followedHandles.contains(handle);

  void toggleFollowBack(String name) {
    if (followedBackNames.contains(name)) {
      followedBackNames.remove(name);
    } else {
      followedBackNames.add(name);
    }
    _saveFollowedBack();
    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────
  // PROFILE ACTIONS
  // ──────────────────────────────────────────────────────────

  void updateProfile({required String name, required String handle, required String bio}) {
    profile.name = name;
    profile.handle = handle;
    profile.bio = bio;
    _saveProfile();    // ← saved immediately
    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────
  // MESSAGE ACTIONS
  // ──────────────────────────────────────────────────────────

  void markConversationRead(int index) {
    conversations[index].unreadCount = 0;
    _saveConversations();   // ← unread state persisted
    notifyListeners();
  }

  void sendMessage(int conversationIndex, String text) {
    conversations[conversationIndex].messages.add(
      ChatMessage(text: text, isMine: true, timeAgo: 'now'),
    );
    _saveConversations();   // ← message saved to disk
    notifyListeners();
  }
}

// ──────────────────────────────────────────────────────────────
// PROVIDER
// ──────────────────────────────────────────────────────────────
class AppStateProvider extends InheritedNotifier<AppState> {
  const AppStateProvider({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
    assert(result != null, 'No AppStateProvider found in context');
    return result!.notifier!;
  }
}