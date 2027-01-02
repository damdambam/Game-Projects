import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('자리가 없어 돌아간 손님 수: 세고 다음 날 0', () {
    final s = CafeState();
    s.missed();
    s.missed();
    expect(s.missedToday, 2);
    s.closeDay();
    s.nextDay();
    expect(s.missedToday, 0);
  });

  testWidgets('결산 화면에 돌아간 손님 수 표시, 0명이면 숨김', (tester) async {
    final s = CafeState();
    s.missed();
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('자리가 없어 돌아간 손님 1명'), findsOneWidget);

    s.nextDay();
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-missed')), findsNothing);
  });
}
