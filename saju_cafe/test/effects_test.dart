import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';

void main() {
  test('동전 튀기: 0.8초가 지나면 남은 동전이 없다', () {
    final c = CoinBurst(Vector2(10, 10), count: 5, seed: 1);
    expect(c.alive, 5);
    c.update(0.5);
    expect(c.alive, 5);
    c.update(0.4);
    expect(c.alive, 0);
  });

  test('문 종: 0.6초 뒤 끝나고 기울기가 0으로 돌아온다', () {
    final b = DoorBell(Vector2(0, 0));
    expect(b.done, false);
    b.update(0.7);
    expect(b.done, true);
    expect(b.tilt, 0);
  });

  test('영업 끝 간판: 떨어져 튀다가 제자리에 멈춘다', () {
    final s = ClosedSign();
    for (var i = 0; i < 120; i++) {
      s.update(1 / 60);
    }
    expect(s.landed, true);
    expect(s.position.y, ClosedSign.targetY);
  });
}
