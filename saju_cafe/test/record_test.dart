import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('최고 기록: 첫날은 기록만 남기고, 넘으면 새 기록', () {
    final s = CafeState()..earnedToday = 90;
    s.closeDay();
    expect(s.bestDayEarned, 90);
    expect(s.lastWasRecord, isFalse);

    s.nextDay();
    s.earnedToday = 80;
    s.closeDay();
    expect(s.bestDayEarned, 90);
    expect(s.lastWasRecord, isFalse);

    s.nextDay();
    s.earnedToday = 150;
    s.closeDay();
    expect(s.bestDayEarned, 150);
    expect(s.lastWasRecord, isTrue);
  });

  test('최고 기록은 저장본에 남는다', () async {
    final s = CafeState()..earnedToday = 130;
    s.closeDay();
    await s.save();
    final t = CafeState();
    expect(await t.load(), isTrue);
    expect(t.bestDayEarned, 130);
  });

  testWidgets('결산 화면에 새 기록 / 최고 기록 표시', (tester) async {
    final s = CafeState()..earnedToday = 50;
    s.closeDay();
    s.nextDay();
    s.earnedToday = 70;
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-record')), findsOneWidget);

    s.nextDay();
    s.earnedToday = 10;
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('최고 기록 70냥'), findsOneWidget);
  });
}
