import 'package:flutter/material.dart';

import '../models/screening_result.dart';
import '../theme/app_theme.dart';
import '../widgets/brand.dart';
import '../widgets/child_figure.dart';
import '../widgets/common.dart';
import '../widgets/disclaimer_card.dart';
import '../widgets/growth_chart.dart';
import '../widgets/zscore_gauge.dart';

/// The result, told first in plain words and pictures for parents and
/// caregivers. The technical WHO details (Z-score, cut-offs, formula) are
/// kept in a section for health workers further down.
class ResultScreen extends StatelessWidget {
  final ScreeningResult result;
  final VoidCallback? onNewCheck;
  const ResultScreen({super.key, required this.result, this.onNewCheck});

  @override
  Widget build(BuildContext context) {
    final style = ClassificationStyle.of(result.classification);
    final under2 = result.usedLengthStandard;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: const BrandTitle('Your child\'s result'),
      ),
      body: BrandWatermark(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              _StatusHero(result: result, style: style),
              const SizedBox(height: 16),
              _TrafficLight(current: result.classification),

              // ── Picture comparison ──────────────────────────────────
              const SizedBox(height: 26),
              const AccentHeading('Your child next to a healthy child'),
              _ComparisonCard(result: result, style: style),

              // ── What to do ──────────────────────────────────────────
              const SizedBox(height: 26),
              const AccentHeading('What to do now'),
              SoftCard(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
                child: Column(
                  children: _actionsFor(result.classification),
                ),
              ),
              if (result.isVeryTall) ...[
                const SizedBox(height: 12),
                const InfoBanner(
                  icon: Icons.height_rounded,
                  text: 'Your child is very tall for their age. This is '
                      'rarely a problem, but please check the measurement '
                      'and the dates. If they are correct, you may tell a '
                      'health worker at your next visit.',
                ),
              ],

              // ── Growth chart ────────────────────────────────────────
              const SizedBox(height: 26),
              AccentHeading(under2
                  ? 'Growth chart · ${result.sex.pluralLabel} · birth to 2 years'
                  : 'Growth chart · ${result.sex.pluralLabel} · 2 to 5 years'),
              SoftCard(
                padding: const EdgeInsets.fromLTRB(8, 14, 8, 14),
                child: Column(
                  children: [
                    GrowthChart(
                      sex: result.sex,
                      minMonths: under2 ? 0 : 24,
                      maxMonths: under2 ? 24 : 60,
                      point: ChartPoint(result.ageInMonths,
                          result.adjustedValueCm, style.color),
                    ),
                    const SizedBox(height: 10),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: GrowthChartLegend(
                        showChild: true,
                        stuntingLineLabel: 'Stunting line',
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                        'The dot is your child. Tap the chart to read it.',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),

              // ── For health workers ──────────────────────────────────
              const SizedBox(height: 16),
              _HealthWorkerDetails(result: result, style: style),

              const SizedBox(height: 20),
              const DisclaimerCard(text: DisclaimerCard.resultText),

              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: () {
                  onNewCheck?.call();
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('Check another child'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Change the numbers'),
              ),
              const SizedBox(height: 14),
              const Center(
                child: Text(
                  'This result is not saved. It disappears when you leave.',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 20),
              const BrandFooter(),
            ],
          ),
        ),
      ),
    );
  }

