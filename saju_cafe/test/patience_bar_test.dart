import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';

void main() {
  test('참을성 막대: 60% 이상 초록, 35~60% 노랑, 35% 아래 빨강', () {
    expect(CustomerComponent.patienceLevel(1.0), 0);
    expect(CustomerComponent.patienceLevel(0.6), 0);
    expect(CustomerComponent.patienceLevel(0.59), 1);
    expect(CustomerComponent.patienceLevel(0.35), 1);
    expect(CustomerComponent.patienceLevel(0.34), 2);
    expect(CustomerComponent.patienceLevel(0.0), 2);
  });

  test('빨강 단계는 곧 화냄(떨기)과 같은 때 시작', () {
    // 기다린 비율 0.66 → 남은 0.34: 떨기와 빨강이 함께
    expect(CustomerComponent.isUrgent(6.6, 10), true);
    expect(CustomerComponent.patienceLevel(1 - 6.6 / 10), 2);
    expect(CustomerComponent.isUrgent(6.4, 10), false);
    expect(CustomerComponent.patienceLevel(1 - 6.4 / 10), 1);
  });
}
