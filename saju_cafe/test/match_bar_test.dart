import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';
import 'package:saju_cafe/ui/panels.dart';

void main() {
  test('딱 맞는 상담이면 진행 막대가 분홍, 아니면 금색', () {
    expect(BoothComponent.barColorFor(match: true), BoothComponent.barMatch);
    expect(BoothComponent.barColorFor(match: false), BoothComponent.barNormal);
    expect(BoothComponent.barMatch, isNot(BoothComponent.barNormal));
  });

  test('도움말이 분홍 진행 막대를 알려 준다', () {
    expect(HelpPanel.steps.join('\n'), contains('진행 막대도 분홍'));
  });
}
