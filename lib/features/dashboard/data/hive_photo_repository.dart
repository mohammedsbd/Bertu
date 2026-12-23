import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../auth/presentation/auth_notifier.dart';

/// Photos live in their own lazy box, so opening the app does not load them.
class HivePhotoRepository implements PhotoRepository {
  const HivePhotoRepository(this._accountId);

  final String _accountId;

  Future<LazyBox<Uint8List>> _box() => Hive.openLazyBox<Uint8List>('photos');

  String _key(String id) => '$_accountId/$id';

  @override
  Future<String> save(Uint8List bytes) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await (await _box()).put(_key(id), bytes);
    return id;
  }

  @override
  Future<Uint8List?> load(String id) async => (await _box()).get(_key(id));

  @override
  Future<void> delete(String id) async => (await _box()).delete(_key(id));

  @override
  Future<void> deleteAll() async {
    final box = await _box();
    final mine = box.keys.cast<String>().where(
      (key) => key.startsWith('$_accountId/'),
    );
    await box.deleteAll(mine.toList());
  }
}

final photoRepositoryProvider = Provider<PhotoRepository>(
  (ref) => HivePhotoRepository(ref.watch(userStoreProvider).accountId),
);

final photoProvider = FutureProvider.autoDispose.family<Uint8List?, String>(
  (ref, id) => ref.watch(photoRepositoryProvider).load(id),
);
