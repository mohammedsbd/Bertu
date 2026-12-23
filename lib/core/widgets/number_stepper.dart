import 'package:material_ui/material_ui.dart';

import '../../app/spacing.dart';

/// Minus and plus buttons around a value. Easier than typing on a phone.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.step,
    required this.min,
    required this.max,
    this.format,
    super.key,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final int step;
  final int min;
  final int max;
  final String Function(int value)? format;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: text.bodySmall),
                  Text(
                    format?.call(value) ?? '$value',
                    style: text.titleMedium,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Less: $label',
              icon: const Icon(Icons.remove),
              onPressed: value <= min
                  ? null
                  : () => onChanged((value - step).clamp(min, max)),
            ),
            IconButton(
              tooltip: 'More: $label',
              icon: const Icon(Icons.add),
              onPressed: value >= max
                  ? null
                  : () => onChanged((value + step).clamp(min, max)),
            ),
          ],
        ),
      ),
    );
  }
}
