import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';
import '../../../core/formatting.dart';
import '../../../core/widgets/centered_page.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../auth/presentation/auth_notifier.dart';
import 'body_details_form.dart';
import 'profile_notifier.dart';

class PersonalInfoScreen extends ConsumerStatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  ConsumerState<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends ConsumerState<PersonalInfoScreen> {
  final _form = GlobalKey<BodyDetailsFormState>();
  late final _name = TextEditingController(
    text: ref.read(authProvider).value?.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(Profile profile) async {
    final body = _form.currentState!.submit();
    if (body == null) return;
    await ref.read(authProvider.notifier).rename(_name.text);
    await ref
        .read(profileProvider.notifier)
        .save(
          profile.copyWith(
            gender: body.gender,
            age: body.age,
            heightCm: body.heightCm,
            weightKg: body.weightKg,
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Saved')));
    context.pop();
  }

  Future<void> _logOut() async {
    final sure = await confirm(
      context,
      title: 'Log out?',
      body: 'Your workouts stay on this phone for when you come back.',
      confirmLabel: 'Log out',
      cancelLabel: 'Stay',
    );
    if (sure) await ref.read(authProvider.notifier).logOut();
  }

  Future<void> _delete() async {
    final sure = await confirm(
      context,
      title: 'Delete your account?',
      body:
          'All your workouts, photos and notes will be removed from this '
          'phone. This cannot be undone.',
      confirmLabel: 'Delete everything',
      cancelLabel: 'Keep my account',
      destructive: true,
    );
    if (sure) await ref.read(profileProvider.notifier).deleteAccount();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    // Empty for a moment after logging out, until the router moves on.
    if (profile == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: const Text('Personal info')),
      body: CenteredPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.m,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              textCapitalization: TextCapitalization.words,
            ),
            BodyDetailsForm(
              key: _form,
              initial: (
                gender: profile.gender,
                age: profile.age,
                heightCm: profile.heightCm,
                weightKg: profile.weightKg,
              ),
            ),
            Text(
              'Your body uses about ${restingCalories(profile).grouped} kcal '
              'a day at rest.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            FilledButton(
              onPressed: () => _save(profile),
              child: const Text('Save'),
            ),
            OutlinedButton(onPressed: _logOut, child: const Text('Log out')),
            TextButton(
              onPressed: _delete,
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Delete account'),
            ),
          ],
        ),
      ),
    );
  }
}
