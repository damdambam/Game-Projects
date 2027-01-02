import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('딱 맞는 상담 연속: 안 맞거나 화난 손님이면 끊기고, 최고 기록은 남고, 다음 날 0', () {
    final s = CafeState();
    s.earn(10, match: true);
    s.earn(10, match: true);
    s.earn(10, match: true);
    expect(s.matchStreak, 3);
    s.earn(10, match: false);
    expect(s.matchStreak, 0);
    s.earn(10, match: true);
    s.angry();
    expect(s.matchStreak, 0);
    expect(s.bestStreak, 3);
    s.closeDay();
    s.nextDay();
    expect(s.matchStreak, 0);
    expect(s.bestStreak, 0);
  });

  testWidgets('결산 화면: 2번 이상 연속이면 최고 연속 표시, 아니면 숨김', (tester) async {
    final s = CafeState();
    s.earn(10, match: true);
    s.earn(10, match: true);
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('최고 2번 연속으로 딱 맞았어요'), findsOneWidget);

    s.nextDay();
    s.earn(10, match: true);
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-streak')), findsNothing);
  });
}
