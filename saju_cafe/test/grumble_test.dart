import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';
import 'package:saju_cafe/game/state.dart';

void main() {
  test('화난 손님 한마디: 손님 종류마다 다르고 인사와도 다르다', () {
    final all = CustomerType.values.map(SajuGame.grumbleFor).toList();
    expect(all.toSet().length, CustomerType.values.length);
    for (final t in CustomerType.values) {
      expect(SajuGame.grumbleFor(t), isNot(SajuGame.thanksFor(t)));
    }
    expect(SajuGame.grumbleFor(CustomerType.grandma), '에휴, 다음에 옴세');
  });

  test('한마디는 짧아서 손님 머리 위에 들어간다', () {
    for (final t in CustomerType.values) {
      expect(SajuGame.grumbleFor(t).length, lessThanOrEqualTo(10));
    }
  });
}
