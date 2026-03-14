import 'package:equatable/equatable.dart';

class PostInteractionState extends Equatable {
  const PostInteractionState({
    this.likedPostIds = const {},
    this.savedPostIds = const {},
  });

  final Set<String> likedPostIds;
  final Set<String> savedPostIds;

  @override
  List<Object?> get props => [likedPostIds, savedPostIds];

  PostInteractionState copyWith({
    Set<String>? likedPostIds,
    Set<String>? savedPostIds,
  }) {
    return PostInteractionState(
      likedPostIds: likedPostIds ?? this.likedPostIds,
      savedPostIds: savedPostIds ?? this.savedPostIds,
    );
  }
}
