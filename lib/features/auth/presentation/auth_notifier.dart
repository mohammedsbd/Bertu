import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../core/storage/key_value_store.dart';
import '../../../core/storage/user_store.dart';
import '../data/local_auth_repository.dart';

/// Change this one line to move sign-in to the NestJS server.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => LocalAuthRepository(ref.watch(keyValueStoreProvider)),
);

/// The signed-in account, or null.
final authProvider = AsyncNotifierProvider<AuthNotifier, Account?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<Account?> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  Future<Account?> build() =>
      ref.watch(authRepositoryProvider).currentAccount();

  /// Returns a message to show when it fails, or null when it works.
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async => _finish(
    await _repository.signUp(name: name, email: email, password: password),
  );

  /// Returns a message to show when it fails, or null when it works.
  Future<String?> logIn({
    required String email,
    required String password,
  }) async =>
      _finish(await _repository.logIn(email: email, password: password));

  Future<void> continueAsGuest() async {
    state = AsyncData(await _repository.continueAsGuest());
  }

  Future<void> rename(String name) async {
    await _repository.rename(name);
    state = AsyncData(state.value?.copyWith(name: name.trim()));
  }

  Future<void> logOut() async {
    await _repository.logOut();
    state = const AsyncData(null);
  }

  Future<void> deleteAccount() async {
    await _repository.deleteAccount();
    state = const AsyncData(null);
  }

  String? _finish(Result<Account> result) {
    switch (result) {
      case Ok(:final value):
        state = AsyncData(value);
        return null;
      case Err(:final message):
        return message;
    }
  }
}

/// Storage for the signed-in account. Rebuilt when the account changes.
final userStoreProvider = Provider<UserStore>((ref) {
  final accountId = ref.watch(authProvider.select((a) => a.value?.id));
  return UserStore(ref.watch(keyValueStoreProvider), accountId ?? 'nobody');
});
