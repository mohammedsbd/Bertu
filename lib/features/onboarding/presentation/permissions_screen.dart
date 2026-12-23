import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../../core/permissions/permission_list.dart';
import 'onboarding_notifier.dart';
import 'onboarding_scaffold.dart';

class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OnboardingScaffold(
      title: 'Permissions',
      step: 3,
      buttonLabel: 'Finish',
      onNext: ref.read(onboardingProvider.notifier).finish,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: [
          Text('Turn on what you want to use. Stride works without them too.'),
          PermissionList(),
        ],
      ),
    );
  }
}
