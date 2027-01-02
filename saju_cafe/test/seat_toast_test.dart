import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('두 부스 역술가를 서로 바꾸면 두 이름을 알림', () {
    final s = CafeState();
    s.coins = 100000;
    expect(s.hire(), isTrue); // 2번 부스에 앉음
    final a = s.tellers[0].name;
    final b = s.tellers[1].name;
    final msg = s.seatMessage(1, 0);
    expect(msg, '$a 님과 $b 님이 자리를 바꿨어요 · $a 님은 이제 2번 부스');
    s.seatTeller(1, 0);
    expect(s.booths[0].tellerIndex, 1);
    expect(s.booths[1].tellerIndex, 0);
  });

  test('쉬던 역술가를 앉히면 원래 있던 역술가는 쉬어요', () {
    final s = CafeState();
    s.coins = 100000;
    expect(s.hire(), isTrue);
    expect(s.hire(), isTrue); // 세 번째는 쉬는 중
    final c = s.tellers[2].name;
    final a = s.tellers[0].name;
    expect(s.seatMessage(0, 2), '$c 님이 1번 부스에 앉았어요 · $a 님은 쉬어요');
  });

  test('빈 부스로 옮기면 원래 부스가 빈다고 알림', () {
    final s = CafeState();
    final a = s.tellers[0].name;
    expect(s.seatMessage(1, 0), '$a 님이 2번 부스로 옮겼어요 · 1번 부스는 비었어요');
  });
}
