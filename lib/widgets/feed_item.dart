import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:instagram_feed/blocs/post_interaction/post_interaction_cubit.dart';
import 'package:instagram_feed/blocs/post_interaction/post_interaction_state.dart';
import 'package:instagram_feed/models/post.dart';
import 'package:instagram_feed/widgets/persistent_snackbar.dart';
import 'package:instagram_feed/widgets/post_carousel.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Single post in the feed: header, carousel, actions (like, comment, share, save), caption.
class FeedItem extends StatelessWidget {
  const FeedItem({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _PostHeader(post: post),
        PostCarousel(
          imageUrls: post.imageUrls,
          width: width,
          height: width,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ActionRow(post: post),
              const SizedBox(height: 4),
              _Caption(username: post.author.username, caption: post.caption),
              if (post.commentCount > 0) ...[
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () => showPersistentSnackBar(
                    context,
                    message: 'Comments (${post.commentCount}) — Coming soon',
                  ),
                  child: Text(
                    'View all ${post.commentCount} comments',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Text(
                timeago.format(post.timestamp),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PostHeader extends StatelessWidget {
  const _PostHeader({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.grey[300],
            backgroundImage: CachedNetworkImageProvider(post.author.avatarUrl),
            onBackgroundImageError: (_, __) {},
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  post.author.username,
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                if (post.author.displayName != null)
                  Text(
                    post.author.displayName!,
                    style: GoogleFonts.quicksand(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert, size: 24),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostInteractionCubit, PostInteractionState>(
      buildWhen: (a, b) =>
          a.likedPostIds != b.likedPostIds || a.savedPostIds != b.savedPostIds,
      builder: (context, state) {
        final cubit = context.read<PostInteractionCubit>();
        final liked = state.likedPostIds;
        final saved = state.savedPostIds;
        final isLiked = liked.contains(post.id);
        final isSaved = saved.contains(post.id);
        final effectiveCount = post.likeCount + (isLiked ? 1 : 0);
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final textColor = isDark ? Colors.white : Colors.black87;
        return Row(
          children: [
            _LikeButton(
              isLiked: isLiked,
              onTap: () => cubit.toggleLike(post.id),
            ),
            if (effectiveCount > 0) ...[
              const SizedBox(width: 2),
              Text(
                effectiveCount == 1 ? '1 like' : '$effectiveCount',
                style: GoogleFonts.roboto(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: textColor,
                ),
              ),
            ],
            const SizedBox(width: 11),
            _ActionAsset(
              asset: 'assets/icon_comment.png',
              onTap: () => showPersistentSnackBar(
                context,
                message: 'Comments — Coming soon',
              ),
            ),
            const SizedBox(width: 11),
            _ActionAsset(
              asset: 'assets/icon_share.png',
              onTap: () => showPersistentSnackBar(
                context,
                message: 'Share — Coming soon',
              ),
            ),
            const Spacer(),
            _ActionAsset(
              asset: 'assets/icon_save.png',
              isActive: isSaved,
              onTap: () => cubit.toggleSave(post.id),
            ),
          ],
        );
      },
    );
  }
}

/// Like button: outline asset when not liked, solid red heart (Instagram-style) when liked.
class _LikeButton extends StatelessWidget {
  const _LikeButton({required this.isLiked, required this.onTap});

  final bool isLiked;
  final VoidCallback onTap;

  static const double _size = 26;

  @override
  Widget build(BuildContext context) {
    final iconColor = Colors.black;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(
          width: 35,
          height: 35,
          child: Center(
            child: isLiked
                ? Icon(
                    Icons.favorite,
                    size: _size,
                    color: Colors.red,
                    fill: 1.0,
                  )
                : Image.asset(
                    'assets/icon_like.png',
                    width: 20,
                    height: 20,
                    fit: BoxFit.contain,
                    color: iconColor,
                    colorBlendMode: BlendMode.srcIn,
                    errorBuilder: (_, __, ___) =>
                        Icon(Icons.favorite_border, size: _size, color: iconColor),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Action button using an asset image (e.g. assets/icon_comment.png).
class _ActionAsset extends StatelessWidget {
  const _ActionAsset({
    required this.asset,
    required this.onTap,
    this.isActive = false,
    this.activeColor,
  });

  final String asset;
  final VoidCallback onTap;
  final bool isActive;
  final Color? activeColor;

  static const double _size = 26;

  @override
  Widget build(BuildContext context) {
    final iconColor = Colors.black;
    final color = Colors.black;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(
          width: 35,
          height: 35,
          child: Center(
            child: Image.asset(
              asset,
              width: 20,
              height: 20,
              fit: BoxFit.contain,
              color: color,
              colorBlendMode: BlendMode.srcIn,
              errorBuilder: (_, __, ___) => Icon(Icons.help_outline, size: _size, color: iconColor),
            ),
          ),
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.username, required this.caption});

  final String username;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).textTheme.bodyMedium?.color;
    return RichText(
      text: TextSpan(
        style: GoogleFonts.quicksand(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color,
          height: 1.3,
        ),
        children: [
          TextSpan(
            text: '$username ',
            style: GoogleFonts.quicksand(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          TextSpan(
            text: caption,
            style: GoogleFonts.quicksand(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
