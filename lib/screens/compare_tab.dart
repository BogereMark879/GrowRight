import 'package:flutter/material.dart';

import '../logic/growth_calculator.dart';
import '../models/screening_result.dart';
import '../theme/app_theme.dart';
import '../widgets/brand.dart';
import '../widgets/child_figure.dart';
import '../widgets/common.dart';

/// "Normal vs stunted" — pictures, heights and simple signs that
/// show a parent the difference between a child who is growing well and a
/// stunted child of the same age.
///
/// The healthy child is drawn at the WHO median height. The stunted child
/// is drawn at −2.5 SD, i.e. clearly below the −2 SD stunting line that is
/// drawn across the picture. Stunting is judged on height alone.
class CompareTab extends StatefulWidget {
  const CompareTab({super.key});

  @override
  State<CompareTab> createState() => _CompareTabState();
}

class _CompareTabState extends State<CompareTab>
    with AutomaticKeepAliveClientMixin {
  Sex _sex = Sex.female;
  int _years = 2;

  static const double _stuntedZ = -2.5;

  @override
  bool get wantKeepAlive => true;

  double _cmAt(double z) {
    final months = _years * 12.0;
    final ref = GrowthCalculator.referenceAt(
        sex: _sex, ageInMonths: months, lengthStandard: months < 24);
    return ref.m * (1 + z * ref.s);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final healthyCm = _cmAt(0);
    final lineCm = _cmAt(-2);
    final stuntedCm = _cmAt(_stuntedZ);
    final noun = _sex.childNoun;
    final ageText = '$_years year${_years == 1 ? '' : 's'}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        const PageHero(
          title: 'What does stunting look like?',
          text: 'A stunted child is shorter than other children of the same '
              'age. Compare the two children below.',
          colors: [Color(0xFFD9781A), Color(0xFFB45309)],
          picture:
              Icon(Icons.compare_arrows_rounded, color: Colors.white, size: 44),
        ),
        const SizedBox(height: 18),

        // ── Choose child ──────────────────────────────────────────────
        SegmentedButton<Sex>(
          segments: const [
            ButtonSegment(
                value: Sex.female,
                label: Text('Girl'),
                icon: Icon(Icons.female_rounded)),
            ButtonSegment(
                value: Sex.male,
                label: Text('Boy'),
                icon: Icon(Icons.male_rounded)),
          ],
          selected: {_sex},
          onSelectionChanged: (s) => setState(() => _sex = s.first),
        ),
        const SizedBox(height: 12),
        const Text('Age of the child',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var y = 1; y <= 5; y++) ...[
              if (y > 1) const SizedBox(width: 8),
              Expanded(child: _ageButton(y)),
            ],
          ],
        ),
        const SizedBox(height: 18),

        // ── The picture ───────────────────────────────────────────────
        SoftCard(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Two ${noun}s, both $ageText old',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              HeightCompareScene(
                sex: _sex,
                ageMonths: _years * 12.0,
                height: 280,
                children: [
                  SceneChild(
                    heightCm: healthyCm,
                    label: 'Healthy child',
                    tagColor: AppColors.normal,
                  ),
                  SceneChild(
                    heightCm: stuntedCm,
                    label: 'Stunted child',
                    tagColor: AppColors.stunted,
                    bodyWidth: 0.82,
                    smiling: false,
                  ),
                ],
                lines: [SceneLine(lineCm, AppColors.stunted)],
              ),
              const SizedBox(height: 14),
              _DashedKey(
                text: 'Stunting line: ${lineCm.toStringAsFixed(0)} cm. '
                    'A $noun of $ageText who is shorter than this is stunted.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── Height comparison ────────────────────────────────────────
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _FactsCard(
                  title: 'Healthy',
                  icon: Icons.check_circle_rounded,
                  color: AppColors.normal,
                  background: AppColors.normalBg,
                  height: 'about ${healthyCm.toStringAsFixed(0)} cm',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FactsCard(
                  title: 'Stunted',
                  icon: Icons.warning_rounded,
                  color: AppColors.stunted,
                  background: AppColors.stuntedBg,
                  height: 'less than ${lineCm.toStringAsFixed(0)} cm',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const AccentHeading('Why stunting should be prevented'),
        const SoftCard(
          child: Text(
            'The first 1,000 days of life are crucial to a child\'s growth and '
            'development. By the age of two, the effects of stunting can become '
            'largely irreversible. This is why prevention and early detection '
            'are important. The earlier a child receives the care they need, '
            'the better their chances of growing into healthy, intelligent and '
            'productive individuals.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 22),
        const BrandFooter(),
      ],
    );
  }

  Widget _ageButton(int years) {
    final selected = _years == years;
    return Semantics(
      button: true,
      selected: selected,
      label: '$years year${years == 1 ? '' : 's'}',
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _years = years),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: selected ? AppColors.primary : AppColors.border),
            boxShadow: selected ? null : AppColors.softShadow,
          ),
          child: Column(
            children: [
              Text('$years',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : AppColors.primaryDark)),
              Text(years == 1 ? 'year' : 'years',
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.9)
                          : AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedKey extends StatelessWidget {
  final String text;
  const _DashedKey({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: 6,
                  height: 3,
                  margin: const EdgeInsets.only(right: 3),
                  color: AppColors.stunted,
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 13.5, color: AppColors.textPrimary, height: 1.4)),
        ),
      ],
    );
  }
}

class _FactsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Color background;
  final String height;

  const _FactsCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.background,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: color,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 6),
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fact(Icons.height_rounded, 'Height', height),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fact(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
              color: background, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 19, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.25)),
            ],
          ),
        ),
      ],
    );
  }
}
