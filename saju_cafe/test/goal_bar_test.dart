import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('목표를 넘기면 막대가 1.5배(별 하나 더)까지 다시 채워진다', () {
    final before = CafeState.goalBarFor(earned: 50, goal: 100);
    expect(before.$1, closeTo(0.5, 1e-9));
    expect(before.$2, '50/100');
    expect(before.$3, isFalse);

    final mid = CafeState.goalBarFor(earned: 120, goal: 100);
    expect(mid.$1, closeTo(0.8, 1e-9));
    expect(mid.$2, '★★ 120/150');
    expect(mid.$3, isFalse);

    final high = CafeState.goalBarFor(earned: 160, goal: 100);
    expect(high.$1, 1.0);
    expect(high.$2, '★★ 달성!');
    expect(high.$3, isTrue);
  });

  testWidgets('위 막대 글자가 단계에 맞게 바뀐다', (tester) async {
    final s = CafeState();
    final goal = s.dayGoal;
    s.earnedToday = goal + 1;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Hud(state: s))));
    expect(find.text('★★ ${goal + 1}/${(goal * 1.5).round()}'), findsOneWidget);
    s.earnedToday = goal * 2;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Hud(state: s, key: const Key('again')))));
    expect(find.text('★★ 달성!'), findsOneWidget);
  });
}
