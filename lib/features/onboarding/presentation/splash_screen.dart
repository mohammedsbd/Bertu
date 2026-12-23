import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_stage.dart';
import '../../../app/spacing.dart';
import '../../profile/presentation/profile_notifier.dart';

/// Shown while the app checks who is signed in.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final failed = ref.watch(appStageProvider) == AppStage.failed;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.l,
          children: [
            Image.asset('assets/logo.png', width: 96, height: 96),
            Text('Stride', style: Theme.of(context).textTheme.headlineSmall),
            if (failed) ...[
              const Text('We could not open your data.'),
              FilledButton(
                onPressed: () {
                  ref.invalidate(profileProvider);
                  ref.invalidate(startupProvider);
                },
                child: const Text('Try again'),
              ),
            ] else
              SizedBox(
                width: 160,
                child: LinearProgressIndicator(
                  borderRadius: BorderRadius.circular(2),
                  backgroundColor: colors.surfaceContainerHighest,
                  semanticsLabel: 'Loading',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
