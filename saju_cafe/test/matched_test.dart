import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('딱 맞는 상담 수: 맞을 때만 세고 다음 날 0', () {
    final s = CafeState();
    s.earn(10, match: true);
    s.earn(10, match: false);
    s.earn(10, match: true);
    expect(s.servedToday, 3);
    expect(s.matchedToday, 2);
    s.closeDay();
    s.nextDay();
    expect(s.matchedToday, 0);
  });

  testWidgets('결산 화면에 딱 맞는 상담 수 표시, 손님 0명이면 숨김', (tester) async {
    final s = CafeState();
    s.earn(10, match: true);
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-matched')), findsOneWidget);
    expect(find.text('그중 딱 맞는 상담 1명 ♥'), findsOneWidget);

    s.nextDay();
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-matched')), findsNothing);
  });
}
