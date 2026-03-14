import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_feed/blocs/feed/feed_bloc.dart';
import 'package:instagram_feed/blocs/feed/feed_event.dart';
import 'package:instagram_feed/blocs/feed/feed_state.dart';
import 'package:instagram_feed/widgets/feed_item.dart';
import 'package:instagram_feed/widgets/instagram_bottom_nav.dart';
import 'package:instagram_feed/widgets/instagram_top_bar.dart';
import 'package:instagram_feed/widgets/shimmer_placeholder.dart';
import 'package:instagram_feed/widgets/stories_tray.dart';

/// Home feed screen: top bar, stories tray, post list with infinite scroll.
class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final ScrollController _scrollController = ScrollController();
  int _bottomNavIndex = 0;
  static const int _loadMoreThreshold = 2; // Load next page when 2 posts from bottom

  @override
  void initState() {
    super.initState();
    context.read<FeedBloc>().add(const FeedLoadRequested());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final bloc = context.read<FeedBloc>();
    final state = bloc.state;
    if (state is! FeedStateLoaded ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.posts.length <= _loadMoreThreshold) {
      return;
    }

    final position = _scrollController.position;
    final maxScroll = position.maxScrollExtent;
    final current = position.pixels;
    final itemHeight = MediaQuery.sizeOf(context).width + 220;
    final threshold = maxScroll - (_loadMoreThreshold * itemHeight);
    if (current >= threshold) {
      bloc.add(const FeedLoadMoreRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: BlocBuilder<FeedBloc, FeedState>(
        builder: (context, state) {
          if (state is FeedStateLoading) {
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(child: InstagramTopBar()),
                const SliverFillRemaining(
                  child: ShimmerPlaceholder(),
                ),
              ],
            );
          }
          if (state is FeedStateFailure) {
            return CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: InstagramTopBar()),
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.message),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => context
                              .read<FeedBloc>()
                              .add(const FeedLoadRequested()),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }
          if (state is FeedStateLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<FeedBloc>().add(const FeedLoadRequested());
              },
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                cacheExtent: 800,
                slivers: [
                  const SliverToBoxAdapter(child: InstagramTopBar()),
                  SliverToBoxAdapter(
                    child: StoriesTray(stories: state.stories),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return RepaintBoundary(
                          child: FeedItem(
                            key: ValueKey(state.posts[index].id),
                            post: state.posts[index],
                          ),
                        );
                      },
                      childCount: state.posts.length,
                      addAutomaticKeepAlives: true,
                      addRepaintBoundaries: true,
                    ),
                  ),
                  if (state.isLoadingMore)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: InstagramBottomNav(
        currentIndex: _bottomNavIndex,
        onTap: (index) => setState(() => _bottomNavIndex = index),
      ),
    );
  }
}
