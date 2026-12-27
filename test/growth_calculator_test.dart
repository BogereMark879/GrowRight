import 'package:flutter_test/flutter_test.dart';
import 'package:growright/logic/growth_calculator.dart';
import 'package:growright/models/screening_result.dart';

/// WHO "Simplified field tables", length-for-age, birth to 2 years
/// (the PDFs in the parent GrowRight folder): month → [−3, −2, median, +2, +3].
const _boysField = <int, List<double>>{
  0: [44.2, 46.1, 49.9, 53.7, 55.6],
  1: [48.9, 50.8, 54.7, 58.6, 60.6],
  2: [52.4, 54.4, 58.4, 62.4, 64.4],
  3: [55.3, 57.3, 61.4, 65.5, 67.6],
  4: [57.6, 59.7, 63.9, 68.0, 70.1],
  5: [59.6, 61.7, 65.9, 70.1, 72.2],
  6: [61.2, 63.3, 67.6, 71.9, 74.0],
  7: [62.7, 64.8, 69.2, 73.5, 75.7],
  8: [64.0, 66.2, 70.6, 75.0, 77.2],
  9: [65.2, 67.5, 72.0, 76.5, 78.7],
  10: [66.4, 68.7, 73.3, 77.9, 80.1],
  11: [67.6, 69.9, 74.5, 79.2, 81.5],
  12: [68.6, 71.0, 75.7, 80.5, 82.9],
  13: [69.6, 72.1, 76.9, 81.8, 84.2],
  14: [70.6, 73.1, 78.0, 83.0, 85.5],
  15: [71.6, 74.1, 79.1, 84.2, 86.7],
  16: [72.5, 75.0, 80.2, 85.4, 88.0],
  17: [73.3, 76.0, 81.2, 86.5, 89.2],
  18: [74.2, 76.9, 82.3, 87.7, 90.4],
  19: [75.0, 77.7, 83.2, 88.8, 91.5],
  20: [75.8, 78.6, 84.2, 89.8, 92.6],
  21: [76.5, 79.4, 85.1, 90.9, 93.8],
  22: [77.2, 80.2, 86.0, 91.9, 94.9],
  23: [78.0, 81.0, 86.9, 92.9, 95.9],
  24: [78.7, 81.7, 87.8, 93.9, 97.0],
};

const _girlsField = <int, List<double>>{
  0: [43.6, 45.4, 49.1, 52.9, 54.7],
  1: [47.8, 49.8, 53.7, 57.6, 59.5],
  2: [51.0, 53.0, 57.1, 61.1, 63.2],
  3: [53.5, 55.6, 59.8, 64.0, 66.1],
  4: [55.6, 57.8, 62.1, 66.4, 68.6],
  5: [57.4, 59.6, 64.0, 68.5, 70.7],
  6: [58.9, 61.2, 65.7, 70.3, 72.5],
  7: [60.3, 62.7, 67.3, 71.9, 74.2],
  8: [61.7, 64.0, 68.7, 73.5, 75.8],
  9: [62.9, 65.3, 70.1, 75.0, 77.4],
  10: [64.1, 66.5, 71.5, 76.4, 78.9],
  11: [65.2, 67.7, 72.8, 77.8, 80.3],
  12: [66.3, 68.9, 74.0, 79.2, 81.7],
  13: [67.3, 70.0, 75.2, 80.5, 83.1],
  14: [68.3, 71.0, 76.4, 81.7, 84.4],
  15: [69.3, 72.0, 77.5, 83.0, 85.7],
  16: [70.2, 73.0, 78.6, 84.2, 87.0],
  17: [71.1, 74.0, 79.7, 85.4, 88.2],
  18: [72.0, 74.9, 80.7, 86.5, 89.4],
  19: [72.8, 75.8, 81.7, 87.6, 90.6],
  20: [73.7, 76.7, 82.7, 88.7, 91.7],
  21: [74.5, 77.5, 83.7, 89.8, 92.9],
  22: [75.2, 78.4, 84.6, 90.8, 94.0],
  23: [76.0, 79.2, 85.5, 91.9, 95.0],
  24: [76.7, 80.0, 86.4, 92.9, 96.1],
};

