import 'dart:convert';

import 'key_value_store.dart';

typedef Json = Map<String, dynamic>;

/// JSON storage for one account, so two people can share a phone without
/// seeing each other's data.
class UserStore {
  const UserStore(this._store, this.accountId);

  final KeyValueStore _store;
  final String accountId;

  String get _prefix => 'user/$accountId/';

  Json? read(String key) => switch (_store.read('$_prefix$key')) {
    final text? => jsonDecode(text) as Json,
    null => null,
  };

  /// Every value saved under `folder/`.
  List<Json> readAll(String folder) => [
    for (final key in _store.keys.toList())
      if (key.startsWith('$_prefix$folder/'))
        jsonDecode(_store.read(key)!) as Json,
  ];

  Future<void> write(String key, Json value) =>
      _store.write('$_prefix$key', jsonEncode(value));

  Future<void> delete(String key) => _store.delete('$_prefix$key');

  Future<void> clear() async {
    final mine = _store.keys.where((key) => key.startsWith(_prefix)).toList();
    for (final key in mine) {
      await _store.delete(key);
    }
  }
}
