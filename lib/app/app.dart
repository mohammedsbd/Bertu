import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/profile/presentation/preferences_notifier.dart';
import '../features/profile/presentation/reminder_sync.dart';
import 'router.dart';
import 'theme.dart';

class StrideApp extends ConsumerWidget {
  const StrideApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(reminderSyncProvider);
    return MaterialApp.router(
      title: 'Stride',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ref.watch(preferencesProvider.select((p) => p.themeMode)),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
