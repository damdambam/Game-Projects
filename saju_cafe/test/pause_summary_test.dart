import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _save =
    '{"coins":50,"rep":0,"day":1,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0}],"owner":{"g":"female","n":"담비","p":{}}}';

void main() {
  test('쉬기 요약은 날짜·남은 시간과 목표까지 남은 냥을 알려 준다', () {
    final s = CafeState();
    s.dayTime = 30.2;
    s.earnedToday = 40;
    expect(s.pauseSummary, '1일차 · 남은 시간 60초\n오늘 수입 40냥 · 목표까지 60냥');
    s.earnedToday = 120;
    expect(s.pauseSummary.endsWith('목표 달성!'), isTrue);
  });

  testWidgets('쉬기 창에 오늘 영업 상황이 보인다', (tester) async {
    SharedPreferences.setMockInitialValues({'saju_cafe_save_v1': _save});
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('pause-button')));
    await tester.pump(const Duration(milliseconds: 100));
    final text = tester.widget<Text>(find.byKey(const Key('pause-summary'))).data!;
    expect(text, contains('1일차 · 남은 시간'));
    expect(text, contains('목표까지 100냥'));
  });
}
