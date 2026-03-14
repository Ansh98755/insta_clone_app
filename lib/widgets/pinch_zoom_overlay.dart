import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Full-screen overlay for pinch-to-zoom. Scale over the UI; on release animates back then dismisses.
class PinchZoomOverlay extends StatefulWidget {
  const PinchZoomOverlay({
    super.key,
    required this.imageUrl,
    required this.onDismiss,
  });

  final String imageUrl;
  final VoidCallback onDismiss;

  @override
  State<PinchZoomOverlay> createState() => _PinchZoomOverlayState();
}

class _PinchZoomOverlayState extends State<PinchZoomOverlay>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnimation = Tween<double>(begin: _scale, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onDismiss();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onScaleEnd(ScaleEndDetails details) {
    if (_scale > 1.0) {
      _scaleAnimation = Tween<double>(begin: _scale, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOut),
      );
      _controller.forward(from: 0);
    } else {
      widget.onDismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black87,
      child: GestureDetector(
        onScaleStart: (d) {},
        onScaleUpdate: (d) {
          setState(() {
            _scale = d.scale.clamp(1.0, 4.0);
          });
        },
        onScaleEnd: _onScaleEnd,
        onTap: () {
          if (_scale > 1.0) {
            _onScaleEnd(ScaleEndDetails());
          } else {
            widget.onDismiss();
          }
        },
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            final scale = _controller.isAnimating ? _scaleAnimation.value : _scale;
            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: scale,
                  child: CachedNetworkImage(
                    imageUrl: widget.imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (_, __) => const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                    errorWidget: (_, __, e) => const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white,
                      size: 64,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Helper to show the pinch zoom overlay over the current context.
void showPinchZoomOverlay(BuildContext context, String imageUrl) {
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) => PinchZoomOverlay(
      imageUrl: imageUrl,
      onDismiss: () {
        entry.remove();
      },
    ),
  );
  Overlay.of(context).insert(entry);
}
