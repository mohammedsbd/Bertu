import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../auth/presentation/auth_notifier.dart';
import '../../dashboard/data/hive_photo_repository.dart';
import '../data/local_profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => LocalProfileRepository(ref.watch(userStoreProvider)),
);

/// The user's body details and targets. Null until onboarding is finished.
final profileProvider = AsyncNotifierProvider<ProfileNotifier, Profile?>(
  ProfileNotifier.new,
);

class ProfileNotifier extends AsyncNotifier<Profile?> {
  @override
  Future<Profile?> build() async {
    final repository = ref.watch(profileRepositoryProvider);
    final account = await ref.watch(authProvider.future);
    return account == null ? null : repository.load();
  }

  Future<void> save(Profile profile) async {
    await ref.read(profileRepositoryProvider).save(profile);
    state = AsyncData(profile);
  }

  Future<void> saveTargets(Targets targets) async {
    final profile = state.value;
    if (profile != null) await save(profile.copyWith(targets: targets));
  }

  /// Removes the account with everything it saved, photos included.
  Future<void> deleteAccount() async {
    await ref.read(photoRepositoryProvider).deleteAll();
    await ref.read(authProvider.notifier).deleteAccount();
  }
}

/// Daily and weekly targets, with a default while the profile loads.
final targetsProvider = Provider<Targets>(
  (ref) =>
      ref.watch(profileProvider).value?.targets ??
      Targets.suggestedFor(FitnessGoal.stayActive),
);
