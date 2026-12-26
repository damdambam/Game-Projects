import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('부스를 지었는데 쉬는 역술가가 없으면 고용 안내', () {
    final s = CafeState();
    s.coins = 10000;
    final n = s.booths.length;
    final idle = s.idleTellers;
    expect(idle, 0);
    expect(s.build(), isTrue);
    expect(s.buildMessage, '${n + 1}번 부스를 지었어요 · 역술가를 고용하면 앉아요');
  });

  test('쉬는 역술가가 있으면 새 부스에 앉고 이름을 알림', () {
    final s = CafeState();
    s.coins = 100000;
    // 처음엔 역술가 1명, 부스 2개(하나 빔). 두 번 고용하면 한 명은 빈 부스에, 한 명은 쉰다.
    expect(s.hire(), isTrue);
    expect(s.hire(), isTrue);
    expect(s.idleTellers, 1);
    final t = s.tellers.last;
    expect(s.build(), isTrue);
    expect(s.buildMessage, contains('${t.name} 님이 앉았어요'));
    expect(s.booths.last.tellerIndex, s.tellers.length - 1);
  });
}
