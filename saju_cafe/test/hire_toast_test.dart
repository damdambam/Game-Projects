import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('고용 알림에 새 역술가 이름과 잘하는 고민', () {
    final s = CafeState();
    s.coins = 10000;
    expect(s.build(), isTrue);
    expect(s.hire(), isTrue);
    final i = s.tellers.length - 1;
    final t = s.tellers[i];
    final msg = CafeState.hireMessage(t, seated: s.boothOf(i) != null);
    expect(msg, contains('${t.name} 님이 왔어요'));
    expect(msg, contains('${t.specialty!.label} 고민'));
    expect(msg, isNot(contains('쉬는 중')));
  });

  test('빈 부스가 없으면 쉬는 중이라고 알려 줌', () {
    final s = CafeState();
    s.coins = 10000;
    while (s.booths.any((b) => b.tellerIndex == null)) {
      s.hire();
    }
    expect(s.hire(), isTrue);
    final i = s.tellers.length - 1;
    expect(s.boothOf(i), isNull);
    expect(CafeState.hireMessage(s.tellers[i], seated: false), contains('쉬는 중'));
  });
}