  static List<Widget> _actionsFor(GrowthClassification c) {
    switch (c) {
      case GrowthClassification.severelyStunted:
        return const [
          ActionStep(
            icon: Icons.local_hospital_rounded,
            title: 'Seek help immediately',
            text: 'Visit a health worker for further assessment and advice.',
            color: AppColors.severelyStunted,
          ),
          ActionStep(
            icon: Icons.child_care_rounded,
            title: 'Proper breastfeeding',
            text:
                'Give only breast milk for the first 6 months. Introduce nutritious foods at 6 months and continue breastfeeding until 2 years.',
            color: AppColors.stunted,
          ),
          ActionStep(
            icon: Icons.clean_hands_rounded,
            title: 'Good hygiene',
            text:
                'Use safe water, wash hands with soap, keep food clean, and use proper sanitation.',
            color: AppColors.boyShirt,
          ),
          ActionStep(
            icon: Icons.restaurant_rounded,
            title: 'Balanced diet',
            text:
                'Give your child a variety of healthy foods from 6 months, including fruits, vegetables and proteins.',
            color: AppColors.primary,
          ),
          ActionStep(
            icon: Icons.vaccines_rounded,
            title: 'Vaccinations and check-ups',
            text:
                'Go for regular child vaccinations and health check-ups, and ensure recommended vitamin A supplementation and deworming.',
            color: AppColors.primary,
          ),
          ActionStep(
            icon: Icons.show_chart_rounded,
            title: 'Growth screening',
            text: 'Keep checking your child’s growth regularly',
            color: AppColors.primary,
          ),
        ];
      case GrowthClassification.stunted:
        return const [
          ActionStep(
            icon: Icons.local_hospital_rounded,
            title: 'Seek help',
            text: 'Visit a health worker for further assessment and advice. ',
            color: AppColors.stunted,
          ),
          ActionStep(
            icon: Icons.child_care_rounded,
            title: 'Proper breastfeeding',
            text:
                'Give only breast milk for the first 6 months. Introduce nutritious foods at 6'
                'months and continue breastfeeding until 2 years. ',
            color: AppColors.primary,
          ),
          ActionStep(
            icon: Icons.clean_hands_rounded,
            title: 'Good hygiene',
            text:
                'Use safe water, wash hands with soap, keep food clean, and use proper sanitation.',
            color: AppColors.boyShirt,
          ),
          ActionStep(
            icon: Icons.restaurant_rounded,
            title: 'Balanced diet',
            text:
                'Give your child a variety of healthy foods from 6 months, including fruits, vegetables and proteins.',
            color: AppColors.accent,
          ),
          ActionStep(
            icon: Icons.vaccines_rounded,
            title: 'Vaccinations and check-ups',
            text:
                'Go for regular child vaccinations and health check-ups, and ensure recommended vitamin A supplementation and deworming.',
            color: AppColors.accent,
          ),
          ActionStep(
            icon: Icons.show_chart_rounded,
            title: 'Growth screening',
            text: 'Keep checking your child’s growth regularly.',
            color: AppColors.accent,
          ),
        ];
      case GrowthClassification.normal:
        return const [
          ActionStep(
            icon: Icons.restaurant_rounded,
            title: 'Balanced diet',
            text:
                'Keep giving your child a variety of healthy foods from 6 months, including fruits, vegetables and proteins',
            color: AppColors.primary,
          ),
          ActionStep(
            icon: Icons.child_care_rounded,
            title: 'Proper breastfeeding',
            text:
                'Give only breast milk for the first 6 months. Introduce nutritious foods at 6 months and continue breastfeeding until 2 years.',
            color: AppColors.girlDress,
          ),
          ActionStep(
            icon: Icons.clean_hands_rounded,
            title: 'Good hygiene',
            text:
                'Use safe water, wash hands with soap, keep food clean, and use proper sanitation.',
            color: AppColors.boyShirt,
          ),
          ActionStep(
            icon: Icons.vaccines_rounded,
            title: 'Medical check-ups',
            text: 'Keep up regular vaccinations and health visits.',
            color: AppColors.accent,
          ),
          ActionStep(
            icon: Icons.show_chart_rounded,
            title: 'Growth screening',
            text: 'Keep checking your child’s growth regularly',
            color: AppColors.accent,
          ),
        ];
    }
  }
}

/// Big coloured headline card: the whole answer at a glance.
class _StatusHero extends StatelessWidget {
  final ScreeningResult result;
  final ClassificationStyle style;
  const _StatusHero({required this.result, required this.style});

  @override
  Widget build(BuildContext context) {
    final darker = Color.lerp(style.color, Colors.black, 0.25)!;
    return Semantics(
      container: true,
      label: '${result.classification.simpleTitle}. '
          '${result.classification.simpleMessage}',
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [style.color, darker],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: style.color.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(style.icon, color: Colors.white, size: 18),
                            const SizedBox(width: 6),
                            Text(result.classification.simpleLabel,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        result.classification.simpleTitle,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            height: 1.2,
                            fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              result.classification.simpleMessage,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.95),
                  fontSize: 15,
                  height: 1.45),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(Icons.cake_outlined, result.ageSummary),
                _chip(
                    result.sex == Sex.female
                        ? Icons.female_rounded
                        : Icons.male_rounded,
                    result.sex == Sex.female ? 'Girl' : 'Boy'),
                _chip(Icons.straighten_rounded,
                    '${result.enteredValueCm.toStringAsFixed(1)} cm'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: style.color),
          const SizedBox(width: 5),
          Text(text,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

/// Three-step "traffic light": much too short · too short · growing well.
class _TrafficLight extends StatelessWidget {
  final GrowthClassification current;
  const _TrafficLight({required this.current});

  @override
  Widget build(BuildContext context) {
    const order = [
      GrowthClassification.severelyStunted,
      GrowthClassification.stunted,
      GrowthClassification.normal,
    ];
    return Row(
      children: [
        for (var i = 0; i < order.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _light(order[i], order[i] == current)),
        ],
      ],
    );
  }

  Widget _light(GrowthClassification c, bool active) {
    final s = ClassificationStyle.of(c);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: active ? s.color : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: active ? s.color : s.color.withValues(alpha: 0.3),
            width: 1.5),
        boxShadow: active
            ? [
                BoxShadow(
                    color: s.color.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4))
              ]
            : null,
      ),
      child: Column(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? Colors.white : s.color.withValues(alpha: 0.35),
            ),
            child: active
                ? Icon(Icons.check_rounded, size: 16, color: s.color)
                : null,
          ),
          const SizedBox(height: 6),
          Text(
            c.simpleLabel,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              color: active ? Colors.white : s.color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

/// Your child drawn next to an average healthy child of the same age and
/// sex, with the stunting line, plus the same facts in plain words.
class _ComparisonCard extends StatelessWidget {
  final ScreeningResult result;
  final ClassificationStyle style;
  const _ComparisonCard({required this.result, required this.style});

  @override
  Widget build(BuildContext context) {
    final yours = result.adjustedValueCm;
    final healthy = result.cmAtZ(0);
    final line = result.cmAtZ(-2);
    final normal = result.classification == GrowthClassification.normal;

    return SoftCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeightCompareScene(
            sex: result.sex,
            ageMonths: result.ageInMonths,
            height: 250,
            children: [
              SceneChild(
                heightCm: yours,
                label: 'Your child',
                tagColor: style.color,
                smiling: normal,
              ),
              SceneChild(
                heightCm: healthy,
                label: 'Normal child\n(average)',
                tagColor: AppColors.normal,
              ),
            ],
            lines: [SceneLine(line, AppColors.stunted)],
          ),
          const SizedBox(height: 14),
          _LineKey(
            color: AppColors.stunted,
            text: 'Stunting line: ${line.toStringAsFixed(1)} cm.',
          ),
        ],
      ),
    );
  }
}

