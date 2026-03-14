import 'package:equatable/equatable.dart';
import 'package:instagram_feed/models/post.dart';
import 'package:instagram_feed/models/story.dart';

sealed class FeedState extends Equatable {
  const FeedState();

  @override
  List<Object?> get props => [];
}

final class FeedStateInitial extends FeedState {
  const FeedStateInitial();
  static const FeedStateInitial instance = FeedStateInitial();
}

final class FeedStateLoading extends FeedState {
  const FeedStateLoading();
  static const FeedStateLoading instance = FeedStateLoading();
}

final class FeedStateLoaded extends FeedState {
  const FeedStateLoaded({
    required this.stories,
    required this.posts,
    required this.hasMore,
    required this.nextPage,
    this.isLoadingMore = false,
  });

  final List<Story> stories;
  final List<Post> posts;
  final bool hasMore;
  final int nextPage;
  final bool isLoadingMore;

  @override
  List<Object?> get props => [stories, posts, hasMore, nextPage, isLoadingMore];

  FeedStateLoaded copyWith({
    List<Story>? stories,
    List<Post>? posts,
    bool? hasMore,
    int? nextPage,
    bool? isLoadingMore,
  }) {
    return FeedStateLoaded(
      stories: stories ?? this.stories,
      posts: posts ?? this.posts,
      hasMore: hasMore ?? this.hasMore,
      nextPage: nextPage ?? this.nextPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final class FeedStateFailure extends FeedState {
  const FeedStateFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

