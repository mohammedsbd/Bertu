import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_notifier.dart';
import '../data/preferences_store.dart';

final preferencesProvider = NotifierProvider<PreferencesNotifier, Preferences>(
  PreferencesNotifier.new,
);

class PreferencesNotifier extends Notifier<Preferences> {
  @override
  Preferences build() => PreferencesStore(ref.watch(userStoreProvider)).load();

  void change(Preferences Function(Preferences current) edit) {
    state = edit(state);
    unawaited(PreferencesStore(ref.read(userStoreProvider)).save(state));
  }
}
