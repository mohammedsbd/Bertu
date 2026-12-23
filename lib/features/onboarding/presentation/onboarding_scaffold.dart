import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../../core/widgets/centered_page.dart';

/// The frame shared by the three setup steps: progress on top, one button
/// at the bottom where the thumb is.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    required this.title,
    required this.step,
    required this.child,
    required this.buttonLabel,
    required this.onNext,
    super.key,
  });

  static const _stepCount = 3;

  final String title;
  final int step;
  final Widget child;
  final String buttonLabel;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(AppSpacing.s),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
            child: LinearProgressIndicator(
              value: step / _stepCount,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              semanticsLabel: 'Step $step of $_stepCount',
            ),
          ),
        ),
      ),
      body: CenteredPage(child: child),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onNext,
                  child: Text(buttonLabel),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
