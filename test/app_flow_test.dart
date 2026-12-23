import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride/core/storage/user_store.dart';
import 'package:stride/features/auth/data/local_auth_repository.dart';

import 'helpers.dart';

/// A phone where a guest has already finished onboarding.
Future<MemoryStore> readyStore() async {
  final store = MemoryStore();
  await LocalAuthRepository(store).continueAsGuest();
  await UserStore(store, 'guest').write('profile', testProfile.toJson());
  return store;
}

void main() {
  testWidgets('a new user goes from the intro to the dashboard', (
    tester,
  ) async {
    await tester.openApp();

    await tester.tapText('Skip');
    // An empty form shows what is missing.
    await tester.tapButton('Create account');
    expect(find.text('Enter your name'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Selam Tesfaye');
    await tester.enterText(find.byType(TextFormField).at(1), 's@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'test-password');
    await tester.tapButton('Create account');

    expect(find.text('About you'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), '21');
    await tester.enterText(find.byType(TextFormField).at(1), '165');
    await tester.enterText(find.byType(TextFormField).at(2), '60.5');
    await tester.tapText('Continue');

    await tester.tapText('Build muscle');
    expect(find.text('45 min'), findsOneWidget);
    await tester.tapText('Continue');
    await tester.tapText('Finish');

    expect(find.text('Good afternoon, Selam'), findsOneWidget);
    expect(find.text('Full body basics'), findsOneWidget);
  });

  testWidgets('a workout shows up on the dashboard', (tester) async {
    await tester.openApp(store: await readyStore());

    await tester.tapText('Workouts');
    expect(find.text('0 of 4 workouts'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'desk');
    await tester.settle();
    await tester.tapText('Desk break');
    await tester.tapText('Start workout');
    await tester.tapText('Pause');
    await tester.tapText('Finish');
    expect(find.text('Finish this workout?'), findsOneWidget);
    await tester.tapText('Finish');

    expect(find.text('Workout saved'), findsOneWidget);
    await tester.tapText('3');
    expect(find.text('Just right'), findsOneWidget);
    await tester.tapText('Done');

    expect(find.text('1 day'), findsOneWidget);
  });

  testWidgets('water counts up and never below zero', (tester) async {
    await tester.openApp(store: await readyStore());
    await tester.ensureVisible(find.byTooltip('Add a glass'));

    await tester.tap(find.byTooltip('Add a glass'));
    await tester.settle();
    expect(find.text('1 of 10 glasses'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove a glass'));
    await tester.settle();
    await tester.tap(find.byTooltip('Remove a glass'));
    await tester.settle();
    expect(find.text('0 of 10 glasses'), findsOneWidget);
  });

  // An overflow anywhere makes these tests fail.
  for (final (width, height) in [
    (360, 640),
    (700, 900),
    (1200, 800),
    (780, 360),
  ]) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('main screens fit $width × $height at ${textScale}x text', (
        tester,
      ) async {
        await tester.openApp(
          store: await readyStore(),
          size: Size(width.toDouble(), height.toDouble()),
          textScale: textScale,
        );
        expect(
          find.byType(NavigationRail),
          width >= 600 ? findsOneWidget : findsNothing,
        );
        await tester.tapText('Workouts');
        await tester.tapText('Stats');
        await tester.tapText('Profile');
        await tester.tapText('Workouts');
        await tester.enterText(find.byType(TextField), 'desk');
        await tester.settle();
        await tester.dragUntilVisible(
          find.text('Desk break'),
          find.byType(CustomScrollView),
          const Offset(0, -80),
        );
        await tester.tapText('Desk break');
        await tester.tapText('Start workout');
        expect(find.text('Neck stretch'), findsOneWidget);
      });
    }
  }
}
