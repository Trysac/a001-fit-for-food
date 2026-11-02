/// Returns a `yyyy-MM-dd` key for the calendar day of [date].
String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Parses a key produced by [dateKey] into a local midnight [DateTime].
DateTime parseDateKey(String key) {
  final parts = key.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

/// Local midnight of the day of [date].
DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);
