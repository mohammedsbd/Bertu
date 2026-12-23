import 'package:flutter_test/flutter_test.dart';
import 'package:stride/app/app_stage.dart';
import 'package:stride/app/router.dart';

void main() {
  String? go(AppStage stage, String location) =>
      redirectFor(stage, Uri.parse(location));

  test('signed-out users only reach the entry screens', () {
    expect(go(AppStage.signedOut, '/home'), '/intro');
    expect(go(AppStage.signedOut, '/onboarding/goal'), '/intro');
    expect(go(AppStage.signedOut, '/login'), isNull);
  });

  test('users without a profile finish onboarding first', () {
    expect(go(AppStage.onboarding, '/home'), '/onboarding/about');
    expect(go(AppStage.onboarding, '/onboarding/goal'), isNull);
  });

  test('ready users skip the entry screens', () {
    expect(go(AppStage.ready, '/login'), '/home');
    expect(go(AppStage.ready, '/workouts/run'), isNull);
  });

  test('a link still opens after the splash screen', () {
    final splash = go(AppStage.starting, '/workouts/run')!;
    expect(Uri.parse(splash).path, '/splash');
    expect(go(AppStage.ready, splash), '/workouts/run');
  });
}
