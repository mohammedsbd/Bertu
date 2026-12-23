import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../../core/permissions/device_permission.dart';
import '../../../core/widgets/centered_page.dart';
import 'preferences_notifier.dart';

class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasReminders = ref
        .watch(availablePermissionsProvider)
        .contains(DevicePermission.notifications);
    final preferences = ref.watch(preferencesProvider);
    final notifier = ref.read(preferencesProvider.notifier);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Preferences')),
      body: CenteredPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.m,
          children: [
            Text('Appearance', style: text.titleMedium),
            Wrap(
              spacing: AppSpacing.s,
              children: [
                for (final mode in ThemeMode.values)
                  ChoiceChip(
                    label: Text(switch (mode) {
                      ThemeMode.system => 'Same as phone',
                      ThemeMode.light => 'Light',
                      ThemeMode.dark => 'Dark',
                    }),
                    selected: mode == preferences.themeMode,
                    onSelected: (_) =>
                        notifier.change((p) => p.copyWith(themeMode: mode)),
                  ),
              ],
            ),
            if (hasReminders) ...[
              Text('Reminder', style: text.titleMedium),
              const _ReminderCard(),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReminderCard extends ConsumerWidget {
  const _ReminderCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider);
    final notifier = ref.read(preferencesProvider.notifier);
    final isAllowed =
        ref
            .watch(grantedPermissionsProvider)
            .value
            ?.contains(DevicePermission.notifications) ??
        false;

    if (!isAllowed) {
      return Card(
        child: ListTile(
          title: const Text('Notifications are off'),
          subtitle: const Text('Turn them on to get a daily reminder'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/profile/devices'),
        ),
      );
    }

    return Card(
      child: Column(
        children: [
          SwitchListTile.adaptive(
            title: const Text('Remind me every day'),
            value: preferences.reminderOn,
            onChanged: (on) =>
                notifier.change((p) => p.copyWith(reminderOn: on)),
          ),
          if (preferences.reminderOn)
            ListTile(
              title: const Text('Time'),
              trailing: Text(
                preferences.reminderTime.format(context),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: preferences.reminderTime,
                );
                if (time == null) return;
                notifier.change((p) => p.copyWith(reminderTime: time));
              },
            ),
        ],
      ),
    );
  }
}
