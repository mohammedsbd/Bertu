import 'package:material_ui/material_ui.dart';

import '../../app/spacing.dart';

/// One number with a label under it.
class StatCard extends StatelessWidget {
  const StatCard({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shrinks long numbers instead of cutting them off.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: text.titleLarge),
            ),
            Text(
              label,
              style: text.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Stat cards side by side, all the same width.
class StatRow extends StatelessWidget {
  const StatRow({required this.children, super.key});

  final List<StatCard> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s,
      children: [for (final child in children) Expanded(child: child)],
    );
  }
}
