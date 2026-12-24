import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A horizontal gauge from −4 SD to +4 SD, color-banded to match the WHO
/// stunting thresholds, with a marker at the child's Z-score.
///
///  −4 ────── −3 ────── −2 ──────────────────────── +4
///  [ severe ][ stunted ][            normal        ]
class ZScoreGauge extends StatelessWidget {
  final double zScore;
  final GrowthClassificationColors colors;

  const ZScoreGauge({
    super.key,
    required this.zScore,
    required this.colors,
  });

  static const double _min = -4;
  static const double _max = 4;

  @override
  Widget build(BuildContext context) {
    final clamped = zScore.clamp(_min, _max).toDouble();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return SizedBox(
          height: 78,
          width: width,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 22,
                left: 0,
                right: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      _band(
                          flex: 1, color: AppColors.severelyStunted), // -4..-3
                      _band(flex: 1, color: AppColors.stunted), // -3..-2
                      _band(flex: 6, color: AppColors.normal), // -2..+4
                    ],
                  ),
                ),
              ),
              for (final tick in [-3.0, -2.0, 0.0])
                Positioned(
                  left: _xFor(tick, width) - 0.5,
                  top: 22,
                  child: Container(
                      width: 1,
                      height: 16,
                      color: Colors.white.withValues(alpha: 0.9)),
                ),
              for (final label in const [-4, -3, -2, 0, 4])
                Positioned(
                  left: (_xFor(label.toDouble(), width) - 12)
                      .clamp(0, width - 24)
                      .toDouble(),
                  top: 42,
                  child: SizedBox(
                    width: 24,
                    child: Text(
                      '$label',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ),
                ),
              Positioned(
                left: (_xFor(clamped, width) - 22)
                    .clamp(0, width - 44)
                    .toDouble(),
                top: -4,
                child: SizedBox(
                  width: 44,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: colors.foreground,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${zScore >= 0 ? '+' : '−'}${zScore.abs().toStringAsFixed(1)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Icon(Icons.arrow_drop_down,
                          color: colors.foreground, size: 28),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _band({required int flex, required Color color}) {
    return Expanded(
      flex: flex,
      child: Container(height: 10, color: color.withValues(alpha: 0.85)),
    );
  }

  double _xFor(double value, double width) {
    final ratio = (value - _min) / (_max - _min);
    return ratio * width;
  }
}

class GrowthClassificationColors {
  final Color foreground;
  final Color background;
  const GrowthClassificationColors(
      {required this.foreground, required this.background});
}
