enum Sex { male, female }

extension SexX on Sex {
  String get childNoun => this == Sex.male ? 'boy' : 'girl';
  String get pluralLabel => this == Sex.male ? 'Boys' : 'Girls';
}

/// How the measurement was physically taken. WHO standards distinguish
/// recumbent length (child lying down) from standing height, and expect
/// a 0.7 cm correction if the "wrong" posture was used for the child's age.
enum MeasurementPosition { lying, standing }

enum GrowthClassification { severelyStunted, stunted, normal }

extension GrowthClassificationX on GrowthClassification {
  String get label {
    switch (this) {
      case GrowthClassification.severelyStunted:
        return 'Severely stunted';
      case GrowthClassification.stunted:
        return 'Stunted';
      case GrowthClassification.normal:
        return 'Normal';
    }
  }

  /// Everyday words for parents and caregivers.
  String get simpleLabel {
    switch (this) {
      case GrowthClassification.severelyStunted:
        return 'Much too short';
      case GrowthClassification.stunted:
        return 'Too short';
      case GrowthClassification.normal:
        return 'Growing well';
    }
  }

  String get simpleTitle {
    switch (this) {
      case GrowthClassification.severelyStunted:
        return 'Your child may be severely stunted';
      case GrowthClassification.stunted:
        return 'Your child may be stunted';
      case GrowthClassification.normal:
        return 'Your child is growing well';
    }
  }

  String get simpleMessage {
    switch (this) {
      case GrowthClassification.severelyStunted:
        return 'Your child is significantly shorter than expected for their age. '
            ' Requires immediate assessment by a qualified health worker.';
      case GrowthClassification.stunted:
        return 'Your child is shorter than expected. '
            ' This may indicate chronic undernutrition or other health problems';
      case GrowthClassification.normal:
        return 'Your child\'s height-for-age is within the normal range according to '
            ' WHO standards.';
    }
  }

  String get explanation {
    switch (this) {
      case GrowthClassification.severelyStunted:
        return 'A height-for-age measurement below −3 standard deviations is '
            'classified as severely stunted according to the 2006 WHO Child '
            'Growth Standards.';
      case GrowthClassification.stunted:
        return 'A height-for-age measurement below −2 standard deviations is '
            'classified as stunted according to the 2006 WHO Child Growth '
            'Standards.';
      case GrowthClassification.normal:
        return 'A height-for-age measurement between −2 and +3 standard '
            'deviations is classified as normal according to the 2006 WHO '
            'Child Growth Standards.';
    }
  }
}

/// Thrown when the child's age falls outside the 0–5 year range that this
/// screening tool (and the WHO standard it uses) covers.
class AgeOutOfRangeException implements Exception {
  final String message;
  AgeOutOfRangeException(this.message);
}

/// Thrown when the measurement date precedes the date of birth.
class InvalidDatesException implements Exception {
  final String message;
  InvalidDatesException(this.message);
}

/// Thrown when the Z-score is outside WHO's plausibility limits (below −6
/// or above +6), which almost always means a measuring or typing error.
class ImplausibleMeasurementException implements Exception {
  final String message;
  final double zScore;
  ImplausibleMeasurementException(this.message, this.zScore);
}

class ScreeningResult {
  final Sex sex;

  /// Z-score rounded to two decimals, as reported by WHO software. The
  /// classification is derived from this value so the label always agrees
  /// with the number shown on screen.
  final double zScore;
  final GrowthClassification classification;
  final int ageInDays;
  final double ageInMonths;
  final bool
      usedLengthStandard; // true = recumbent length, false = standing height
  final bool measurementWasAdjusted;
  final double enteredValueCm;

  /// Measurement after any 0.7 cm posture correction — the value actually
  /// compared against the WHO reference.
  final double adjustedValueCm;

  /// WHO reference median (M) and coefficient of variation (S) at the
  /// child's exact age.
  final double median;
  final double s;

  const ScreeningResult({
    required this.sex,
    required this.zScore,
    required this.classification,
    required this.ageInDays,
    required this.ageInMonths,
    required this.usedLengthStandard,
    required this.measurementWasAdjusted,
    required this.enteredValueCm,
    required this.adjustedValueCm,
    required this.median,
    required this.s,
  });

  /// Length/height at a given Z-score for this child's age and sex.
  double cmAtZ(double z) => median * (1 + z * s);

  bool get isVeryTall => zScore > 3;

  String get formattedZ =>
      '${zScore >= 0 ? '+' : '−'}${zScore.abs().toStringAsFixed(2)}';

  String get ageSummary => formatAge(ageInDays);
}

/// "1 year, 3 months" style summary from an age in days, using WHO's
/// average month length of 30.4375 days.
String formatAge(int ageInDays) {
  if (ageInDays < 31) {
    return '$ageInDays day${ageInDays == 1 ? '' : 's'}';
  }
  final totalMonths = (ageInDays / 30.4375).floor();
  final years = totalMonths ~/ 12;
  final months = totalMonths % 12;
  String plural(int n, String word) => '$n $word${n == 1 ? '' : 's'}';
  if (years == 0) return plural(months, 'month');
  if (months == 0) return plural(years, 'year');
  return '${plural(years, 'year')}, ${plural(months, 'month')}';
}
