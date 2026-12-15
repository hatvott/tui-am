import 'package:flutter_test/flutter_test.dart';
import 'package:tuiam/core/dedupe.dart';

void main() {
  final t = DateTime(2026, 12, 15, 10);
  test('classifyDup theo ngưỡng 10 phút và 3 giờ', () {
    expect(classifyDup(t, t.add(const Duration(minutes: 10))), DupLevel.same);
    expect(classifyDup(t, t.add(const Duration(minutes: 11))), DupLevel.maybe);
    expect(classifyDup(t, t.subtract(const Duration(hours: 3))), DupLevel.maybe);
    expect(classifyDup(t, t.add(const Duration(hours: 3, minutes: 1))), DupLevel.none);
  });
  test('worstDup lấy mức cao nhất', () {
    expect(worstDup(t, [t.add(const Duration(hours: 2)), t.add(const Duration(minutes: 5))]), DupLevel.same);
    expect(worstDup(t, [t.add(const Duration(hours: 2))]), DupLevel.maybe);
    expect(worstDup(t, const []), DupLevel.none);
  });
}
