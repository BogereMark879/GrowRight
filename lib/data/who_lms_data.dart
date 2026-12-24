/// WHO Child Growth Standards — Length/Height-for-age reference data.
///
/// Source: World Health Organization, "WHO Child Growth Standards"
/// (https://www.who.int/tools/child-growth-standards/standards/length-height-for-age),
/// official z-score tables:
///   - Length-for-age BOYS,  Birth to 2 years
///   - Length-for-age GIRLS, Birth to 2 years
///   - Height-for-age BOYS,  2 to 5 years
///   - Height-for-age GIRLS, 2 to 5 years
///
/// For this indicator WHO fixes the Box-Cox power L = 1 at every age, so
/// each row only needs the median (M, in cm) and the coefficient of
/// variation (S). The z-score for a measurement X is then:
///
///   Z = (X - M) / (M * S)
///
/// Values below are the WHO-published M and S per completed month of age.
/// GrowthCalculator linearly interpolates between adjacent months for
/// children whose exact age falls between two whole months.
library who_lms_data;

class LmsPoint {
  final double month;
  final double m; // median, cm
  final double s; // coefficient of variation
  const LmsPoint(this.month, this.m, this.s);
}

class WhoLmsData {
  WhoLmsData._();

  /// Recumbent length-for-age, boys, 0–24 months.
  static const List<LmsPoint> boysLength0to24 = [
    LmsPoint(0, 49.8842, 0.03795),
    LmsPoint(1, 54.7244, 0.03557),
    LmsPoint(2, 58.4249, 0.03424),
    LmsPoint(3, 61.4292, 0.03328),
    LmsPoint(4, 63.8860, 0.03257),
    LmsPoint(5, 65.9026, 0.03204),
    LmsPoint(6, 67.6236, 0.03165),
    LmsPoint(7, 69.1645, 0.03139),
    LmsPoint(8, 70.5994, 0.03124),
    LmsPoint(9, 71.9687, 0.03117),
    LmsPoint(10, 73.2812, 0.03118),
    LmsPoint(11, 74.5388, 0.03125),
    LmsPoint(12, 75.7488, 0.03137),
    LmsPoint(13, 76.9186, 0.03154),
    LmsPoint(14, 78.0497, 0.03174),
    LmsPoint(15, 79.1458, 0.03197),
    LmsPoint(16, 80.2113, 0.03222),
    LmsPoint(17, 81.2487, 0.03250),
    LmsPoint(18, 82.2587, 0.03279),
    LmsPoint(19, 83.2418, 0.03310),
    LmsPoint(20, 84.1996, 0.03342),
    LmsPoint(21, 85.1348, 0.03376),
    LmsPoint(22, 86.0477, 0.03410),
    LmsPoint(23, 86.9410, 0.03445),
    LmsPoint(24, 87.8161, 0.03479),
  ];

  /// Recumbent length-for-age, girls, 0–24 months.
  static const List<LmsPoint> girlsLength0to24 = [
    LmsPoint(0, 49.1477, 0.03790),
    LmsPoint(1, 53.6872, 0.03640),
    LmsPoint(2, 57.0673, 0.03568),
    LmsPoint(3, 59.8029, 0.03520),
    LmsPoint(4, 62.0899, 0.03486),
    LmsPoint(5, 64.0301, 0.03463),
    LmsPoint(6, 65.7311, 0.03448),
    LmsPoint(7, 67.2873, 0.03441),
    LmsPoint(8, 68.7498, 0.03440),
    LmsPoint(9, 70.1435, 0.03444),
    LmsPoint(10, 71.4818, 0.03452),
    LmsPoint(11, 72.7710, 0.03464),
    LmsPoint(12, 74.0150, 0.03479),
    LmsPoint(13, 75.2176, 0.03496),
    LmsPoint(14, 76.3817, 0.03514),
    LmsPoint(15, 77.5099, 0.03534),
    LmsPoint(16, 78.6055, 0.03555),
    LmsPoint(17, 79.6710, 0.03576),
    LmsPoint(18, 80.7079, 0.03598),
    LmsPoint(19, 81.7182, 0.03620),
    LmsPoint(20, 82.7036, 0.03643),
    LmsPoint(21, 83.6654, 0.03666),
    LmsPoint(22, 84.6040, 0.03688),
    LmsPoint(23, 85.5202, 0.03711),
    LmsPoint(24, 86.4153, 0.03734),
  ];

