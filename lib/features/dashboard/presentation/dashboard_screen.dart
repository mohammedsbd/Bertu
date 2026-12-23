import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../../core/clock.dart';
import '../../../core/widgets/async_view.dart';
import '../../auth/presentation/auth_notifier.dart';
import '../../workouts/presentation/workout_providers.dart';
import 'dashboard_cards.dart';
import 'day_entry_card.dart';
import 'day_log_notifier.dart';
import 'week_strip.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(authProvider).value?.name ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(_greeting(ref.watch(clockProvider)().hour, name)),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.go('/profile'),
          ),
          const SizedBox(width: AppSpacing.s),
        ],
      ),
      body: AsyncView(
        value: ref.watch(dayLogsProvider),
        onRetry: () => ref.invalidate(dayLogsProvider),
        builder: (_) => AsyncView(
          value: ref.watch(sessionsProvider),
          onRetry: () => ref.invalidate(sessionsProvider),
          builder: (_) => const _Cards(),
        ),
      ),
    );
  }

  String _greeting(int hour, String name) {
    final words = switch (hour) {
      < 12 => 'Good morning',
      < 18 => 'Good afternoon',
      _ => 'Good evening',
    };
    final firstName = name.split(' ').first;
    return firstName.isEmpty ? words : '$words, $firstName';
  }
}

class _Cards extends StatelessWidget {
  const _Cards();

  static const _today = [
    WeekStrip(),
    RingsCard(),
    MetricCards(),
    NextWorkoutCard(),
  ];
  static const _more = [WaterCard(), DayEntryCard(), WeekCard()];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= Breakpoints.expanded;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWide ? 1080 : Breakpoints.medium,
              ),
              child: isWide
                  ? const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.l,
                      children: [
                        Expanded(child: _CardColumn(_today)),
                        Expanded(child: _CardColumn(_more)),
                      ],
                    )
                  : const _CardColumn([..._today, ..._more]),
            ),
          ),
        );
      },
    );
  }
}

class _CardColumn extends StatelessWidget {
  const _CardColumn(this.cards);

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.m,
    children: cards,
  );
}
