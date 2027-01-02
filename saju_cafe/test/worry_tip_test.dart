import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';
import 'package:saju_cafe/game/state.dart';

void main() {
  test('고민 글자: 고민 종류마다 "OO 고민"', () {
    expect(SajuGame.worryTip(Worry.love), '연애 고민');
    expect(SajuGame.worryTip(Worry.money), '재물 고민');
    expect(SajuGame.worryTip(Worry.work), '직장 고민');
    expect(SajuGame.worryTip(Worry.health), '건강 고민');
  });

  test('고민 글자는 떠오르는 글자로 보이고 위로 올라간다', () {
    final f = FloatText(SajuGame.worryTip(Worry.love), Vector2(10, 50));
    expect(f.text, '연애 고민');
    f.update(0.5);
    expect(f.position.y, lessThan(50));
  });
}
