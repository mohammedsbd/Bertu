extension DateOnly on DateTime {
  /// Midnight at the start of this day, so two moments on one day are equal.
  DateTime get dateOnly => DateTime(year, month, day);

  /// Moves by calendar days. Safe when the clocks change, unlike [add].
  DateTime addDays(int days) => DateTime(year, month, day + days);

  /// The Monday of this week.
  DateTime get weekStart => addDays(1 - weekday);

  /// A stable key such as `2026-12-23`.
  String get dayKey => [
    year.toString().padLeft(4, '0'),
    month.toString().padLeft(2, '0'),
    day.toString().padLeft(2, '0'),
  ].join('-');
}
