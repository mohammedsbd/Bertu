import 'dates.dart';

/// Everything the user recorded on one day, apart from workouts.
class DayLog {
  DayLog({
    required DateTime day,
    this.steps = 0,
    this.waterGlasses = 0,
    this.weightKg,
    this.note = '',
    this.photoIds = const [],
  }) : day = day.dateOnly;

  factory DayLog.fromJson(Map<String, dynamic> json) => DayLog(
    day: DateTime.parse(json['day'] as String),
    steps: json['steps'] as int,
    waterGlasses: json['waterGlasses'] as int,
    weightKg: (json['weightKg'] as num?)?.toDouble(),
    note: json['note'] as String,
    photoIds: (json['photoIds'] as List).cast<String>(),
  );

  final DateTime day;
  final int steps;
  final int waterGlasses;
  final double? weightKg;
  final String note;
  final List<String> photoIds;

  DayLog copyWith({
    int? steps,
    int? waterGlasses,
    double? weightKg,
    String? note,
    List<String>? photoIds,
  }) => DayLog(
    day: day,
    steps: steps ?? this.steps,
    waterGlasses: waterGlasses ?? this.waterGlasses,
    weightKg: weightKg ?? this.weightKg,
    note: note ?? this.note,
    photoIds: photoIds ?? this.photoIds,
  );

  Map<String, dynamic> toJson() => {
    'day': day.dayKey,
    'steps': steps,
    'waterGlasses': waterGlasses,
    'weightKg': weightKg,
    'note': note,
    'photoIds': photoIds,
  };
}
