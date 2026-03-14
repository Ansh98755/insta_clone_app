import 'package:equatable/equatable.dart';
import 'package:instagram_feed/models/user.dart';

/// Represents a single post in the feed.
class Post extends Equatable {
  const Post({
    required this.id,
    required this.author,
    required this.imageUrls,
    required this.caption,
    required this.likeCount,
    required this.commentCount,
    required this.timestamp,
  });

  final String id;
  final User author;
  final List<String> imageUrls;
  final String caption;
  final int likeCount;
  final int commentCount;
  final DateTime timestamp;

  @override
  List<Object?> get props => [id, author, imageUrls, caption, likeCount, commentCount, timestamp];
}
