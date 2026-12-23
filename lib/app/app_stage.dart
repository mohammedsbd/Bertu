import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/presentation/auth_notifier.dart';
import '../features/profile/presentation/profile_notifier.dart';

/// Where the user is on the way into the app. The router follows this.
enum AppStage {
  /// The splash screen is checking for a signed-in account.
  starting,
  failed,
  signedOut,

  /// Signed in, but the profile is not filled in yet.
  onboarding,
  ready,

  /// An account is loading after sign-in. Stay on the current screen.
  switching,
}

/// Keeps the splash on screen long enough to not flicker.
final splashTimeProvider = Provider((ref) => const Duration(milliseconds: 800));

/// Runs once when the app opens.
final startupProvider = FutureProvider<void>((ref) async {
  await Future.wait([
    ref.read(profileProvider.future),
    Future<void>.delayed(ref.read(splashTimeProvider)),
  ]);
}, retry: (_, _) => null);

final appStageProvider = Provider<AppStage>((ref) {
  final startup = ref.watch(startupProvider);
  final account = ref.watch(authProvider);
  final profile = ref.watch(profileProvider);

  if (startup.isLoading) return AppStage.starting;
  if (startup.hasError) return AppStage.failed;
  if (account.isLoading || profile.isLoading) return AppStage.switching;
  if (account.value == null) return AppStage.signedOut;
  return profile.value == null ? AppStage.onboarding : AppStage.ready;
});
