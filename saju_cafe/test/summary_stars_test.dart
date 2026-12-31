import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('결산 모은 별 줄: 없으면 숨기고, 오늘 받은 별을 함께 보여 준다', () {
    expect(CafeState.totalStarsFor(0, 0), isNull);
    expect(CafeState.totalStarsFor(5, 2), '모은 별 모두 5개 (오늘 +2)');
    expect(CafeState.totalStarsFor(5, 0), '모은 별 모두 5개');
  });

  testWidgets('결산 화면에 모은 별이 오늘 별과 함께 보이고, 없으면 숨는다', (tester) async {
    final s = CafeState();
    s.earn(s.dayGoal, match: true);
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('모은 별 모두 ${s.lastStars}개 (오늘 +${s.lastStars})'), findsOneWidget);

    final t = CafeState()..earnedToday = 10;
    t.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: t, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-total-stars')), findsNothing);
  });
}
