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

  test('동전 튀기: 끝날 즈음 동전이 위쪽 냥 숫자 쪽에 모인다', () {
    final c = CoinBurst(Vector2(120, 200), count: 4, seed: 3);
    for (var i = 0; i < 52; i++) {
      c.update(1 / 60);
    }
    c.update(0.01); // 끝나기 바로 전(0.877초)
    for (var i = 0; i < 4; i++) {
      final d = c.coinAt(i).distanceTo(CoinBurst.coinTarget);
      expect(d, lessThan(4), reason: '동전 $i 이 목표에서 $d 떨어짐');
    }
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

  test('주인 폴짝: 0.6초 동안 뛰고 멈춘다', () {
    final o = OwnerComponent();
    expect(o.cheering, false);
    o.cheer();
    expect(o.cheering, true);
    o.update(0.4);
    expect(o.cheering, true);
    o.update(0.3);
    expect(o.cheering, false);
  });

  test('주인 한숨: 0.9초 동안 쉬고 멈춘다', () {
    final o = OwnerComponent();
    expect(o.sighing, false);
    o.sigh();
    expect(o.sighing, true);
    o.update(0.6);
    expect(o.sighing, true);
    o.update(0.4);
    expect(o.sighing, false);
  });

  test('주인 한숨: 기뻐 뛰는 중에는 한숨 쉬지 않고, 기쁨이 한숨을 끊는다', () {
    final o = OwnerComponent();
    o.cheer();
    o.sigh();
    expect(o.sighing, false);
    expect(o.cheering, true);
    o.update(0.7);
    o.sigh();
    expect(o.sighing, true);
    o.cheer();
    expect(o.sighing, false);
  });
}
