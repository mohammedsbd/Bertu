import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../../core/clock.dart';
import '../../../core/formatting.dart';
import '../../dashboard/data/hive_photo_repository.dart';
import '../../dashboard/presentation/day_log_notifier.dart';
import '../../profile/presentation/profile_notifier.dart';
import 'entry_dialog.dart';

enum _QuickAction {
  camera(Icons.photo_camera_outlined, 'Take photo'),
  gallery(Icons.photo_library_outlined, 'Add photo'),
  water(Icons.water_drop_outlined, 'Water'),
  weight(Icons.monitor_weight_outlined, 'Weight'),
  steps(Icons.directions_walk, 'Steps'),
  note(Icons.edit_note, 'Note');

  const _QuickAction(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// Opens the sheet behind the + button, then adds the choice to today.
Future<void> showQuickAdd(BuildContext context, WidgetRef ref) async {
  final action = await showModalBottomSheet<_QuickAction>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _QuickAddSheet(),
  );
  if (action == null || !context.mounted) return;
  final today = ref.read(todayProvider);

  switch (action) {
    case _QuickAction.camera:
      await _addPhoto(context, ref, ImageSource.camera);
    case _QuickAction.gallery:
      await _addPhoto(context, ref, ImageSource.gallery);
    case _QuickAction.water:
      final logs = ref.read(dayLogsProvider.notifier);
      await logs.addWater(today, 1);
      if (!context.mounted) return;
      _say(
        context,
        'Added a glass of water',
        onUndo: () => logs.addWater(today, -1),
      );
    case _QuickAction.weight:
      await _addWeight(context, ref);
    case _QuickAction.steps:
      final steps = await askNumber(
        context,
        title: 'Add steps',
        unit: 'steps',
        min: 1,
        max: 100000,
      );
      if (steps == null) return;
      final logs = ref.read(dayLogsProvider.notifier);
      await logs.addSteps(today, steps.round());
      if (!context.mounted) return;
      _say(context, 'Added ${steps.round().grouped} steps');
    case _QuickAction.note:
      final note = await askText(
        context,
        title: 'Note for today',
        initial: ref.read(dayLogProvider(today)).note,
      );
      if (note == null) return;
      await ref
          .read(dayLogsProvider.notifier)
          .change(today, (log) => log.copyWith(note: note));
      if (context.mounted) _say(context, 'Note saved');
  }
}

Future<void> _addWeight(BuildContext context, WidgetRef ref) async {
  final weight = await askNumber(
    context,
    title: 'Weight today',
    unit: 'kg',
    min: 30,
    max: 300,
    decimal: true,
  );
  if (weight == null) return;
  await ref
      .read(dayLogsProvider.notifier)
      .change(ref.read(todayProvider), (log) => log.copyWith(weightKg: weight));
  // Calories depend on weight, so keep the profile up to date too.
  final profile = ref.read(profileProvider).value;
  if (profile != null) {
    await ref
        .read(profileProvider.notifier)
        .save(profile.copyWith(weightKg: weight));
  }
  if (context.mounted) _say(context, 'Saved ${weight.kg}');
}

Future<void> _addPhoto(
  BuildContext context,
  WidgetRef ref,
  ImageSource source,
) async {
  final XFile? file;
  try {
    // Smaller photos save space and still look sharp on a phone.
    file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 80,
    );
  } on PlatformException {
    if (!context.mounted) return;
    _say(context, 'Allow the camera in Profile, Connected devices.');
    return;
  }
  if (file == null) return;

  final id = await ref
      .read(photoRepositoryProvider)
      .save(await file.readAsBytes());
  await ref
      .read(dayLogsProvider.notifier)
      .change(
        ref.read(todayProvider),
        (log) => log.copyWith(photoIds: [...log.photoIds, id]),
      );
  if (context.mounted) _say(context, 'Photo added to today');
}

void _say(BuildContext context, String message, {VoidCallback? onUndo}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        action: onUndo == null
            ? null
            : SnackBarAction(label: 'Undo', onPressed: onUndo),
      ),
    );
}

class _QuickAddSheet extends StatelessWidget {
  const _QuickAddSheet();

  @override
  Widget build(BuildContext context) {
    const actions = _QuickAction.values;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        0,
        AppSpacing.m,
        AppSpacing.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Add to today',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          for (final row in [actions.take(3), actions.skip(3)])
            Row(
              spacing: AppSpacing.s,
              children: [
                for (final action in row) Expanded(child: _Tile(action)),
              ],
            ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.action);

  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerHighest,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(action),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
          child: Column(
            spacing: AppSpacing.s,
            children: [
              Icon(action.icon, size: 28),
              Text(
                action.label,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
