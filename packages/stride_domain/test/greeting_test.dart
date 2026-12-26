import 'package:stride_domain/stride_domain.dart';
import 'package:test/test.dart';

void main() {
  test('the greeting changes at 12:00 and 18:00', () {
    String at(int hour, int minute) =>
        greetingFor(DateTime(2026, 1, 1, hour, minute));

    expect(at(11, 59), 'Good morning');
    expect(at(12, 0), 'Good afternoon');
    expect(at(17, 59), 'Good afternoon');
    expect(at(18, 0), 'Good evening');
  });
}
