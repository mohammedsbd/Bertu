import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../profile/presentation/body_details_form.dart';
import 'onboarding_notifier.dart';
import 'onboarding_scaffold.dart';

class AboutYouScreen extends ConsumerStatefulWidget {
  const AboutYouScreen({super.key});

  @override
  ConsumerState<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends ConsumerState<AboutYouScreen> {
  final _form = GlobalKey<BodyDetailsFormState>();

  void _next() {
    final body = _form.currentState!.submit();
    if (body == null) return;
    ref.read(onboardingProvider.notifier).setBody(body);
    context.push('/onboarding/goal');
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      title: 'About you',
      step: 1,
      buttonLabel: 'Continue',
      onNext: _next,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: [
          const Text('We use this to estimate the calories you burn.'),
          BodyDetailsForm(
            key: _form,
            initial: ref.read(onboardingProvider).body,
          ),
        ],
      ),
    );
  }
}
