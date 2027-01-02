import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('목표에 못 미치면 모자란 냥을, 넘으면 보너스를 알려 준다', () {
    final s = CafeState()..earnedToday = 70;
    s.closeDay();
    expect(s.goalMessage, '목표 100냥까지 30냥 모자랐어요');

    final t = CafeState()..earnedToday = 120;
    t.closeDay();
    expect(t.goalMessage, startsWith('목표 달성! 보너스 +'));
  });

  testWidgets('결산 화면에 모자란 냥이 보인다', (tester) async {
    final s = CafeState()..earnedToday = 40;
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('목표 100냥까지 60냥 모자랐어요'), findsOneWidget);
  });
}
