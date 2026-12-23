/// A finished workout.
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    required this.startedAt,
    required this.duration,
    required this.calories,
    this.distanceMeters = 0,
    this.setsDone = 0,
    this.rating,
    this.note = '',
  });

  factory WorkoutSession.fromJson(Map<String, dynamic> json) => WorkoutSession(
    id: json['id'] as String,
    workoutId: json['workoutId'] as String,
    workoutName: json['workoutName'] as String,
    startedAt: DateTime.parse(json['startedAt'] as String).toLocal(),
    duration: Duration(seconds: json['durationSeconds'] as int),
    calories: json['calories'] as int,
    distanceMeters: json['distanceMeters'] as int,
    setsDone: json['setsDone'] as int,
    rating: json['rating'] as int?,
    note: json['note'] as String,
  );

  final String id;
  final String workoutId;

  /// Kept with the session, so history still reads well if a workout changes.
  final String workoutName;
  final DateTime startedAt;
  final Duration duration;
  final int calories;
  final int distanceMeters;
  final int setsDone;

  /// 1 (very easy) to 5 (very hard), or null if the user skipped it.
  final int? rating;
  final String note;

  WorkoutSession copyWith({int? rating, String? note}) => WorkoutSession(
    id: id,
    workoutId: workoutId,
    workoutName: workoutName,
    startedAt: startedAt,
    duration: duration,
    calories: calories,
    distanceMeters: distanceMeters,
    setsDone: setsDone,
    rating: rating ?? this.rating,
    note: note ?? this.note,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'workoutId': workoutId,
    'workoutName': workoutName,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'durationSeconds': duration.inSeconds,
    'calories': calories,
    'distanceMeters': distanceMeters,
    'setsDone': setsDone,
    'rating': rating,
    'note': note,
  };
}
