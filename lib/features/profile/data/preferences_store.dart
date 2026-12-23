import 'package:material_ui/material_ui.dart';

import '../../../core/storage/user_store.dart';

/// Choices about the app itself, kept on this phone only.
class Preferences {
  const Preferences({
    this.themeMode = ThemeMode.system,
    this.reminderOn = true,
    this.reminderTime = const TimeOfDay(hour: 18, minute: 0),
    this.celebratedMilestone = 0,
  });

  factory Preferences.fromJson(Json json) => Preferences(
    themeMode: ThemeMode.values.byName(json['themeMode'] as String),
    reminderOn: json['reminderOn'] as bool,
    reminderTime: TimeOfDay(
      hour: json['reminderHour'] as int,
      minute: json['reminderMinute'] as int,
    ),
    celebratedMilestone: json['celebratedMilestone'] as int,
  );

  final ThemeMode themeMode;

  /// Only has an effect once the user allows notifications.
  final bool reminderOn;
  final TimeOfDay reminderTime;

  /// The last milestone the user has already seen.
  final int celebratedMilestone;

  Preferences copyWith({
    ThemeMode? themeMode,
    bool? reminderOn,
    TimeOfDay? reminderTime,
    int? celebratedMilestone,
  }) => Preferences(
    themeMode: themeMode ?? this.themeMode,
    reminderOn: reminderOn ?? this.reminderOn,
    reminderTime: reminderTime ?? this.reminderTime,
    celebratedMilestone: celebratedMilestone ?? this.celebratedMilestone,
  );

  Json toJson() => {
    'themeMode': themeMode.name,
    'reminderOn': reminderOn,
    'reminderHour': reminderTime.hour,
    'reminderMinute': reminderTime.minute,
    'celebratedMilestone': celebratedMilestone,
  };
}

class PreferencesStore {
  const PreferencesStore(this._store);

  final UserStore _store;

  Preferences load() => switch (_store.read('preferences')) {
    final json? => Preferences.fromJson(json),
    null => const Preferences(),
  };

  Future<void> save(Preferences preferences) =>
      _store.write('preferences', preferences.toJson());
}
