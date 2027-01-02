import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('남은 시간이 10초 아래로 처음 내려갈 때만 tick 이 true', () {
    final s = CafeState();
    expect(s.tick(CafeState.dayLength - 11), false); // 11초 남음
    expect(s.tick(0.5), false); // 10.5초 남음
    expect(s.tick(0.6), true); // 9.9초 남음: 처음 넘음
    expect(s.tick(1), false); // 이미 알렸으니 다시는 아님
    expect(s.tick(20), false); // 하루가 끝나면 알리지 않음
    expect(s.dayOver, true);
  });

  test('다음 날은 다시 한 번 알린다', () {
    final s = CafeState();
    expect(s.tick(CafeState.dayLength - 5), true);
    s.closeDay();
    s.nextDay();
    expect(s.tick(CafeState.dayLength - 9), true);
  });
}
