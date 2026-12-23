import 'package:flutter_test/flutter_test.dart';
import 'package:stride/core/storage/user_store.dart';
import 'package:stride/features/auth/data/local_auth_repository.dart';
import 'package:stride_domain/stride_domain.dart';

import 'helpers.dart';

void main() {
  late MemoryStore store;
  late LocalAuthRepository auth;

  setUp(() {
    store = MemoryStore();
    auth = LocalAuthRepository(store);
  });

  Future<Result<Account>> signUp() => auth.signUp(
    name: 'Selam Tesfaye',
    email: 'Selam@Example.com',
    password: 'test-password',
  );

  test('signs up, logs out and logs in again', () async {
    expect(await signUp(), isA<Ok<Account>>());
    await auth.logOut();
    expect(await auth.currentAccount(), isNull);

    final result = await auth.logIn(
      email: ' selam@example.com ',
      password: 'test-password',
    );
    expect(result, isA<Ok<Account>>());
    expect((await auth.currentAccount())?.name, 'Selam Tesfaye');
  });

  test('refuses a wrong password and a used email', () async {
    await signUp();
    expect(await signUp(), isA<Err<Account>>());
    expect(
      await auth.logIn(email: 'selam@example.com', password: 'wrong'),
      isA<Err<Account>>(),
    );
  });

  test('never stores the password itself', () async {
    await signUp();
    expect(store.values.values.join(), isNot(contains('test-password')));
  });

  test('deleting an account removes only its own data', () async {
    await signUp();
    final id = (await auth.currentAccount())!.id;
    await UserStore(store, id).write('profile', {'a': 1});
    await UserStore(store, 'someone-else').write('profile', {'b': 2});

    await auth.deleteAccount();

    expect(store.keys, ['user/someone-else/profile']);
  });
}
