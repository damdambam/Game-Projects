import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('별 조건마다 오늘 받았는지 알려 준다', () {
    final full = CafeState.starChecksFor(earned: 150, goal: 100, angry: 0);
    expect(full.map((c) => c.$2), [true, true, true]);
    expect(full[1].$1, '★ 목표의 1.5배 (150냥)');

    final angry = CafeState.starChecksFor(earned: 120, goal: 100, angry: 2);
    expect(angry.map((c) => c.$2), [true, false, false]);

    // 목표를 못 넘기면 별이 0개라 화난 손님이 없어도 그 별은 받지 못한다.
    final short = CafeState.starChecksFor(earned: 60, goal: 100, angry: 0);
    expect(short.map((c) => c.$2), [false, false, false]);
  });

  testWidgets('결산 화면에서 받은 별 조건만 금색으로 보인다', (tester) async {
    final s = CafeState()..earnedToday = 120;
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-star-0-met')), findsOneWidget);
    expect(find.byKey(const Key('summary-star-1')), findsOneWidget);
    expect(find.byKey(const Key('summary-star-2-met')), findsOneWidget);
    expect(find.text('★ 목표 달성 (100냥)'), findsOneWidget);
  });
}
