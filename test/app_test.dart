import 'package:flutter_test/flutter_test.dart';
import 'package:stride/app/app.dart';

void main() {
  testWidgets('the app opens', (tester) async {
    await tester.pumpWidget(const BertuApp());
    expect(find.text('Home'), findsOneWidget);
  });
}
