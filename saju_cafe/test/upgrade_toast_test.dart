import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('훈련 알림에 실력 단계, 만능 3단계·최고 단계 안내', () {
    final spec = Teller(name: '가', specialty: Worry.values.first, skills: [4, 1, 1, 1]);
    spec.train();
    expect(CafeState.trainMessage(spec), contains('${Worry.values.first.label} 실력 Lv5'));
    expect(CafeState.trainMessage(spec), contains('최고 실력'));

    final all = Teller(name: '나', specialty: null, skills: [2, 2, 2, 2]);
    all.train();
    expect(CafeState.trainMessage(all), contains('모든 고민 실력 Lv3'));
    expect(CafeState.trainMessage(all), contains('딱 맞아요'));
  });

  test('부스·인테리어 업그레이드 알림', () {
    final s = CafeState();
    s.coins = 10000;
    expect(s.upgradeBooth(0), isTrue);
    expect(CafeState.boothUpgradeMessage(0, s.booths[0]), '1번 부스 Lv2 · 상담 속도 ×1.25');
    expect(s.buyDecor(), isTrue);
    expect(s.decorMessage, '인테리어 Lv1 · 상담료 +10%');
  });
}
