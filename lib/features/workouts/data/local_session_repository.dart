import 'package:stride_domain/stride_domain.dart';

import '../../../core/storage/user_store.dart';

class LocalSessionRepository implements SessionRepository {
  const LocalSessionRepository(this._store);

  final UserStore _store;

  @override
  Future<List<WorkoutSession>> all() async => [
    for (final json in _store.readAll('sessions'))
      WorkoutSession.fromJson(json),
  ];

  @override
  Future<void> save(WorkoutSession session) =>
      _store.write('sessions/${session.id}', session.toJson());

  @override
  Future<void> delete(String id) => _store.delete('sessions/$id');
}
