// thread_model.dart
// WHY THE OLD IMAGES BROKE:
//   Unsplash (images.unsplash.com) requires a valid API key or referrer header
//   for direct hot-linking from mobile apps. Flutter's Image.network() doesn't
//   send those headers, so Unsplash rejects the request → broken image icon.
//
// FIX:
//   Using picsum.photos — a free CDN built specifically for placeholder/demo
//   images. It always works in Flutter with no auth, no API key, no CORS issues.
//   URL format: https://picsum.photos/seed/{any-word}/{width}/{height}
//   The "seed" word makes sure the same word always gives the same photo.
//   Also using i.imgur.com for a couple posts — also always reliable.

class ThreadPost {
  final String id;
  final String username;
  final String handle;
  final String avatarText;
  final String avatarColor;
  final String content;
  final String? imageUrl;
  final String? extraImageUrl;
  final int likes;
  final int comments;
  final int reposts;
  final String timeAgo;

  ThreadPost({
    required this.id,
    required this.username,
    required this.handle,
    required this.avatarText,
    required this.avatarColor,
    required this.content,
    this.imageUrl,
    this.extraImageUrl,
    required this.likes,
    required this.comments,
    required this.reposts,
    required this.timeAgo,
  });
}

final List<ThreadPost> dummyPosts = [
  ThreadPost(
    id: '1',
    username: 'Aries Maroliña',
    handle: 'ariesmarolina',
    avatarText: 'AM',
    avatarColor: '#1a1a1a',
    content: 'Finally upgraded my gaming setup. The vibes are immaculate tonight 🎮',
    // picsum.photos/seed/{seed}/{w}/{h} — "gaming" seed always returns same photo
    imageUrl: 'https://picsum.photos/seed/gaming/800/450',
    likes: 312,
    comments: 47,
    reposts: 29,
    timeAgo: '2h',
  ),
  ThreadPost(
    id: '2',
    username: 'Theo Nakamura',
    handle: 'theonaka',
    avatarText: 'TN',
    avatarColor: '#2d2d2d',
    content: 'Weekend haul 👾 grabbed two titles I\'ve been hunting for months. Physical copies only, always.',
    imageUrl: 'https://picsum.photos/seed/weekend1/800/450',
    extraImageUrl: 'https://picsum.photos/seed/weekend2/800/450',
    likes: 1204,
    comments: 203,
    reposts: 88,
    timeAgo: '4h',
  ),
  ThreadPost(
    id: '3',
    username: 'Lyra Osei',
    handle: 'lyraosei',
    avatarText: 'LO',
    avatarColor: '#383838',
    content: 'Took a break from the screen and went outside. Apparently there\'s a whole world out here.',
    imageUrl: 'https://picsum.photos/seed/nature42/800/450',
    likes: 872,
    comments: 91,
    reposts: 144,
    timeAgo: '6h',
  ),
  ThreadPost(
    id: '4',
    username: 'Kaspar Wells',
    handle: 'kasparwells',
    avatarText: 'KW',
    avatarColor: '#111',
    content: 'Nothing beats late night co-op. This game has no right being this good.',
    imageUrl: 'https://picsum.photos/seed/coop99/800/450',
    likes: 558,
    comments: 62,
    reposts: 77,
    timeAgo: '9h',
  ),
  ThreadPost(
    id: '5',
    username: 'Soren Adler',
    handle: 'sorenadler',
    avatarText: 'SA',
    avatarColor: '#222',
    content: 'Coffee + controller + rain outside. This is what Saturday was invented for.',
    imageUrl: 'https://picsum.photos/seed/coffee77/800/450',
    likes: 2001,
    comments: 311,
    reposts: 199,
    timeAgo: '12h',
  ),
  ThreadPost(
    id: '6',
    username: 'Ida Crane',
    handle: 'idacrane',
    avatarText: 'IC',
    avatarColor: '#303030',
    content: 'The best UX copy is the copy the user never notices. It just works. That\'s the whole job.',
    // No image on this post — text only
    likes: 445,
    comments: 38,
    reposts: 55,
    timeAgo: '1d',
  ),
];

class UserProfile {
  final String name;
  final String handle;
  final String bio;
  final String avatarText;
  final int followers;
  final int following;
  final List<ThreadPost> posts;

  UserProfile({
    required this.name,
    required this.handle,
    required this.bio,
    required this.avatarText,
    required this.followers,
    required this.following,
    required this.posts,
  });
}

final UserProfile dummyProfile = UserProfile(
  name: 'Aries Maroliña',
  handle: 'ariesmarolina',
  bio: 'Product designer. Writing about craft, systems, and the gap between intention and execution.',
  avatarText: 'AM',
  followers: 14800,
  following: 312,
  posts: [
    ThreadPost(
      id: 'p1',
      username: 'Aries Maroliña',
      handle: 'ariesmarolina',
      avatarText: 'AM',
      avatarColor: '#1a1a1a',
      content: 'Finally upgraded my gaming setup. The vibes are immaculate tonight 🎮',
      imageUrl: 'https://picsum.photos/id/237/800/450',
      likes: 312,
      comments: 47,
      reposts: 29,
      timeAgo: '2h',
    ),
    ThreadPost(
      id: 'p2',
      username: 'Aries Maroliña',
      handle: 'ariesmarolina',
      avatarText: 'AM',
      avatarColor: '#1a1a1a',
      content: 'Constraints are a gift. The projects with no brief, no deadline, and no budget are always the hardest.',
      likes: 189,
      comments: 22,
      reposts: 14,
      timeAgo: '1d',
    ),
    ThreadPost(
      id: 'p3',
      username: 'Aries Maroliña',
      handle: 'ariesmarolina',
      avatarText: 'AM',
      avatarColor: '#1a1a1a',
      content: 'Every redesign starts with someone saying "we just want to freshen things up a bit." Three months later: new brand, new IA, new everything.',
      likes: 743,
      comments: 104,
      reposts: 61,
      timeAgo: '3d',
    ),
  ],
);