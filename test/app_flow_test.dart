import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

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

    await tester.openTab('Workouts');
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

  testWidgets('quick add saves water, weight and a note to today', (
    tester,
  ) async {
    await tester.openApp(store: await readyStore());

    await tester.quickAdd('Water');
    expect(find.text('1 of 10 glasses'), findsOneWidget);
    await tester.tapText('Undo');
    expect(find.text('0 of 10 glasses'), findsOneWidget);

    await tester.quickAdd('Weight');
    await tester.enterText(find.byType(TextField), '5');
    await tester.tapText('Save');
    expect(find.text('Enter a number from 30 to 300'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '61.5');
    await tester.tapText('Save');
    expect(find.text('Weight: 61.5 kg'), findsOneWidget);

    await tester.quickAdd('Note');
    await tester.enterText(find.byType(TextField), 'Slept well');
    await tester.tapText('Save');
    expect(find.text('Slept well'), findsOneWidget);
  });

  testWidgets('a milestone is celebrated once', (tester) async {
    await tester.openApp(store: await readyStore(workouts: 5));

    await tester.openTab('Stats');
    await tester.tapText('You reached 5 workouts');
    expect(find.text('5 workouts'), findsOneWidget);
    expect(find.text('5 days'), findsOneWidget);
    await tester.tapText('Set your next goal');
    await tester.tapText('Save goals');

    expect(find.text('You reached 5 workouts'), findsNothing);
    expect(find.text('5 of 10 workouts'), findsOneWidget);
  });

  testWidgets('a deleted workout can be brought back', (tester) async {
    await tester.openApp(store: await readyStore(workouts: 1));
    await tester.openTab('Stats');
    await tester.scrollUntilVisible(
      find.text('Run'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tapText('Run');
    await tester.tapText('Delete workout');
    expect(find.text('No workouts yet'), findsOneWidget);

    await tester.tapText('Undo');
    expect(find.text('Workouts'), findsWidgets);
    expect(find.text('No workouts yet'), findsNothing);
  });

  testWidgets('logging out returns to the intro and keeps the data', (
    tester,
  ) async {
    await tester.openApp(store: await readyStore(workouts: 2));
    await tester.openTab('Profile');
    await tester.tapText('Personal info');
    await tester.tapButton('Log out');
    await tester.tapButton('Log out');
    expect(find.text('Your day at a glance'), findsOneWidget);

    await tester.tapText('Skip');
    await tester.tapText('Continue without an account');
    expect(find.text('2 days'), findsOneWidget);
  });

  testWidgets('deleting the account removes the data', (tester) async {
    final store = await readyStore(workouts: 2);
    await tester.openApp(store: store);
    await tester.openTab('Profile');
    await tester.tapText('Personal info');
    await tester.tapText('Delete account');
    await tester.tapText('Delete everything');

    expect(find.text('Your day at a glance'), findsOneWidget);
    expect(store.keys, isEmpty);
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
          store: await readyStore(workouts: 5),
          size: Size(width.toDouble(), height.toDouble()),
          textScale: textScale,
        );
        expect(
          find.byType(NavigationRail),
          width >= 600 ? findsOneWidget : findsNothing,
        );
        await tester.openTab('Workouts');
        await tester.openTab('Stats');
        await tester.tapText('Month');
        await tester.tapText('Year');
        await tester.openTab('Profile');
        for (final page in const [
          'Personal info',
          'Goals',
          'Connected devices',
          'Preferences',
        ]) {
          await tester.tapText(page);
          await tester.pageBack();
          await tester.settle();
        }
        await tester.quickAdd('Note');
        await tester.tapText('Cancel');
        await tester.openTab('Workouts');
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
