import 'dart:async';
import 'package:instagram_feed/models/post.dart';
import 'package:instagram_feed/models/story.dart';
import 'package:instagram_feed/models/user.dart';

/// Latency simulation delay in seconds (per assignment: 1.5 seconds).
const Duration kNetworkLatency = Duration(milliseconds: 1500);

/// Number of posts per page for pagination.
const int kPostsPerPage = 10;

/// Mock data layer: provides posts and stories via Future/Stream.
/// No data is hardcoded in the UI; all data comes from this repository.
class PostRepository {
  PostRepository() {
    _initMockUsersAndStories();
  }

  static int _postIdCounter = 0;
  static int _storyIdCounter = 0;
  late final List<User> _mockUsers;
  late final List<Story> _mockStories;

  /// High-quality public image URLs (reused across posts as per assignment).
  static const List<String> _imagePool = [
    'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
    'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=800',
    'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=800',
    'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=800',
    'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=800',
    'https://images.unsplash.com/photo-1472214103451-9374bd1c798e?w=800',
    'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800',
    'https://images.unsplash.com/photo-1518495973542-4542c06a5843?w=800',
    'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=800',
    'https://images.unsplash.com/photo-1448375240586-882707db888b?w=800',
  ];

  void _initMockUsersAndStories() {
    const avatarBase = 'https://i.pravatar.cc/150?img=';
    _mockUsers = [
      User(id: 'u1', username: 'travel_diaries', avatarUrl: '${avatarBase}1', displayName: 'Travel Diaries'),
      User(id: 'u2', username: 'nature_lens', avatarUrl: '${avatarBase}2', displayName: 'Nature Lens'),
      User(id: 'u3', username: 'urban_explorer', avatarUrl: '${avatarBase}3', displayName: 'Urban Explorer'),
      User(id: 'u4', username: 'sunset_chaser', avatarUrl: '${avatarBase}4', displayName: 'Sunset Chaser'),
      User(id: 'u5', username: 'minimal_life', avatarUrl: '${avatarBase}5', displayName: 'Minimal Life'),
      User(id: 'u6', username: 'foodie_planet', avatarUrl: '${avatarBase}6', displayName: 'Foodie Planet'),
      User(id: 'u7', username: 'street_style', avatarUrl: '${avatarBase}7', displayName: 'Street Style'),
      User(id: 'u8', username: 'ocean_vibes', avatarUrl: '${avatarBase}8', displayName: 'Ocean Vibes'),
    ];
    _mockStories = _mockUsers
        .take(8)
        .map((u) => Story(
              id: 's${_storyIdCounter++}',
              user: u,
              thumbnailUrl: u.avatarUrl,
              hasViewed: false,
            ))
        .toList();
  }

  /// Fetches the initial feed: stories + first page of posts.
  /// Simulates 1.5s latency and returns stories and first page.
  Future<FeedPage> getInitialFeed() async {
    await Future<void>.delayed(kNetworkLatency);
    final posts = _generatePosts(page: 0);
    return FeedPage(
      stories: List.unmodifiable(_mockStories),
      posts: posts,
      hasMore: true,
      nextPage: 1,
    );
  }

  /// Fetches the next page of posts (lazy loading).
  /// Simulates network delay.
  Future<List<Post>> getNextPage(int page) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return _generatePosts(page: page);
  }

  List<Post> _generatePosts({required int page}) {
    final list = <Post>[];
    final start = page * kPostsPerPage;
    for (var i = 0; i < kPostsPerPage; i++) {
      final index = start + i;
      final userIndex = index % _mockUsers.length;
      final author = _mockUsers[userIndex];
      final imageCount = index % 3 == 0 ? 3 : (index % 2 == 0 ? 2 : 1);
      final imageUrls = <String>[];
      for (var j = 0; j < imageCount; j++) {
        imageUrls.add(_imagePool[(index + j) % _imagePool.length]);
      }
      list.add(Post(
        id: 'p${_postIdCounter++}',
        author: author,
        imageUrls: imageUrls,
        caption: _captions[index % _captions.length],
        likeCount: 120 + (index * 17) % 500,
        commentCount: 5 + (index * 3) % 50,
        timestamp: DateTime.now().subtract(Duration(hours: index % 24)),
      ));
    }
    return list;
  }

  static const _captions = [
    'Sunset views never get old 🌅',
    'Exploring new places every weekend.',
    'Life is better with mountains in the background.',
    'Coffee and city lights.',
    'Minimalism is the ultimate sophistication.',
    'Good vibes only.',
    'Adventure is out there!',
    'Golden hour magic.',
    'Finding peace in nature.',
    'Street stories.',
  ];

  /// Optional: stream-based API for real-time updates (assignment allows Stream or Future).
  Stream<FeedPage> watchFeed() async* {
    yield await getInitialFeed();
  }
}

/// Result of fetching a feed page (stories + posts + pagination info).
class FeedPage {
  const FeedPage({
    required this.stories,
    required this.posts,
    required this.hasMore,
    required this.nextPage,
  });

  final List<Story> stories;
  final List<Post> posts;
  final bool hasMore;
  final int nextPage;
}
