import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';
import '../../../core/formatting.dart';
import '../data/hive_photo_repository.dart';
import 'dashboard_providers.dart';
import 'day_log_notifier.dart';

/// Weight, note and photos of the selected day. Hidden when there are none.
class DayEntryCard extends ConsumerWidget {
  const DayEntryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(daySummaryProvider).log;
    if (log.weightKg == null && log.note.isEmpty && log.photoIds.isEmpty) {
      return const SizedBox.shrink();
    }
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s,
          children: [
            Text('Your entry', style: text.bodySmall),
            if (log.weightKg case final weight?)
              Text('Weight: ${weight.kg}', style: text.titleMedium),
            if (log.note.isNotEmpty) Text(log.note),
            if (log.photoIds.isNotEmpty)
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: [
                  for (final id in log.photoIds) _Thumbnail(id: id, log: log),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends ConsumerWidget {
  const _Thumbnail({required this.id, required this.log});

  final String id;
  final DayLog log;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => _PhotoDialog(id: id),
    );
    if (remove != true) return;
    await ref
        .read(dayLogsProvider.notifier)
        .change(
          log.day,
          (log) => log.copyWith(
            photoIds: log.photoIds.where((other) => other != id).toList(),
          ),
        );
    await ref.read(photoRepositoryProvider).delete(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      button: true,
      label: 'Open photo',
      child: InkWell(
        onTap: () => unawaited(_open(context, ref)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.m),
          child: SizedBox.square(dimension: 88, child: _Photo(id: id)),
        ),
      ),
    );
  }
}

class _Photo extends ConsumerWidget {
  const _Photo({required this.id, this.fit = BoxFit.cover});

  final String id;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(photoProvider(id))) {
      AsyncData(value: final bytes?) => Image.memory(bytes, fit: fit),
      AsyncLoading() => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      _ => const Icon(Icons.broken_image_outlined),
    };
  }
}

class _PhotoDialog extends StatelessWidget {
  const _PhotoDialog({required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: const EdgeInsets.all(AppSpacing.m),
      content: _Photo(id: id, fit: BoxFit.contain),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: const Text('Delete photo'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
