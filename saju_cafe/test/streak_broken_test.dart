import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';

void main() {
  test('연속 끝 글자: 3번 이상 이어지다 끊길 때만 뜬다', () {
    expect(SajuGame.streakBrokenText(0), isNull);
    expect(SajuGame.streakBrokenText(2), isNull);
    expect(SajuGame.streakBrokenText(3), '3연속 끝');
    expect(SajuGame.streakBrokenText(12), '12연속 끝');
  });

  test('연속 끝 글자는 짧아서 손님 머리 위에 들어간다', () {
    expect(SajuGame.streakBrokenText(99)!.length, lessThanOrEqualTo(10));
  });
}
