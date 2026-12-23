import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedometer/pedometer.dart';

/// The phone's running total of steps since it was switched on.
final stepSensorProvider = Provider<Stream<int> Function()>(
  (ref) =>
      () => Pedometer.stepCountStream.map((count) => count.steps),
);
