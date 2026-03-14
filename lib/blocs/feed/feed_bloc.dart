import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_feed/models/post.dart';
import 'package:instagram_feed/repositories/post_repository.dart';
import 'package:instagram_feed/blocs/feed/feed_event.dart';
import 'package:instagram_feed/blocs/feed/feed_state.dart';

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  FeedBloc({required PostRepository repository})
      : _repository = repository,
        super(FeedStateInitial.instance) {
    on<FeedLoadRequested>(_onLoadRequested);
    on<FeedLoadMoreRequested>(_onLoadMoreRequested);
  }

  final PostRepository _repository;

  Future<void> _onLoadRequested(FeedLoadRequested event, Emitter<FeedState> emit) async {
    emit(FeedStateLoading.instance);
    try {
      final page = await _repository.getInitialFeed();
      emit(FeedStateLoaded(
        stories: page.stories,
        posts: page.posts,
        hasMore: page.hasMore,
        nextPage: page.nextPage,
      ));
    } catch (e) {
      emit(FeedStateFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadMoreRequested(FeedLoadMoreRequested event, Emitter<FeedState> emit) async {
    final current = state;
    if (current is! FeedStateLoaded || !current.hasMore || current.isLoadingMore) return;
    emit(current.copyWith(isLoadingMore: true));
    try {
      final nextPosts = await _repository.getNextPage(current.nextPage);
      final newPosts = List<Post>.from(current.posts)..addAll(nextPosts);
      emit(current.copyWith(
        posts: newPosts,
        hasMore: nextPosts.length >= 10,
        nextPage: current.nextPage + 1,
        isLoadingMore: false,
      ));
    } catch (e) {
      emit(current.copyWith(isLoadingMore: false));
    }
  }
}
