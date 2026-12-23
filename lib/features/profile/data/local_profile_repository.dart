import 'package:stride_domain/stride_domain.dart';

import '../../../core/storage/user_store.dart';

class LocalProfileRepository implements ProfileRepository {
  const LocalProfileRepository(this._store);

  final UserStore _store;

  @override
  Future<Profile?> load() async => switch (_store.read('profile')) {
    final json? => Profile.fromJson(json),
    null => null,
  };

  @override
  Future<void> save(Profile profile) =>
      _store.write('profile', profile.toJson());
}
