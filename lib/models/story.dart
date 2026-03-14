import 'package:equatable/equatable.dart';
import 'package:instagram_feed/models/user.dart';

/// Represents a story in the stories tray.
class Story extends Equatable {
  const Story({
    required this.id,
    required this.user,
    required this.thumbnailUrl,
    this.hasViewed = false,
  });

  final String id;
  final User user;
  final String thumbnailUrl;
  final bool hasViewed;

  @override
  List<Object?> get props => [id, user, thumbnailUrl, hasViewed];
}
