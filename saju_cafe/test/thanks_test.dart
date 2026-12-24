import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';
import 'package:saju_cafe/game/state.dart';

void main() {
  test('인사: 손님 종류마다 다른 한마디', () {
    final all = CustomerType.values.map(SajuGame.thanksFor).toList();
    expect(all.toSet().length, CustomerType.values.length);
    expect(SajuGame.thanksFor(CustomerType.grandma), '고맙구먼');
  });

  test('인사 글자는 짧아서 손님 머리 위에 들어간다', () {
    for (final t in CustomerType.values) {
      expect(SajuGame.thanksFor(t).length, lessThanOrEqualTo(7));
    }
  });
}
