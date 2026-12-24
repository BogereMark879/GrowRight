import 'package:intl/intl.dart';

/// "2026-10-15" or "2026-10-15 14:03:00" → "15 Oct 2026".
String formatDate(String value) {
  final parsed = DateTime.tryParse(value);
  return parsed == null ? value : DateFormat('d MMM yyyy').format(parsed);
}

String isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

String formatAgeMonths(double months) {
  if (months < 1) return 'under 1 month';
  final whole = months.floor();
  return whole == 1 ? '1 month' : '$whole months';
}
