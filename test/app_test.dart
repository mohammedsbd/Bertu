import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride/app/app.dart';
import 'package:stride/core/clock.dart';

Future<void> openApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2026, 1, 1, 9)),
      ],
      child: const BertuApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the app opens on Home', (tester) async {
    await openApp(tester);
    expect(find.text('Good morning'), findsOneWidget);
  });

  testWidgets('each button in the bottom bar opens its screen', (tester) async {
    await openApp(tester);
    for (final (button, text) in [
      ('Workouts', 'The workouts will be here.'),
      ('Stats', 'Your progress will be here.'),
      ('Profile', 'Your details will be here.'),
      ('Home', 'Your day will be here.'),
    ]) {
      await tester.tap(find.text(button).last);
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
    }
  });
}