void main() {
  group('reference data matches WHO simplified field tables', () {
    const zs = [-3.0, -2.0, 0.0, 2.0, 3.0];
    for (final entry
        in {Sex.male: _boysField, Sex.female: _girlsField}.entries) {
      test('${entry.key.pluralLabel} 0–24 months', () {
        entry.value.forEach((month, expected) {
          final ref = GrowthCalculator.referenceAt(
              sex: entry.key,
              ageInMonths: month.toDouble(),
              lengthStandard: true);
          for (var i = 0; i < zs.length; i++) {
            final cm = ref.m * (1 + zs[i] * ref.s);
            expect(cm, closeTo(expected[i], 0.051),
                reason: '${entry.key.name} month $month z ${zs[i]}');
          }
        });
      });
    }
  });

  group('GrowthCalculator.calculate', () {
    ScreeningResult calc(Sex sex, DateTime dob, DateTime on, double cm,
            [MeasurementPosition? pos]) =>
        GrowthCalculator.calculate(
          sex: sex,
          dateOfBirth: dob,
          measurementDate: on,
          measuredValueCm: cm,
          position: pos ??
              (GrowthCalculator.usesLengthStandard(
                      GrowthCalculator.ageInDays(dob, on))
                  ? MeasurementPosition.lying
                  : MeasurementPosition.standing),
        );

    test('median at birth gives Z = 0, normal', () {
      final r =
          calc(Sex.male, DateTime(2026, 1, 1), DateTime(2026, 1, 1), 49.8842);
      expect(r.zScore, 0);
      expect(r.classification, GrowthClassification.normal);
    });

    test('classifies stunted and severely stunted', () {
      final dob = DateTime(2025, 1, 1);
      final on = DateTime(2026, 1, 1); // 365 days ≈ 12 months
      expect(calc(Sex.female, dob, on, 68.0).classification,
          GrowthClassification.stunted);
      expect(calc(Sex.female, dob, on, 65.0).classification,
          GrowthClassification.severelyStunted);
      expect(calc(Sex.female, dob, on, 74.0).classification,
          GrowthClassification.normal);
    });

    test('Z-score equals the published formula', () {
      final r =
          calc(Sex.male, DateTime(2023, 3, 10), DateTime(2026, 3, 10), 90.0);
      final expected = (90.0 - r.median) / (r.median * r.s);
      expect(r.zScore, closeTo(expected, 0.005));
      expect(r.usedLengthStandard, isFalse);
    });

    test('standard switches at 731 days', () {
      final dob = DateTime(2024, 1, 1);
      expect(
          calc(Sex.male, dob, dob.add(const Duration(days: 730)), 85)
              .usedLengthStandard,
          isTrue);
      expect(
          calc(Sex.male, dob, dob.add(const Duration(days: 731)), 85)
              .usedLengthStandard,
          isFalse);
    });

    test('applies 0.7 cm posture correction', () {
      final dob = DateTime(2025, 6, 1);
      final on = DateTime(2026, 6, 1);
      final standing =
          calc(Sex.female, dob, on, 72.0, MeasurementPosition.standing);
      expect(standing.measurementWasAdjusted, isTrue);
      expect(standing.adjustedValueCm, closeTo(72.7, 1e-9));

      final older = DateTime(2023, 6, 1);
      final lying =
          calc(Sex.female, older, on, 95.0, MeasurementPosition.lying);
      expect(lying.adjustedValueCm, closeTo(94.3, 1e-9));
    });

    test('rejects invalid dates and ages over 5 years', () {
      expect(
          () => calc(Sex.male, DateTime(2026, 2, 1), DateTime(2026, 1, 1), 50),
          throwsA(isA<InvalidDatesException>()));
      expect(
          () => calc(Sex.male, DateTime(2020, 1, 1), DateTime(2026, 1, 1), 110),
          throwsA(isA<AgeOutOfRangeException>()));
    });

    test('flags implausible measurements', () {
      expect(
          () => calc(Sex.male, DateTime(2025, 1, 1), DateTime(2026, 1, 1), 40),
          throwsA(isA<ImplausibleMeasurementException>()));
    });
  });

  test('formatAge', () {
    expect(formatAge(10), '10 days');
    expect(formatAge(400), '13.14 months');
    expect(formatAge(362), '11.89 months');
    expect(formatAge(731), '24.02 months');
  });
}
