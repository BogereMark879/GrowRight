import '../data/who_lms_data.dart';
import '../models/screening_result.dart';

/// Implements the WHO Child Growth Standards height-for-age Z-score
/// calculation for children from birth to 5 years (0–60 months).
///
/// Methodology notes:
/// - WHO fixes L = 1 for length/height-for-age, so
///     Z = (measurement − M) / (M × S)
///   where M (median) and S (coefficient of variation) come from the
///   official WHO reference tables in [WhoLmsData].
/// - Age is counted in whole days between two calendar dates and converted
///   to months with WHO's average month length of 30.4375 days.
/// - Children under 731 days (24 months) are referenced against the
///   *length* (recumbent, lying down) standard; children 24 months and
///   older against the *height* (standing) standard, per WHO methodology.
/// - If a measurement was taken in the "wrong" position for the child's
///   age, WHO's standard correction of 0.7 cm is applied first:
///     • standing height on a child < 24 months → add 0.7 cm
///     • recumbent length on a child ≥ 24 months → subtract 0.7 cm
/// - Z-scores below −6 or above +6 are treated as implausible (WHO flag
///   limits for height-for-age) and the user is asked to re-measure.
class GrowthCalculator {
  GrowthCalculator._();

  static const double daysPerMonth = 30.4375;
  static const double positionAdjustmentCm = 0.7;
  static const int lengthStandardMaxDays = 731; // exclusive: 24 months
  static const int maxAgeDays = 1856; // 60 months
  static const double plausibleZLimit = 6;

  static int ageInDays(DateTime dateOfBirth, DateTime measurementDate) {
    // Compare calendar dates in UTC so daylight-saving shifts and times of
    // day can never change the day count.
    final dob =
        DateTime.utc(dateOfBirth.year, dateOfBirth.month, dateOfBirth.day);
    final measured = DateTime.utc(
        measurementDate.year, measurementDate.month, measurementDate.day);
    return measured.difference(dob).inDays;
  }

  static bool usesLengthStandard(int ageInDays) =>
      ageInDays < lengthStandardMaxDays;

  static ScreeningResult calculate({
    required Sex sex,
    required DateTime dateOfBirth,
    required DateTime measurementDate,
    required double measuredValueCm,
    required MeasurementPosition position,
  }) {
    final days = ageInDays(dateOfBirth, measurementDate);

    if (days < 0) {
      throw InvalidDatesException(
        'The measurement date cannot be before the date of birth.',
      );
    }
    if (days > maxAgeDays) {
      throw AgeOutOfRangeException(
        'This tool covers children from birth to 5 years old. '
        'The dates entered put the child outside that range.',
      );
    }

    final ageInMonths = days / daysPerMonth;
    final usedLengthStandard = usesLengthStandard(days);

    var adjustedValue = measuredValueCm;
    var wasAdjusted = false;
    if (usedLengthStandard && position == MeasurementPosition.standing) {
      adjustedValue += positionAdjustmentCm;
      wasAdjusted = true;
    } else if (!usedLengthStandard && position == MeasurementPosition.lying) {
      adjustedValue -= positionAdjustmentCm;
      wasAdjusted = true;
    }

    final lms = referenceAt(
      sex: sex,
      ageInMonths: ageInMonths,
      lengthStandard: usedLengthStandard,
    );
    final rawZ = (adjustedValue - lms.m) / (lms.m * lms.s);
    final z = (rawZ * 100).roundToDouble() / 100;

    if (z.abs() > plausibleZLimit) {
      throw ImplausibleMeasurementException(
        'This measurement is very far from what is expected for a child of '
        'this age (Z-score ${z.toStringAsFixed(1)}). It is most likely a '
        'measuring or typing error. Please check the dates and measure the '
        'child again.',
        z,
      );
    }

    return ScreeningResult(
      sex: sex,
      zScore: z,
      classification: classify(z),
      ageInDays: days,
      ageInMonths: ageInMonths,
      usedLengthStandard: usedLengthStandard,
      measurementWasAdjusted: wasAdjusted,
      enteredValueCm: measuredValueCm,
      adjustedValueCm: adjustedValue,
      median: lms.m,
      s: lms.s,
    );
  }

  /// WHO reference M and S for an exact age, linearly interpolated between
  /// the two nearest whole-month rows.
  static LmsPoint referenceAt({
    required Sex sex,
    required double ageInMonths,
    required bool lengthStandard,
  }) {
    return _interpolate(
        tableFor(sex: sex, lengthStandard: lengthStandard), ageInMonths);
  }

  static List<LmsPoint> tableFor({
    required Sex sex,
    required bool lengthStandard,
  }) {
    if (lengthStandard) {
      return sex == Sex.male
          ? WhoLmsData.boysLength0to24
          : WhoLmsData.girlsLength0to24;
    }
    return sex == Sex.male
        ? WhoLmsData.boysHeight24to60
        : WhoLmsData.girlsHeight24to60;
  }

  static LmsPoint _interpolate(List<LmsPoint> table, double ageMonths) {
    if (ageMonths <= table.first.month) return table.first;
    if (ageMonths >= table.last.month) return table.last;

    for (var i = 0; i < table.length - 1; i++) {
      final a = table[i];
      final b = table[i + 1];
      if (ageMonths >= a.month && ageMonths <= b.month) {
        final t = (ageMonths - a.month) / (b.month - a.month);
        return LmsPoint(
          ageMonths,
          a.m + (b.m - a.m) * t,
          a.s + (b.s - a.s) * t,
        );
      }
    }
    return table.last;
  }

  static GrowthClassification classify(double z) {
    if (z < -3) return GrowthClassification.severelyStunted;
    if (z < -2) return GrowthClassification.stunted;
    return GrowthClassification.normal;
  }
}
