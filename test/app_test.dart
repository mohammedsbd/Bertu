import 'package:flutter_test/flutter_test.dart';
import 'package:stride/main.dart';

void main() {
  testWidgets('the app opens', (tester) async {
    await tester.pumpWidget(const BertuApp());
    expect(find.text('Bertu'), findsOneWidget);
  });
}
