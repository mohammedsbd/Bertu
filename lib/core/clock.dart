import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current time. Tests replace it to choose the time themselves.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
