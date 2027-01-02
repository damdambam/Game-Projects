import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';

void main() {
  test('부스만 누르면 참을성이 가장 적게 남은 손님을 보낸다', () {
    // 0번: 10초 기다림/30초 참을성(67% 남음), 2번: 8초/12초(33% 남음, 학생처럼 급함)
    final pick = SajuGame.urgentPick([
      (waited: 10.0, patience: 30.0),
      null,
      (waited: 8.0, patience: 12.0),
    ]);
    expect(pick, 2);
  });

  test('남은 비율이 같으면 더 오래 기다린 손님, 아무도 없으면 null', () {
    expect(SajuGame.urgentPick([(waited: 5.0, patience: 10.0), (waited: 10.0, patience: 20.0)]), 1);
    expect(SajuGame.urgentPick([null, null]), isNull);
    expect(SajuGame.urgentPick([]), isNull);
  });
}
