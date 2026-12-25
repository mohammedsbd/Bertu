import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';
import '../../../core/clock.dart';
import 'dashboard_providers.dart';

/// The seven days of this week. Tap a past day to look back at it.
class WeekStrip extends ConsumerWidget {
  const WeekStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final selected = ref.watch(selectedDayProvider);
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: _Day(
              date: today.weekStart.addDays(i),
              isSelected: today.weekStart.addDays(i) == selected,
              isFuture: today.weekStart.addDays(i).isAfter(today),
              onTap: () => ref
                  .read(selectedDayProvider.notifier)
                  .select(today.weekStart.addDays(i)),
            ),
          ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.date,
    required this.isSelected,
    required this.isFuture,
    required this.onTap,
  });

  final DateTime date;
  final bool isSelected;
  final bool isFuture;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = isSelected
        ? colors.onPrimaryContainer
        : isFuture
        ? colors.outline
        : colors.onSurface;

    return Semantics(
      button: !isFuture,
      selected: isSelected,
      label: DateFormat('EEEE d MMMM').format(date),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.m),
        onTap: isFuture ? null : onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
          decoration: BoxDecoration(
            color: isSelected ? colors.primaryContainer : null,
            borderRadius: BorderRadius.circular(AppRadius.m),
          ),
          child: Column(
            children: [
              Text(
                DateFormat.E().format(date).substring(0, 1),
                style: text.bodySmall?.copyWith(color: color),
              ),
              Text(
                '${date.day}',
                style: text.titleMedium?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
