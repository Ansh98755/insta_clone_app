import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Bottom nav: Home, Reels, DM (+ red dot), Search (asset icons), Profile (avatar).
class InstagramBottomNav extends StatelessWidget {
  const InstagramBottomNav({
    super.key,
    this.currentIndex = 0,
    this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int>? onTap;

  static const double _iconSize = 26;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fgColor = isDark ? Colors.white : Colors.black;
    final mutedColor = fgColor.withValues(alpha: 0.6);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white12 : Colors.black12,
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavAsset(0, 'assets/home_icon.png', fgColor, mutedColor),
              _buildNavAsset(1, 'assets/reel_icon.png', fgColor, mutedColor),
              _buildDmAsset(2, 'assets/icon_share.png', fgColor, mutedColor),
              _buildNavAsset(3, 'assets/search_icon.png', fgColor, mutedColor),
              _buildProfileIcon(context, 4, fgColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavAsset(int index, String asset, Color fgColor, Color mutedColor) {
    final isSelected = currentIndex == index;
    final color = isSelected ? fgColor : mutedColor;
    return GestureDetector(
      onTap: () => onTap?.call(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        height: 40,
        child: Center(
          child: Image.asset(
            asset,
            width: _iconSize,
            height: _iconSize,
            fit: BoxFit.contain,
            color: color,
            colorBlendMode: BlendMode.srcIn,
            errorBuilder: (_, __, ___) => Icon(Icons.circle_outlined, size: _iconSize, color: color),
          ),
        ),
      ),
    );
  }

  Widget _buildDmAsset(int index, String asset, Color fgColor, Color mutedColor) {
    final isSelected = currentIndex == index;
    final color = isSelected ? fgColor : mutedColor;
    return GestureDetector(
      onTap: () => onTap?.call(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        height: 40,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Image.asset(
              asset,
              width: _iconSize,
              height: _iconSize,
              fit: BoxFit.contain,
              color: color,
              colorBlendMode: BlendMode.srcIn,
              errorBuilder: (_, __, ___) => Icon(Icons.send_outlined, size: _iconSize, color: color),
            ),
            Positioned(
              top: 6,
              right: 14,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileIcon(BuildContext context, int index, Color fgColor) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => onTap?.call(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        height: 40,
        child: Center(
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? fgColor : Colors.transparent,
                width: 2,
              ),
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: 'https://i.pravatar.cc/150?img=0',
                fit: BoxFit.cover,
                placeholder: (_, __) => const Icon(Icons.person, size: 24),
                errorWidget: (_, __, ___) => const Icon(Icons.person, size: 24),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
