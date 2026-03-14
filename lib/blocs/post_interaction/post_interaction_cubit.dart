import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_feed/blocs/post_interaction/post_interaction_state.dart';

/// Holds local UI state for Like and Save toggles per post.
/// State is not persisted; it's in-memory only (per assignment: "toggle state locally").
class PostInteractionCubit extends Cubit<PostInteractionState> {
  PostInteractionCubit() : super(const PostInteractionState());

  void toggleLike(String postId) {
    final Set<String> next = Set.from(state.likedPostIds);
    if (next.contains(postId)) {
      next.remove(postId);
    } else {
      next.add(postId);
    }
    emit(state.copyWith(likedPostIds: next));
  }

  void toggleSave(String postId) {
    final Set<String> next = Set.from(state.savedPostIds);
    if (next.contains(postId)) {
      next.remove(postId);
    } else {
      next.add(postId);
    }
    emit(state.copyWith(savedPostIds: next));
  }

  bool isLiked(String postId) => state.likedPostIds.contains(postId);
  bool isSaved(String postId) => state.savedPostIds.contains(postId);
}
