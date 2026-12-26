import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';

void main() {
  test('곧 화냄: 참을성의 65% 를 넘게 기다리면 참', () {
    expect(CustomerComponent.isUrgent(6, 10), false);
    expect(CustomerComponent.isUrgent(6.5, 10), false);
    expect(CustomerComponent.isUrgent(7, 10), true);
  });

  test('떨기: 곧 화낼 손님만, 0.8초마다 0.3초 동안 좌우 1칸', () {
    expect(CustomerComponent.shakeAt(0.1, urgent: false), 0);
    expect(CustomerComponent.shakeAt(0.01, urgent: true), -1);
    expect(CustomerComponent.shakeAt(0.06, urgent: true), 1);
    expect(CustomerComponent.shakeAt(0.5, urgent: true), 0);
    expect(CustomerComponent.shakeAt(0.81, urgent: true).abs(), 1);
  });
}