  /// Standing height-for-age, boys, 24–60 months.
  static const List<LmsPoint> boysHeight24to60 = [
    LmsPoint(24, 87.1161, 0.03507),
    LmsPoint(25, 87.9720, 0.03542),
    LmsPoint(26, 88.8065, 0.03576),
    LmsPoint(27, 89.6197, 0.03610),
    LmsPoint(28, 90.4120, 0.03642),
    LmsPoint(29, 91.1828, 0.03674),
    LmsPoint(30, 91.9327, 0.03704),
    LmsPoint(31, 92.6631, 0.03733),
    LmsPoint(32, 93.3753, 0.03761),
    LmsPoint(33, 94.0711, 0.03787),
    LmsPoint(34, 94.7532, 0.03812),
    LmsPoint(35, 95.4236, 0.03836),
    LmsPoint(36, 96.0835, 0.03858),
    LmsPoint(37, 96.7337, 0.03879),
    LmsPoint(38, 97.3749, 0.03900),
    LmsPoint(39, 98.0073, 0.03919),
    LmsPoint(40, 98.6310, 0.03937),
    LmsPoint(41, 99.2459, 0.03954),
    LmsPoint(42, 99.8515, 0.03971),
    LmsPoint(43, 100.4485, 0.03986),
    LmsPoint(44, 101.0374, 0.04002),
    LmsPoint(45, 101.6186, 0.04016),
    LmsPoint(46, 102.1933, 0.04031),
    LmsPoint(47, 102.7625, 0.04045),
    LmsPoint(48, 103.3273, 0.04059),
    LmsPoint(49, 103.8886, 0.04073),
    LmsPoint(50, 104.4473, 0.04086),
    LmsPoint(51, 105.0041, 0.04100),
    LmsPoint(52, 105.5596, 0.04113),
    LmsPoint(53, 106.1138, 0.04126),
    LmsPoint(54, 106.6668, 0.04139),
    LmsPoint(55, 107.2188, 0.04152),
    LmsPoint(56, 107.7697, 0.04165),
    LmsPoint(57, 108.3198, 0.04177),
    LmsPoint(58, 108.8689, 0.04190),
    LmsPoint(59, 109.4170, 0.04202),
    LmsPoint(60, 109.9638, 0.04214),
  ];

  /// Standing height-for-age, girls, 24–60 months.
  static const List<LmsPoint> girlsHeight24to60 = [
    LmsPoint(24, 85.7153, 0.03764),
    LmsPoint(25, 86.5904, 0.03786),
    LmsPoint(26, 87.4462, 0.03808),
    LmsPoint(27, 88.2830, 0.03830),
    LmsPoint(28, 89.1004, 0.03851),
    LmsPoint(29, 89.8991, 0.03872),
    LmsPoint(30, 90.6797, 0.03893),
    LmsPoint(31, 91.4430, 0.03913),
    LmsPoint(32, 92.1906, 0.03933),
    LmsPoint(33, 92.9239, 0.03952),
    LmsPoint(34, 93.6444, 0.03971),
    LmsPoint(35, 94.3533, 0.03989),
    LmsPoint(36, 95.0515, 0.04006),
    LmsPoint(37, 95.7399, 0.04024),
    LmsPoint(38, 96.4187, 0.04041),
    LmsPoint(39, 97.0885, 0.04057),
    LmsPoint(40, 97.7493, 0.04073),
    LmsPoint(41, 98.4015, 0.04089),
    LmsPoint(42, 99.0448, 0.04105),
    LmsPoint(43, 99.6795, 0.04120),
    LmsPoint(44, 100.3058, 0.04135),
    LmsPoint(45, 100.9238, 0.04150),
    LmsPoint(46, 101.5337, 0.04164),
    LmsPoint(47, 102.1360, 0.04179),
    LmsPoint(48, 102.7312, 0.04193),
    LmsPoint(49, 103.3197, 0.04206),
    LmsPoint(50, 103.9021, 0.04220),
    LmsPoint(51, 104.4786, 0.04233),
    LmsPoint(52, 105.0494, 0.04246),
    LmsPoint(53, 105.6148, 0.04259),
    LmsPoint(54, 106.1748, 0.04272),
    LmsPoint(55, 106.7295, 0.04285),
    LmsPoint(56, 107.2788, 0.04298),
    LmsPoint(57, 107.8227, 0.04310),
    LmsPoint(58, 108.3613, 0.04322),
    LmsPoint(59, 108.8948, 0.04334),
    LmsPoint(60, 109.4233, 0.04347),
  ];
}
