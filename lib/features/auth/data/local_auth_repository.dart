import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../core/storage/key_value_store.dart';
import '../../../core/storage/user_store.dart';

/// Accounts that live only on this phone.
///
/// This stands in for the NestJS server. Passwords are salted and hashed, never
/// saved as text, but real protection comes when the server checks them.
class LocalAuthRepository implements AuthRepository {
  const LocalAuthRepository(this._store);

  static const _currentKey = 'auth/current';
  static const _guest = Account(id: 'guest', name: '');

  final KeyValueStore _store;

  @override
  Future<Account?> currentAccount() async {
    final id = _store.read(_currentKey);
    if (id == null) return null;
    final saved = _readAccount(id);
    return saved == null ? null : Account.fromJson(saved);
  }

  @override
  Future<Result<Account>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final id = _idFor(email);
    if (_readAccount(id) != null) {
      return const Err('This email already has an account. Log in instead.');
    }
    final account = Account(
      id: id,
      name: name.trim(),
      email: email.trim().toLowerCase(),
    );
    final salt = _newSalt();
    await _writeAccount(id, {
      ...account.toJson(),
      'salt': salt,
      'passwordHash': _hash(password, salt),
    });
    await _store.write(_currentKey, id);
    return Ok(account);
  }

  @override
  Future<Result<Account>> logIn({
    required String email,
    required String password,
  }) async {
    final id = _idFor(email);
    final saved = _readAccount(id);
    if (saved == null ||
        saved['passwordHash'] != _hash(password, saved['salt'] as String)) {
      return const Err('The email or password is not right. Try again.');
    }
    await _store.write(_currentKey, id);
    return Ok(Account.fromJson(saved));
  }

  @override
  Future<Account> continueAsGuest() async {
    if (_readAccount(_guest.id) == null) {
      await _writeAccount(_guest.id, _guest.toJson());
    }
    await _store.write(_currentKey, _guest.id);
    return Account.fromJson(_readAccount(_guest.id)!);
  }

  @override
  Future<void> rename(String name) async {
    final id = _store.read(_currentKey);
    if (id == null) return;
    await _writeAccount(id, {...?_readAccount(id), 'name': name.trim()});
  }

  @override
  Future<void> logOut() => _store.delete(_currentKey);

  @override
  Future<void> deleteAccount() async {
    final id = _store.read(_currentKey);
    if (id == null) return;
    await UserStore(_store, id).clear();
    await _store.delete('auth/account/$id');
    await _store.delete(_currentKey);
  }

  Json? _readAccount(String id) => switch (_store.read('auth/account/$id')) {
    final text? => jsonDecode(text) as Json,
    null => null,
  };

  Future<void> _writeAccount(String id, Json json) =>
      _store.write('auth/account/$id', jsonEncode(json));

  /// The same email always gives the same id, whatever its capital letters.
  String _idFor(String email) => sha256
      .convert(utf8.encode(email.trim().toLowerCase()))
      .toString()
      .substring(0, 16);

  String _newSalt() {
    final random = Random.secure();
    return base64Encode([for (var i = 0; i < 16; i++) random.nextInt(256)]);
  }

  String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt$password')).toString();
}
