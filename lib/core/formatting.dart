import 'package:intl/intl.dart';
import 'package:stride_domain/stride_domain.dart';

/// Turns stored values into words people read. Only used in widgets.
extension NumberText on int {
  /// 8000 → `8,000`
  String get grouped => NumberFormat.decimalPattern().format(this);

  /// 4120 metres → `4.12 km`
  String get km => '${(this / 1000).toStringAsFixed(2)} km';

  /// `1 workout`, `2 workouts`
  String counted(String noun) => '$grouped $noun${this == 1 ? '' : 's'}';
}

extension WeightText on double {
  /// 68.0 → `68 kg`, 68.5 → `68.5 kg`
  String get kg => '${NumberFormat('0.#').format(this)} kg';
}

extension DurationText on Duration {
  /// `05:09`, or `1:05:09` after an hour.
  String get clock {
    String two(int n) => n.toString().padLeft(2, '0');
    final minutes = two(inMinutes % 60);
    final seconds = two(inSeconds % 60);
    return inHours > 0 ? '$inHours:$minutes:$seconds' : '$minutes:$seconds';
  }
}

extension DateText on DateTime {
  /// `Today`, `Yesterday`, or `Mon, 21 Dec`
  String relativeTo(DateTime now) {
    if (dateOnly == now.dateOnly) return 'Today';
    if (dateOnly == now.addDays(-1)) return 'Yesterday';
    return DateFormat('EEE, d MMM').format(this);
  }

  String get time => DateFormat.Hm().format(this);
}

/// Minutes per kilometre, such as `6:12`. A dash until there is enough data.
String paceText(Duration time, double meters) {
  if (meters < 50) return '–';
  final perKm = Duration(seconds: (time.inSeconds * 1000 / meters).round());
  final seconds = (perKm.inSeconds % 60).toString().padLeft(2, '0');
  return '${perKm.inMinutes}:$seconds';
}
