import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';

/// Educational guidance for parents and caregivers, in simple words.
/// Purely informational: no treatment, medication or clinical advice.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const BrandTitle(
          'Learn',
          leadingAsset: BrandAssets.appIcon,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: const [
            PageHero(
              title: 'Stunting in simple words',
              text:
                  'Stunting means a child is too short for their age. It is a '
                  'sign of undernutrition, resulting from inadequate food, '
                  'poor-quality diets and repeated infections during the first '
                  '1,000 days of life—from conception until the child\'s second '
                  'birthday. Teenage pregnancies and poor breastfeeding '
                  'practices can also contribute to stunting. Stunting does not only affect a child\'s physical '
                  'growth, it can also affect brain development, learning '
                  'abilities and immune system.',
            ),
            SizedBox(height: 20),
            _Topic(
              icon: Icons.airline_seat_flat_rounded,
              color: AppColors.boyShirt,
              title: 'Measure your child from 0 to 2 years (lying down)',
              initiallyExpanded: true,
              emphasizeInstructionHeadings: true,
              illustrationAsset:
                  'assets/images/Screenshot 2026-12-19 103204.png',
              illustrationSemanticLabel:
                  'A child lying down while being measured from head to feet.',
              body: 'What you need:\n'
                  '• A flat floor or firm surface.\n'
                  '• A measuring tape.\n'
                  '• Two books or other straight, flat objects.\n'
                  '• Two people to help.\n\n'
                  'Steps:',
              steps: [
                'Remove your child\'s shoes, socks, hat and hair clips.',
                'Lay your child flat on their back on the floor.',
                'Place one book gently against the top of the child\'s head.',
                'Gently straighten the child\'s legs.',
                'Place the second book against the soles of the feet, at a right angle.',
                'Mark the positions of both books.',
                'Measure the distance between the marks using a measuring tape.',
                'Record the measurement in centimetres (cm).',
              ],
              note: 'Keep your child straight and measure carefully. This '
                  'household method gives an estimate and may not be as '
                  'accurate as a proper measuring board.',
            ),
            _Topic(
              icon: Icons.accessibility_new_rounded,
              color: AppColors.primary,
              title: 'Measure your child from 2 to 5 years (standing up)',
              emphasizeInstructionHeadings: true,
              illustrationAsset:
                  'assets/images/Measuring a child standing up.png',
              illustrationSemanticLabel:
                  'A child standing against a wall while being measured.',
              body: 'What you need:\n'
                  '• A flat wall.\n'
                  '• A measuring tape.\n'
                  '• A flat book or ruler.\n'
                  '• A pencil.\n\n'
                  'Steps:',
              steps: [
                'Remove your child\'s shoes, socks, hat and hair clips.',
                'Ask your child to stand straight against the wall.',
                'Keep the feet flat on the floor and the legs straight.',
                'Make sure your child looks straight ahead.',
                'Place a flat book on top of the head, keeping it straight against the wall.',
                'Mark where the bottom of the book touches the wall.',
                'Measure from the floor to the mark.',
                'Record the measurement in centimetres (cm).',
              ],
              note:
                  'Measure carefully. An incorrect measurement can give an incorrect result.',
            ),
            _Topic(
              icon: Icons.traffic_rounded,
              color: AppColors.stunted,
              colorBar: true,
              title: 'What do the colours mean?',
              colorStatusLabels: true,
              points: [
                'GREEN — normal growth. Your child\'s length/height-for-age is within the normal range according to WHO standards. Continue providing nutritious food, good health care and regular growth monitoring.',
                'ORANGE — stunted. Your child is shorter than expected for their age. This may indicate chronic undernutrition or other health problems. Visit a health worker for further assessment and advice.',
                'RED — severely stunted. Your child is significantly shorter than expected for their age. Requires immediate assessment by a qualified health worker.',
              ],
            ),
            _Topic(
              icon: Icons.child_care_rounded,
              color: AppColors.girlDress,
              colorBar: true,
              title: 'Why stunting matters',
              body:
                  'Stunting can have serious consequences for a child\'s health, '
                  'development and future. Stunted children may have weaker '
                  'immune systems and a higher risk of infections and illnesses. '
                  'It can affect brain development, learning, memory and school '
                  'performance. Adults who were stunted as children may have '
                  'lower earning potential, lower productivity and fewer job '
                  'opportunities. Poor nutrition during early childhood can '
                  'also increase the risk of certain chronic diseases, such as diabetes and cancer, later in life.',
            ),
            _Topic(
              icon: Icons.eco_rounded,
              color: AppColors.normal,
              colorBar: true,
              title: 'How to prevent stunting',
              body: 'Preventing stunting starts during pregnancy and continues '
                  'throughout the first 1,000 days of a child\'s life.\n',
              sections: [
                _TopicSection(
                  icon: Icons.pregnant_woman_rounded,
                  color: AppColors.girlDress,
                  title: 'Healthy pregnancy',
                  text:
                      'Avoid teenage pregnancies and attend antenatal care. Practise family planning and allow sufficient time between births, preferably 2 years.',
                ),
                _TopicSection(
                  icon: Icons.child_care_rounded,
                  color: AppColors.severelyStunted,
                  title: 'Proper breastfeeding',
                  text:
                      'Give only breast milk for the first 6 months. Introduce nutritious foods at 6 months and continue breastfeeding until 2 years.',
                ),
                _TopicSection(
                  icon: Icons.water_drop_rounded,
                  color: AppColors.boyShirt,
                  title: 'Good hygiene',
                  text:
                      'Drink safe water, wash hands with soap, keep food clean, and use proper sanitation.',
                ),
                _TopicSection(
                  icon: Icons.restaurant_rounded,
                  color: AppColors.primary,
                  title: 'Balanced diet',
                  text:
                      'Eat nutritious foods during pregnancy and breastfeeding. Give your child a variety of healthy foods from 6 months, including fruits, vegetables and proteins.',
                ),
                _TopicSection(
                  icon: Icons.pest_control_rounded,
                  color: AppColors.stunted,
                  title: 'Prevent diseases',
                  text:
                      'Sleep under insecticide-treated mosquito nets. Seek prompt treatment for fever, diarrhoea and other illnesses.',
                ),
                _TopicSection(
                  icon: Icons.vaccines_rounded,
                  color: AppColors.accent,
                  title: 'Vaccination and check-ups',
                  text:
                      'Go for regular child vaccinations and health check-ups, and ensure recommended vitamin A supplementation and deworming.',
                ),
              ],
            ),
            _Topic(
              icon: Icons.local_hospital_rounded,
              color: AppColors.severelyStunted,
              colorBar: true,
              title: 'When to see a health worker',
              points: [
                'When your child is identified as stunted (orange result) or severely stunted (red result).',
                'When your child is slow to speak, walk or develop motor skills.',
                'When your child has low energy, poor appetite or gets sick frequently.',
              ],
            ),
            _Topic(
              icon: Icons.insights_rounded,
              color: AppColors.accent,
              colorBar: true,
              title: 'For health workers: what is a Z-score?',
              body:
                  'A Z-score is a number that shows how far a child\'s height '
                  'sits from the median of children of the same sex and age. '
                  'It is a measure of standard deviation.\n'
                  'WHO classifications:\n'
                  '• Normal: Z-score above -2 SD\n'
                  '• Stunted: Z-score below -2 SD but above -3 SD\n'
                  '• Severely stunted: Z-score below -3 SD.',
            ),
            SizedBox(height: 8),
            Text(
              'Disclaimer: GrowRight is intended for screening and educational '
              'purposes only. It does not provide medical diagnosis or treatment. '
              'Always consult a qualified health worker for professional advice.',
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
            SizedBox(height: 20),
            BrandFooter(),
          ],
        ),
      ),
    );
  }
}

