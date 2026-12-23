import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';
import '../../../core/clock.dart';
import '../../../core/formatting.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/stat_card.dart';
import '../../workouts/presentation/workout_providers.dart';
import 'minutes_chart.dart';
import 'session_sheet.dart';
import 'stats_providers.dart';
import 'weight_chart.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: AsyncView(
        value: ref.watch(sessionsProvider),
        onRetry: () => ref.invalidate(sessionsProvider),
        builder: (sessions) => sessions.isEmpty
            ? MessageView(
                title: 'No workouts yet',
                body: 'Your trends show here after your first workout.',
                actionLabel: 'Find a workout',
                onAction: () => context.go('/workouts'),
              )
            : _Stats(sessions),
      ),
    );
  }
}

class _Stats extends ConsumerWidget {
  const _Stats(this.sessions);

  final List<WorkoutSession> sessions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final overview = [
      const _RangePicker(),
      const _ActiveMinutesCard(),
      const _Totals(),
      const _MilestoneCard(),
      const _WeightCard(),
    ];

    // Two panes on wide screens: numbers on the left, history on the right.
    if (width >= Breakpoints.expanded) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.m),
              children: overview,
            ),
          ),
          Expanded(child: CustomScrollView(slivers: [_HistoryList(sessions)])),
        ],
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.m,
                AppSpacing.m,
                AppSpacing.m,
                0,
              ),
              sliver: SliverList.list(children: overview),
            ),
            _HistoryList(sessions),
          ],
        ),
      ),
    );
  }
}

class _RangePicker extends ConsumerWidget {
  const _RangePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(statsRangeProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Wrap(
        spacing: AppSpacing.s,
        children: [
          for (final range in StatsRange.values)
            ChoiceChip(
              label: Text(switch (range) {
                StatsRange.week => 'Week',
                StatsRange.month => 'Month',
                StatsRange.year => 'Year',
              }),
              selected: range == selected,
              onSelected: (_) =>
                  ref.read(statsRangeProvider.notifier).choose(range),
            ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.value,
    required this.chart,
  });

  final String title;
  final String value;
  final Widget chart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.bodySmall),
              Text(value, style: text.titleLarge),
              const SizedBox(height: AppSpacing.m),
              SizedBox(height: 180, child: chart),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveMinutesCard extends ConsumerWidget {
  const _ActiveMinutesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:trend, :totals) = ref.watch(statsSummaryProvider);
    final range = ref.watch(statsRangeProvider);
    return _ChartCard(
      title: range == StatsRange.year
          ? 'Active minutes each month'
          : 'Active minutes each day',
      value: '${totals.minutes.grouped} min',
      chart: MinutesChart(trend: trend, range: range),
    );
  }
}

class _WeightCard extends ConsumerWidget {
  const _WeightCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weights = ref.watch(weightTrendProvider);
    // One value is not a trend.
    if (weights.length < 2) return const SizedBox.shrink();
    return _ChartCard(
      title: 'Weight',
      value: weights.last.kg.kg,
      chart: WeightChart(weights),
    );
  }
}

class _Totals extends ConsumerWidget {
  const _Totals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = ref.watch(statsSummaryProvider).totals;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: StatRow(
        children: [
          StatCard(label: 'Workouts', value: totals.workouts.grouped),
          StatCard(label: 'Calories', value: totals.calories.grouped),
          StatCard(label: 'Distance', value: totals.distanceMeters.km),
        ],
      ),
    );
  }
}

/// Progress to the next milestone, or the way to a new celebration.
class _MilestoneCard extends ConsumerWidget {
  const _MilestoneCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newMilestone = ref.watch(newMilestoneProvider);
    final (reached: _, :next, :fraction) = ref.watch(milestoneProvider);
    final total = ref.watch(historyProvider).sessions.length;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: newMilestone != null
          ? Card(
              color: colors.primaryContainer,
              child: ListTile(
                textColor: colors.onPrimaryContainer,
                iconColor: colors.onPrimaryContainer,
                leading: const Icon(Icons.emoji_events_outlined),
                title: Text('You reached ${newMilestone.counted('workout')}'),
                subtitle: const Text('See your milestone'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/milestone'),
              ),
            )
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s,
                  children: [
                    Text('Next milestone', style: text.bodySmall),
                    Text(
                      next == null
                          ? 'You reached them all'
                          : '$total of ${next.counted('workout')}',
                      style: text.titleMedium,
                    ),
                    LinearProgressIndicator(
                      value: fraction,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                      semanticsLabel: 'Progress to the next milestone',
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _HistoryList extends ConsumerWidget {
  const _HistoryList(this.sessions);

  final List<WorkoutSession> sessions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        0,
        AppSpacing.m,
        AppSpacing.m,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
              child: Text(
                'History',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          SliverList.separated(
            itemCount: sessions.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
            itemBuilder: (context, index) {
              final session = sessions[index];
              return Card(
                key: ValueKey(session.id),
                child: ListTile(
                  title: Text(session.workoutName),
                  subtitle: Text(
                    '${session.startedAt.relativeTo(today)} · '
                    '${session.duration.clock} · ${session.calories} kcal',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => unawaited(showSession(context, ref, session)),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
