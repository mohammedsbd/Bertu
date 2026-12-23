import 'dart:typed_data';

import 'account.dart';
import 'day_log.dart';
import 'profile.dart';
import 'result.dart';
import 'workout.dart';
import 'workout_session.dart';

// Screens only know these interfaces. Today the data is on the phone. When the
// NestJS server is ready, new classes implement the same interfaces.

abstract interface class AuthRepository {
  /// The signed-in account, or null.
  Future<Account?> currentAccount();

  Future<Result<Account>> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<Result<Account>> logIn({
    required String email,
    required String password,
  });

  Future<Account> continueAsGuest();

  Future<void> rename(String name);

  Future<void> logOut();

  /// Removes the signed-in account and everything it recorded.
  Future<void> deleteAccount();
}

abstract interface class ProfileRepository {
  /// Null until onboarding is finished.
  Future<Profile?> load();
  Future<void> save(Profile profile);
}

abstract interface class WorkoutRepository {
  Future<List<Workout>> all();
}

abstract interface class SessionRepository {
  Future<List<WorkoutSession>> all();
  Future<void> save(WorkoutSession session);
  Future<void> delete(String id);
}

abstract interface class DayLogRepository {
  Future<List<DayLog>> all();
  Future<void> save(DayLog log);
}

abstract interface class PhotoRepository {
  /// Stores a photo and returns its id.
  Future<String> save(Uint8List bytes);
  Future<Uint8List?> load(String id);
  Future<void> delete(String id);

  /// Removes every photo of the signed-in account.
  Future<void> deleteAll();
}
