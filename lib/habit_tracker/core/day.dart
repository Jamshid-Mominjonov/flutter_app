DateTime dayOnly(DateTime value) => DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

String dayKey(DateTime day) {
  final d = dayOnly(day);
  final month = d.month.toString().padLeft(2, '0');
  final date = d.day.toString().padLeft(2, '0');
  return '${d.year}-$month-$date';
}

DateTime parseDayKey(String key) => dayOnly(DateTime.parse(key));
