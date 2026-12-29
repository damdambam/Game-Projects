import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';

void main() {
  test('도움말이 별 세 개 조건을 결산과 같은 순서로 설명한다', () {
    final star = HelpPanel.steps.firstWhere((s) => s.contains('별은 하루에 세 개'));
    expect(star, contains('목표의 1.5배'));
    expect(star, contains('화난 손님'));
    // 결산 화면의 별 조건 세 줄과 짝이 맞는지 (규칙이 바뀌면 둘 다 고쳐야 함)
    expect(CafeState.starChecksFor(earned: 0, goal: 100, angry: 0).length, 3);
  });

  test('도움말이 대기석·상점 표시·쉬기 창 홈으로를 알려 준다', () {
    final all = HelpPanel.steps.join('\n');
    expect(all, contains('대기석은 다섯 칸'));
    expect(all, contains('빨간 !'));
    expect(all, contains('홈으로'));
    expect(HelpPanel.steps.length, 10);
  });
}
