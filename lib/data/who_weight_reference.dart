/// WHO Child Growth Standards — Weight-for-age, selected ages.
///
/// Source: World Health Organization, "WHO Child Growth Standards",
/// weight-for-age simplified field tables (boys and girls, birth to
/// 5 years). Values in kg, rounded to 0.1 kg as printed by WHO.
///
/// Used only for the illustrative "normal vs stunted" comparison, so a
/// parent can see the typical weight of a healthy child next to the
/// typical height. Stunting itself is judged on height, never on weight.
library who_weight_reference;

import '../models/screening_result.dart';

class WeightRef {
  final int month;

  /// Median (average) weight of healthy children, kg.
  final double median;

  /// −2 SD — children lighter than this are underweight for their age.
  final double minus2;

  const WeightRef(this.month, this.median, this.minus2);
}

class WhoWeightReference {
  WhoWeightReference._();

  static const List<WeightRef> boys = [
    WeightRef(0, 3.3, 2.5),
    WeightRef(6, 7.9, 6.4),
    WeightRef(12, 9.6, 7.7),
    WeightRef(24, 12.2, 9.7),
    WeightRef(36, 14.3, 11.3),
    WeightRef(48, 16.3, 12.7),
    WeightRef(60, 18.3, 14.1),
  ];

  static const List<WeightRef> girls = [
    WeightRef(0, 3.2, 2.4),
    WeightRef(6, 7.3, 5.7),
    WeightRef(12, 8.9, 7.0),
    WeightRef(24, 11.5, 9.0),
    WeightRef(36, 13.9, 10.8),
    WeightRef(48, 16.1, 12.3),
    WeightRef(60, 18.2, 13.7),
  ];

  static WeightRef at(Sex sex, int month) {
    final table = sex == Sex.male ? boys : girls;
    return table.firstWhere((r) => r.month == month,
        orElse: () =>
            throw ArgumentError('No weight reference at $month months'));
  }
}