class _LineKey extends StatelessWidget {
  final Color color;
  final String text;
  const _LineKey({required this.color, required this.text});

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
                  color: color,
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

/// Technical WHO details, folded away so they don't confuse parents but
/// are one tap away for a health worker.
class _HealthWorkerDetails extends StatelessWidget {
  final ScreeningResult result;
  final ClassificationStyle style;
  const _HealthWorkerDetails({required this.result, required this.style});

  @override
  Widget build(BuildContext context) {
    final under2 = result.usedLengthStandard;
    final measureWord = under2 ? 'length' : 'height';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.medical_information_outlined,
                color: AppColors.primaryDark),
          ),
          title: const Text('For health workers',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
          subtitle: Text(
              'Z-score ${result.formattedZ} · WHO: ${result.classification.label}',
              style: const TextStyle(fontSize: 12.5)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Height-for-age Z-score',
                style: Theme.of(context).textTheme.bodyMedium),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  result.formattedZ,
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.05,
                  ),
                ),
                const SizedBox(width: 8),
                const Padding(
                  padding: EdgeInsets.only(bottom: 5),
                  child: Text('standard deviations',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('WHO categorization: ${result.classification.label}',
                style: TextStyle(
                    color: style.color,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5)),
            const SizedBox(height: 18),
            ZScoreGauge(
              zScore: result.zScore,
              colors: GrowthClassificationColors(
                  foreground: style.color, background: style.background),
            ),
            const SizedBox(height: 4),
            Text(result.classification.explanation,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.45)),
            const SizedBox(height: 12),
            _refRow('Child\'s $measureWord',
                '${result.adjustedValueCm.toStringAsFixed(1)} cm',
                bold: true, swatch: style.color),
            const Divider(height: 1),
            _refRow('Median (0 SD)', '${result.cmAtZ(0).toStringAsFixed(1)} cm',
                swatch: AppColors.normal),
            const Divider(height: 1),
            _refRow(
                '−2 SD (stunted)', '${result.cmAtZ(-2).toStringAsFixed(1)} cm',
                swatch: AppColors.stunted),
            const Divider(height: 1),
            _refRow('−3 SD (severely stunted)',
                '${result.cmAtZ(-3).toStringAsFixed(1)} cm',
                swatch: AppColors.severelyStunted),
            const SizedBox(height: 14),
            _calcRow(
                'Standard used',
                under2
                    ? 'WHO length-for-age (lying down), ${result.sex.pluralLabel.toLowerCase()}, birth–2 years'
                    : 'WHO height-for-age (standing), ${result.sex.pluralLabel.toLowerCase()}, 2–5 years'),
            _calcRow('Age',
                '${result.ageInDays} days = ${result.ageInMonths.toStringAsFixed(2)} months'),
            _calcRow('Measurement entered',
                '${result.enteredValueCm.toStringAsFixed(1)} cm'),
            if (result.measurementWasAdjusted)
              _calcRow(
                'Position correction',
                under2
                    ? '+0.7 cm (measured standing) → ${result.adjustedValueCm.toStringAsFixed(1)} cm'
                    : '−0.7 cm (measured lying down) → ${result.adjustedValueCm.toStringAsFixed(1)} cm',
              ),
            _calcRow(
                'WHO median (M)', '${result.median.toStringAsFixed(4)} cm'),
            _calcRow('WHO coefficient of variation (S)',
                result.s.toStringAsFixed(5)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Z = (measurement − M) ÷ (M × S)\n'
                '  = (${result.adjustedValueCm.toStringAsFixed(1)} − ${result.median.toStringAsFixed(2)}) ÷ '
                '(${result.median.toStringAsFixed(2)} × ${result.s.toStringAsFixed(5)})\n'
                '  = ${result.formattedZ}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                  color: AppColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _refRow(String label, String value,
      {bool bold = false, required Color swatch}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: swatch, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: 13.5,
                    color:
                        bold ? AppColors.textPrimary : AppColors.textSecondary,
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
          ),
          Text(value,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _calcRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary)),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}
