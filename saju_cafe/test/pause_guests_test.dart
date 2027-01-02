import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';

void main() {
  test('쉬기 창 손님 줄은 손님이 없으면 안 보이고, 있으면 상담·딱 맞음·화난 손님을 알려 준다', () {
    expect(CafeState.pauseGuestsLine(served: 0, matched: 0, angry: 0), isNull);
    expect(CafeState.pauseGuestsLine(served: 3, matched: 0, angry: 0), '상담 3명');
    expect(CafeState.pauseGuestsLine(served: 5, matched: 2, angry: 1), '상담 5명(딱 맞음 2명) · 화난 손님 1명');
    expect(CafeState.pauseGuestsLine(served: 0, matched: 0, angry: 2), '상담 0명 · 화난 손님 2명');
  });

  test('손님을 받으면 쉬기 요약에 셋째 줄이 생긴다', () {
    final s = CafeState();
    expect(s.pauseSummary.split('\n').length, 2);
    s.servedToday = 4;
    s.matchedToday = 3;
    final lines = s.pauseSummary.split('\n');
    expect(lines.length, 3);
    expect(lines.last, '상담 4명(딱 맞음 3명)');
  });
}
