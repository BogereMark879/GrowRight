import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Food for Thought logo files, prepared from
/// `assets/images/Food for Thought.webp` with transparent backgrounds.
class BrandAssets {
  BrandAssets._();

  static const String orgName = 'Food for Thought';
  static const String partnerName = 'Zero Stunting Foundation';

  /// Gold leaf + white name — for dark green backgrounds.
  static const String logoOnDark = 'assets/images/fft_logo_on_dark.png';

  /// Gold leaf + dark green name — for light backgrounds.
  static const String logoOnLight = 'assets/images/fft_logo_on_light.png';

  /// Single-colour logo used as the page watermark.
  static const String logoMono = 'assets/images/fft_logo_mono.png';

  /// Gold leaf mark only (no name).
  static const String markGold = 'assets/images/fft_mark_gold.png';

  static const String appIcon = 'assets/images/icon4_growing_child_1024.png';
}

/// Lays the Food for Thought logo and name over a page as a faint
/// watermark. It sits on top of the content (so it shows on every page,
/// even behind cards) but is too light to affect reading, ignores touches
/// and is hidden from screen readers.
class BrandWatermark extends StatelessWidget {
  final Widget child;
  final double opacity;
  const BrandWatermark({super.key, required this.child, this.opacity = 0.055});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Align(
                alignment: const Alignment(0, 0.15),
                child: FractionallySizedBox(
                  widthFactor: 0.82,
                  child: Transform.rotate(
                    angle: -0.18,
                    child: Image.asset(
                      BrandAssets.logoMono,
                      color: AppColors.primaryDark.withValues(alpha: opacity),
                      colorBlendMode: BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Round dark-green badge holding the gold Food for Thought leaf.
class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.16),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Image.asset(BrandAssets.markGold, fit: BoxFit.contain),
    );
  }
}

/// App-bar title: logo badge, page title and the organisation name.
class BrandTitle extends StatelessWidget {
  final String title;
  final String? leadingAsset;

  const BrandTitle(this.title, {super.key, this.leadingAsset});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        leadingAsset == null
            ? const BrandMark(size: 38)
            : SizedBox(
                width: 38,
                height: 38,
                child: Image.asset(leadingAsset!, fit: BoxFit.contain),
              ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
              const Text(
                'GrowRight · ${BrandAssets.orgName}',
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    letterSpacing: 0.2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dark-green banner with the full Food for Thought logo — used at the
/// bottom of pages so the organisation is always credited.
class BrandFooter extends StatelessWidget {
  const BrandFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final copyStyle = TextStyle(
      fontSize: 11.5,
      height: 1.35,
      color: Colors.white.withValues(alpha: 0.85),
    );
    final sloganStyle = copyStyle.copyWith(
      fontFamily: 'serif',
      fontWeight: FontWeight.w800,
      fontStyle: FontStyle.italic,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, Color(0xFF175C3C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Image.asset(BrandAssets.logoOnDark,
                height: 52, alignment: Alignment.centerLeft),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'GrowRight',
                  style: copyStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'A growth screening app',
                    maxLines: 1,
                    softWrap: false,
                    style: copyStyle,
                  ),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Give your child',
                    maxLines: 1,
                    softWrap: false,
                    style: sloganStyle,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'The best start in life',
                    maxLines: 1,
                    softWrap: false,
                    style: sloganStyle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