class _Topic extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? body;
  final List<String>? points;
  final List<String>? steps;
  final List<_TopicSection>? sections;
  final bool initiallyExpanded;
  final bool colorBar;
  final bool emphasizeInstructionHeadings;
  final bool colorStatusLabels;
  final String? illustrationAsset;
  final String? illustrationSemanticLabel;
  final String? note;

  const _Topic({
    required this.icon,
    required this.color,
    required this.title,
    this.body,
    this.points,
    this.steps,
    this.sections,
    this.initiallyExpanded = false,
    this.colorBar = false,
    this.emphasizeInstructionHeadings = false,
    this.colorStatusLabels = false,
    this.illustrationAsset,
    this.illustrationSemanticLabel,
    this.note,
  });

  List<InlineSpan> _instructionBodySpans(String text) {
    final spans = <InlineSpan>[];
    var start = 0;
    for (final match in RegExp(r'What you need:|Steps:').allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      spans.add(TextSpan(
        text: match.group(0),
        style: const TextStyle(fontWeight: FontWeight.w800),
      ));
      start = match.end;
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }
    return spans;
  }

  Widget _coloredStatusPoint(String point) {
    final match = RegExp(r'^(GREEN|ORANGE|RED)').firstMatch(point);
    if (match == null) {
      return BulletRow(Icons.check_circle_rounded, point, iconColor: color);
    }

    final label = match.group(0)!;
    final labelColor = switch (label) {
      'GREEN' => AppColors.normal,
      'ORANGE' => AppColors.stunted,
      _ => AppColors.severelyStunted,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_rounded, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: TextStyle(
                      color: labelColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(text: point.substring(label.length)),
                ],
              ),
              style: const TextStyle(
                fontSize: 14.5,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: initiallyExpanded,
            tilePadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: colorBar
                ? SizedBox(
                    width: 46,
                    height: 46,
                    child: Center(
                      child: Container(
                        width: 4,
                        height: 28,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  )
                : Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: color, size: 26),
                  ),
            title: Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                    color: AppColors.textPrimary)),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (illustrationAsset != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    illustrationAsset!,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    semanticLabel: illustrationSemanticLabel ?? title,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (body != null)
                emphasizeInstructionHeadings
                    ? Text.rich(
                        TextSpan(children: _instructionBodySpans(body!)),
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: AppColors.textPrimary,
                        ),
                      )
                    : Text(body!,
                        style: const TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            color: AppColors.textPrimary)),
              if (points != null)
                for (final p in points!)
                  colorStatusLabels
                      ? _coloredStatusPoint(p)
                      : BulletRow(Icons.check_circle_rounded, p,
                          iconColor: color),
              if (steps != null)
                for (var i = 0; i < steps!.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${i + 1}.',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            steps![i],
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              if (note != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Important: $note',
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              if (sections != null)
                for (final section in sections!)
                  ActionStep(
                    icon: section.icon,
                    title: section.title,
                    text: section.text,
                    color: section.color,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicSection {
  final IconData icon;
  final Color color;
  final String title;
  final String text;

  const _TopicSection({
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
  });
}
