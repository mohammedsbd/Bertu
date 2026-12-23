import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The smallest storage the app needs: text saved under a key.
abstract interface class KeyValueStore {
  Iterable<String> get keys;
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Set in `main()` after the database is open, and in tests.
final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => throw UnimplementedError('Override keyValueStoreProvider'),
);
