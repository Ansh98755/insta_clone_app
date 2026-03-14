import 'package:flutter/material.dart';

/// Height of the top bar. Increase this to allow a larger logo.
const double kInstagramTopBarHeight = 56;

/// Top bar content: Plus (left), Instagram logo (center), Heart with red dot (right).
/// Use as first sliver in CustomScrollView so it scrolls with the feed (no overlay).
class InstagramTopBar extends StatelessWidget {
  const InstagramTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fgColor = isDark ? Colors.white : Colors.black;
    final statusBarHeight = MediaQuery.paddingOf(context).top;

    return Container(
      height: kInstagramTopBarHeight + statusBarHeight,
      padding: EdgeInsets.only(top: statusBarHeight),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.add, size: 28, color: fgColor),
              style: IconButton.styleFrom(
                foregroundColor: fgColor,
                padding: EdgeInsets.zero,
                minimumSize: const Size(48, 48),
              ),
            ),
            Expanded(
              child: Center(
                child: _buildLogo(context, isDark, fgColor),
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.favorite_border, size: 26, color: fgColor),
                  style: IconButton.styleFrom(
                    foregroundColor: fgColor,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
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
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(BuildContext context, bool isDark, Color fgColor) {
    const double logoHeight = 52;
    final logo = Image.asset(
      'assets/insta_logo.png',
      height: logoHeight,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, __, ___) => Text(
        'Instagram',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: fgColor),
      ),
    );
    if (isDark) {
      return ColorFiltered(
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        child: logo,
      );
    }
    return logo;
  }
}
