import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';

void main() {
  test('역술가 부스가 모두 상담 중이면 가장 빨리 비는 시간을 알려 준다', () {
    expect(SajuGame.allBusyHint([4.2, 1.3]), '빈 부스가 없어요 · 약 2초 뒤에 하나 비어요');
    expect(SajuGame.allBusyHint([0.0]), '빈 부스가 없어요 · 약 1초 뒤에 하나 비어요');
  });

  test('빈 부스가 하나라도 있거나 부스가 없으면 알리지 않는다', () {
    expect(SajuGame.allBusyHint([3.0, null]), isNull);
    expect(SajuGame.allBusyHint([]), isNull);
  });
}
