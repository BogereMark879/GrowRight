import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A compact, non-alarming but unambiguous disclaimer, shown on every
/// screen that touches a measurement or a result — per the concept
/// note's requirement that the app "clearly communicate [its] limitations
/// to users" at all times, not just once at onboarding.
class DisclaimerCard extends StatelessWidget {
  static const String resultText =
      'Disclaimer: GrowRight is intended for screening and educational '
      'purposes only. It does not provide medical diagnosis or treatment. '
      'Always consult a qualified health worker for professional advice.';

  final String text;
  final bool compact;

  const DisclaimerCard({
    super.key,
    this.text = 'Disclaimer: GrowRight is intended for screening and '
        'educational purposes only. It does not provide medical diagnosis or '
        'treatment. Always consult a qualified health worker for professional advice.',
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          EdgeInsets.symmetric(horizontal: 14, vertical: compact ? 10 : 14),
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.health_and_safety_outlined,
              size: 20, color: AppColors.accentDark),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: compact ? 12.5 : 13.5,
                color: AppColors.textPrimary.withValues(alpha: 0.85),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
