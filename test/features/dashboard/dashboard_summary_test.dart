import 'package:binone/features/dashboard/dashboard_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('greeting follows the hour', () {
    expect(dayPartAt(6), DayPart.morning);
    expect(dayPartAt(11), DayPart.morning);
    expect(dayPartAt(12), DayPart.afternoon);
    expect(dayPartAt(16), DayPart.afternoon);
    expect(dayPartAt(17), DayPart.evening);
    expect(dayPartAt(23), DayPart.evening);
  });
}
