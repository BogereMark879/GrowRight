import 'package:flutter/material.dart';

import '../models/screening_result.dart';
import '../theme/app_theme.dart';
import '../widgets/brand.dart';
import '../widgets/child_figure.dart';
import '../widgets/common.dart';
import '../widgets/disclaimer_card.dart';
import 'home_shell.dart';

/// First screen on every launch. Because the app deliberately stores
/// nothing (not even an "already seen" flag), the limitations are shown
/// each time the app opens.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: BrandWatermark(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Hero(topInset: topInset),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Is my child growing well?',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'GrowRight is a free growth screening app. It helps '
                            'parents and caregivers check their children\'s growth '
                            'and identify possible stunting early. The result is '
                            'not a medical diagnosis. it is an indication that a child '
                            'may have a growth problem.',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 18),
                          const SoftCard(
                            padding: EdgeInsets.fromLTRB(16, 18, 16, 4),
                            child: Column(
                              children: [
                                ActionStep(
                                  icon: Icons.child_care_rounded,
                                  title: 'Who can use the app?',
                                  text:
                                      'GrowRight is for parents and caregivers of children aged '
                                      '0–5 years, especially families who have limited '
                                      'access to regular growth check-ups at health centres.',
                                  color: AppColors.girlDress,
                                ),
                                ActionStep(
                                  icon: Icons.straighten_rounded,
                                  title: 'Enter details and measure your child',
                                  text:
                                      'Enter your child\'s date of birth and sex. '
                                      'Measure their height in cm and '
                                      'enter the date it was taken.',
                                  color: AppColors.boyShirt,
                                ),
                                ActionStep(
                                  icon: Icons.traffic_rounded,
                                  title: 'Get your WHO growth result',
                                  text: 'The app calculates a height-for-age '
                                      'Z-score and classifies growth as normal, '
                                      'stunted or severely stunted.',
                                  color: AppColors.stunted,
                                ),
                                ActionStep(
                                  icon: Icons.lock_outline_rounded,
                                  title: 'Free and private',
                                  text:
                                      'Free to use, works offline, requires no '
                                      'name or personal ID, saves no screening '
                                      'measurements or results, and has no ads.',
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          const DisclaimerCard(
                            text:
                                'Disclaimer: GrowRight is intended for screening '
                                'and educational purposes only. It does not provide '
                                'medical diagnosis or treatment. Always consult a '
                                'qualified health worker for professional advice.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const HomeShell()),
                  ),
                  // icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('I understand — let\'s start'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final double topInset;
  const _Hero({required this.topInset});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(22, topInset + 20, 22, 26),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryDark, Color(0xFF1B6A44)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(BrandAssets.appIcon,
                              width: 48, height: 48, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 12),
                        const Text('GrowRight',
                            style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.3)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Child Growth Screening App',
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color:
                              const Color(0xFFF3D894).withValues(alpha: 0.95)),
                    ),
                  ],
                ),
              ),
              const ChildFigure(sex: Sex.female, size: 92),
              const ChildFigure(sex: Sex.male, size: 104, headRatio: 0.21),
            ],
          ),
        ],
      ),
    );
  }
}
