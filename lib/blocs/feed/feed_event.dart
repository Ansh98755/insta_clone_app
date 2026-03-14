import 'package:equatable/equatable.dart';

sealed class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object?> get props => [];
}

final class FeedLoadRequested extends FeedEvent {
  const FeedLoadRequested();
}

final class FeedLoadMoreRequested extends FeedEvent {
  const FeedLoadMoreRequested();
}
