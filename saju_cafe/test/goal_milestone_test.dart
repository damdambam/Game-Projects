import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('오늘 목표를 처음 넘을 때 1, 1.5배를 처음 넘을 때 2, 그 밖엔 0', () {
    final s = CafeState();
    final goal = s.dayGoal; // 1일차 100
    expect(s.earn(goal - 10, match: false), 0);
    expect(s.earn(20, match: false), 1); // 목표 넘음
    expect(s.earn(5, match: false), 0); // 이미 넘었으니 다시 알리지 않음
    final more = (goal * 1.5).round();
    expect(s.earn(more - s.earnedToday, match: true), 2); // 딱 1.5배
    expect(s.earn(50, match: true), 0);
  });

  test('한 번에 목표와 1.5배를 함께 넘으면 2, 다음 날은 다시 셈', () {
    final s = CafeState();
    expect(s.earn(s.dayGoal * 2, match: false), 2);
    s.closeDay();
    s.nextDay();
    expect(s.earnedToday, 0);
    expect(s.earn(s.dayGoal, match: false), 1);
  });
}
