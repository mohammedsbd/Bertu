import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';
import '../../../core/formatting.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/centered_page.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/stat_card.dart';
import 'workout_providers.dart';

/// Results of a workout that just ended. It is already saved here; the user
/// can add how it felt.
class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({required this.sessionId, super.key});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/home');
      },
      child: Scaffold(
        body: AsyncView(
          value: ref.watch(sessionsProvider),
          onRetry: () => ref.invalidate(sessionsProvider),
          builder: (sessions) {
            final session = sessions
                .where((s) => s.id == sessionId)
                .firstOrNull;
            return session == null
                ? MessageView(
                    title: 'This workout was removed',
                    body: 'It is no longer in your history.',
                    actionLabel: 'Go to dashboard',
                    onAction: () => context.go('/home'),
                  )
                : _Summary(session);
          },
        ),
      ),
    );
  }
}

class _Summary extends ConsumerStatefulWidget {
  const _Summary(this.session);

  final WorkoutSession session;

  @override
  ConsumerState<_Summary> createState() => _SummaryState();
}

class _SummaryState extends ConsumerState<_Summary> {
  late final _note = TextEditingController(text: widget.session.note);
  late int? _rating = widget.session.rating;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref
        .read(sessionsProvider.notifier)
        .save(
          widget.session.copyWith(rating: _rating, note: _note.text.trim()),
        );
    if (mounted) context.go('/home');
  }

  Future<void> _delete() async {
    final sure = await confirm(
      context,
      title: 'Delete this workout?',
      body: 'It will be removed from your history.',
      confirmLabel: 'Delete',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!sure || !mounted) return;
    final sessions = ref.read(sessionsProvider.notifier);
    context.go('/home');
    await sessions.delete(widget.session.id);
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isOutdoor = (ref.watch(workoutsProvider).value ?? const []).any(
      (w) => w.id == session.workoutId && w is OutdoorWorkout,
    );

    return CenteredPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.l),
          CircleAvatar(
            radius: 40,
            backgroundColor: colors.primaryContainer,
            child: Icon(
              Icons.check,
              size: 40,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          Text(
            'Workout saved',
            style: text.headlineSmall,
            textAlign: TextAlign.center,
          ),
          Text(session.workoutName, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.l),
          StatRow(
            children: [
              StatCard(label: 'Time', value: session.duration.clock),
              StatCard(label: 'Calories', value: '${session.calories} kcal'),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          StatRow(
            children: isOutdoor
                ? [
                    StatCard(
                      label: 'Distance',
                      value: session.distanceMeters.km,
                    ),
                    StatCard(
                      label: 'Pace per km',
                      value: paceText(
                        session.duration,
                        session.distanceMeters.toDouble(),
                      ),
                    ),
                  ]
                : [
                    StatCard(label: 'Sets done', value: '${session.setsDone}'),
                    StatCard(label: 'Started', value: session.startedAt.time),
                  ],
          ),
          const SizedBox(height: AppSpacing.l),
          Text('How hard was it?', style: text.titleMedium),
          const SizedBox(height: AppSpacing.s),
          _RatingPicker(
            value: _rating,
            onChanged: (rating) => setState(() => _rating = rating),
          ),
          const SizedBox(height: AppSpacing.m),
          TextField(
            controller: _note,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'How did you feel?',
            ),
            textCapitalization: TextCapitalization.sentences,
            maxLines: null,
          ),
          const SizedBox(height: AppSpacing.l),
          FilledButton(onPressed: _save, child: const Text('Done')),
          TextButton(
            onPressed: () => unawaited(_delete()),
            child: const Text('Delete this workout'),
          ),
        ],
      ),
    );
  }
}

/// Five circles from very easy to very hard.
class _RatingPicker extends StatelessWidget {
  const _RatingPicker({required this.value, required this.onChanged});

  static const _labels = [
    'Very easy',
    'Easy',
    'Just right',
    'Hard',
    'Very hard',
  ];

  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (i, label) in _labels.indexed)
              ChoiceChip(
                label: Text('${i + 1}'),
                tooltip: label,
                selected: value == i + 1,
                onSelected: (_) => onChanged(i + 1),
              ),
          ],
        ),
        Text(switch (value) {
          final rating? => _labels[rating - 1],
          null => '1 is very easy, 5 is very hard',
        }, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
