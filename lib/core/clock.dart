import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_domain/stride_domain.dart';

/// The current time. Tests replace it to control the clock.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Today's date. Changes by itself at midnight.
final todayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(clockProvider)();
  final midnight = now.addDays(1);
  final timer = Timer(midnight.difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return now.dateOnly;
});
