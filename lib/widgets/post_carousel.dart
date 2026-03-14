import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:instagram_feed/widgets/pinch_zoom_overlay.dart';

/// Carousel for posts with multiple images: horizontal scroll + synchronized dot indicator.
class PostCarousel extends StatefulWidget {
  const PostCarousel({
    super.key,
    required this.imageUrls,
    required this.width,
    required this.height,
  });

  final List<String> imageUrls;
  final double width;
  final double height;

  @override
  State<PostCarousel> createState() => _PostCarouselState();
}

class _PostCarouselState extends State<PostCarousel> {
  late PageController _pageController;
  int _currentPage = 0;
  bool _pinchOverlayShown = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onScaleEnd(double scale, String imageUrl) {
    if (scale > 1.01 && !_pinchOverlayShown && context.mounted) {
      _pinchOverlayShown = true;
      showPinchZoomOverlay(context, imageUrl);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pinchOverlayShown = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrls.isEmpty) return const SizedBox.shrink();
    if (widget.imageUrls.length == 1) {
      return _PostImage(
        imageUrl: widget.imageUrls[0],
        width: widget.width,
        height: widget.height,
        onScaleEnd: _onScaleEnd,
      );
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const Color activeDotColor = Color(0xFF2C5282); // dark bluish
    final dotColorInactive = isDark ? Colors.white38 : Colors.black38;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: widget.width,
          height: widget.height,
          child: PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemCount: widget.imageUrls.length,
            itemBuilder: (context, index) {
              return _PostImage(
                imageUrl: widget.imageUrls[index],
                width: widget.width,
                height: widget.height,
                onScaleEnd: _onScaleEnd,
              );
            },
          ),
        ),
        if (widget.imageUrls.length > 1)
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 12, top: 4, bottom: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.imageUrls.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: _currentPage == i ? 8 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == i ? activeDotColor : dotColorInactive,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PostImage extends StatefulWidget {
  const _PostImage({
    required this.imageUrl,
    required this.width,
    required this.height,
    required this.onScaleEnd,
  });

  final String imageUrl;
  final double width;
  final double height;
  final void Function(double scale, String imageUrl) onScaleEnd;

  @override
  State<_PostImage> createState() => _PostImageState();
}

class _PostImageState extends State<_PostImage> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: (_) => _scale = 1.0,
      onScaleUpdate: (d) => _scale = d.scale,
      onScaleEnd: (d) => widget.onScaleEnd(_scale, widget.imageUrl),
      child: ClipRect(
        child: CachedNetworkImage(
          imageUrl: widget.imageUrl,
          width: widget.width,
          height: widget.height,
          fit: BoxFit.cover,
          memCacheWidth: (widget.width * 2).toInt().clamp(1, 1200),
          memCacheHeight: (widget.height * 2).toInt().clamp(1, 1200),
          placeholder: (_, __) => Container(
            width: widget.width,
            height: widget.height,
            color: Colors.grey[300],
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          errorWidget: (_, __, e) => Container(
            width: widget.width,
            height: widget.height,
            color: Colors.grey[300],
            child: const Icon(Icons.broken_image_outlined, size: 48),
          ),
        ),
      ),
    );
  }
}
