import 'package:stride_domain/stride_domain.dart';

import '../../../core/storage/user_store.dart';

class LocalDayLogRepository implements DayLogRepository {
  const LocalDayLogRepository(this._store);

  final UserStore _store;

  @override
  Future<List<DayLog>> all() async => [
    for (final json in _store.readAll('days')) DayLog.fromJson(json),
  ];

  @override
  Future<void> save(DayLog log) =>
      _store.write('days/${log.day.dayKey}', log.toJson());
}
