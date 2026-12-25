import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../../core/clock.dart';
import '../../../core/formatting.dart';
import '../../../core/widgets/centered_page.dart';
import '../../../core/widgets/stat_card.dart';
import '../../auth/presentation/auth_notifier.dart';
import '../../workouts/presentation/workout_providers.dart';
import 'profile_notifier.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _pages = [
    (icon: Icons.person_outline, label: 'Personal info', path: 'info'),
    (icon: Icons.flag_outlined, label: 'Goals', path: 'goals'),
    (icon: Icons.sensors, label: 'Connected devices', path: 'devices'),
    (icon: Icons.tune, label: 'Preferences', path: 'preferences'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(authProvider).value;
    final weight = ref.watch(profileProvider).value?.weightKg;
    final history = ref.watch(historyProvider);
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final name = account?.name ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: CenteredPage(
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              child: name.isEmpty
                  ? const Icon(Icons.person, size: 40)
                  : Text(
                      name.characters.first.toUpperCase(),
                      style: text.headlineSmall?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(name.isEmpty ? 'Guest' : name, style: text.titleLarge),
            Text(
              account?.email ?? 'Your data stays on this phone',
              style: text.bodySmall,
            ),
            const SizedBox(height: AppSpacing.l),
            StatRow(
              children: [
                StatCard(
                  label: 'Workouts',
                  value: history.sessions.length.grouped,
                ),
                StatCard(
                  label: 'Streak',
                  value: history
                      .streak(ref.watch(todayProvider))
                      .counted('day'),
                ),
                StatCard(label: 'Weight', value: weight?.kg ?? '–'),
              ],
            ),
            const SizedBox(height: AppSpacing.l),
            for (final page in _pages)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s),
                child: Card(
                  child: ListTile(
                    leading: Icon(page.icon),
                    title: Text(page.label),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/profile/${page.path}'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
