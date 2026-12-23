import 'package:material_ui/material_ui.dart';

import '../../app/spacing.dart';

/// Scrolling content that stays readable on wide screens.
class CenteredPage extends StatelessWidget {
  const CenteredPage({required this.child, this.maxWidth = 480, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}
