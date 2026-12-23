import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'key_value_store.dart';

/// Saves data on the phone with Hive.
class HiveStore implements KeyValueStore {
  const HiveStore(this._box);

  static Future<HiveStore> open() async =>
      HiveStore(await Hive.openBox<String>('stride'));

  final Box<String> _box;

  @override
  Iterable<String> get keys => _box.keys.cast<String>();

  @override
  String? read(String key) => _box.get(key);

  @override
  Future<void> write(String key, String value) => _box.put(key, value);

  @override
  Future<void> delete(String key) => _box.delete(key);
}
