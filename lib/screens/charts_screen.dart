import 'package:flutter/material.dart';

import '../logic/growth_calculator.dart';
import '../models/screening_result.dart';
import '../theme/app_theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import '../widgets/growth_chart.dart';
import 'compare_tab.dart';

enum _Range { under2, over2, all }

/// Two tabs: the WHO length/height-for-age charts (with the same data as
/// a table, like the WHO simplified field tables), and a picture
/// comparison of a healthy child and a stunted child.
class ChartsScreen extends StatelessWidget {
  const ChartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 64,
          title: const BrandTitle(
            'Growth charts',
            leadingAsset: BrandAssets.appIcon,
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(58),
            child: Container(
              height: 48,
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppColors.softShadow,
              ),
              child: const TabBar(
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.show_chart_rounded, size: 20),
                        SizedBox(width: 6),
                        Flexible(child: Text('Growth chart')),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.compare_arrows_rounded, size: 20),
                        SizedBox(width: 6),
                        Flexible(child: Text('Normal vs Stunted')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: const Text(
                  'GrowRight uses the WHO Child Growth Standards to assess '
                  'children\'s length or height according to their age and sex.',
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Expanded(
                child: TabBarView(
                  children: [
                    _ChartTab(),
                    CompareTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartTab extends StatefulWidget {
  const _ChartTab();

  @override
  State<_ChartTab> createState() => _ChartTabState();
}

class _ChartTabState extends State<_ChartTab>
    with AutomaticKeepAliveClientMixin {
  Sex _sex = Sex.female;
  _Range _range = _Range.under2;
  bool _showTable = false;

  int get _min => _range == _Range.over2 ? 24 : 0;
  int get _max => _range == _Range.under2 ? 24 : 60;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final who = _sex == Sex.female ? 'Girls' : 'Boys';
    final isUnder2 = _range == _Range.under2;
    final title = isUnder2 ? '$who: 0–2 years' : '$who: 2–5 years';
    final chartName =
        isUnder2 ? 'WHO Length-for-Age Chart' : 'WHO Height-for-Age Chart';
    final measurementNote = isUnder2
        ? 'Children under 2 years are measured lying down.'
        : 'Children aged 2 years and above are measured standing up.';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        SegmentedButton<Sex>(
          segments: const [
            ButtonSegment(
                value: Sex.female,
                label: Text('Girls'),
                icon: Icon(Icons.female_rounded)),
            ButtonSegment(
                value: Sex.male,
                label: Text('Boys'),
                icon: Icon(Icons.male_rounded)),
          ],
          selected: {_sex},
          onSelectionChanged: (s) => setState(() => _sex = s.first),
        ),
        const SizedBox(height: 10),
        SegmentedButton<_Range>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: _Range.under2, label: Text('0–2 yrs')),
            ButtonSegment(value: _Range.over2, label: Text('2–5 yrs')),
            // ButtonSegment(value: _Range.all, label: Text('0–5 yrs')),
          ],
          selected: {_range},
          onSelectionChanged: (s) => setState(() => _range = s.first),
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    chartName,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                  ),
                  Text(
                    measurementNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: _showTable ? 'Show chart' : 'Show table',
              style: IconButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.primaryDark),
              icon: Icon(_showTable
                  ? Icons.show_chart_rounded
                  : Icons.table_rows_outlined),
              onPressed: () => setState(() => _showTable = !_showTable),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SoftCard(
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 14),
          child: _showTable
              ? _ReferenceTable(sex: _sex, minMonths: _min, maxMonths: _max)
              : Column(
                  children: [
                    GrowthChart(
                      sex: _sex,
                      minMonths: _min,
                      maxMonths: _max,
                      height: 360,
                    ),
                    const SizedBox(height: 10),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: GrowthChartLegend(),
                    ),
                    const SizedBox(height: 6),
                    const Text('Tap or slide across the chart to read it.',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        SoftCard(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ChartGuide(
                measure: isUnder2 ? 'length' : 'height',
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const BrandFooter(),
      ],
    );
  }
}

class _ChartGuide extends StatelessWidget {
  final String measure;

  const _ChartGuide({required this.measure});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How to read the chart',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'GREEN – Normal: Your child\'s $measure is within the normal range for their age.\n'
            'ORANGE – Stunted: Your child is shorter than expected for their age.\n'
            'RED – Severely stunted: Your child is significantly shorter than expected for their age.',
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceTable extends StatelessWidget {
  final Sex sex;
  final int minMonths;
  final int maxMonths;
  const _ReferenceTable(
      {required this.sex, required this.minMonths, required this.maxMonths});

  @override
  Widget build(BuildContext context) {
    const zs = [-3.0, -2.0, 0.0, 2.0, 3.0];
    const headers = ['Age', '−3 SD', '−2 SD', 'Median', '+2 SD', '+3 SD'];
    final headerColors = [
      AppColors.textPrimary,
      AppColors.severelyStunted,
      AppColors.stunted,
      AppColors.normal,
      AppColors.textSecondary,
      AppColors.textSecondary,
    ];

    final rows = <Widget>[];
    for (var m = minMonths; m <= maxMonths; m++) {
      // In the combined view, 24 months appears twice: once as the end of
      // the length standard and once as the start of the height standard.
      final variants = <bool>[
        if (m < 24 || (m == 24 && minMonths < 24)) true,
        if (m >= 24 && (m > 24 || maxMonths > 24)) false,
      ];
      for (final lengthStd in variants) {
        final ref = GrowthCalculator.referenceAt(
            sex: sex, ageInMonths: m.toDouble(), lengthStandard: lengthStd);
        final age = m < 12
            ? '$m mo'
            : '${m ~/ 12}y ${m % 12}m${variants.length > 1 ? (lengthStd ? ' L' : ' H') : ''}';
        rows.add(Container(
          color: rows.length.isEven ? AppColors.surfaceMuted : null,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              _cell(age, bold: true),
              for (final z in zs)
                _cell((ref.m * (1 + z * ref.s)).toStringAsFixed(1),
                    bold: z == 0),
            ],
          ),
        ));
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              for (var i = 0; i < headers.length; i++)
                _cell(headers[i],
                    bold: true, color: headerColors[i], size: 11.5),
            ],
          ),
        ),
        const Divider(height: 1),
        ...rows,
        const SizedBox(height: 8),
        const Text('Values in cm. L = length (lying), H = height (standing).',
            style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _cell(String text,
      {bool bold = false,
      Color color = AppColors.textPrimary,
      double size = 12.5}) {
    return Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
