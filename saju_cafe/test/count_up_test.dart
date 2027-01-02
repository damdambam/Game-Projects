import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('숫자 올라가기: 처음 0, 끝은 정확한 값, 중간은 그 사이', () {
    expect(CountUpText.valueAt(240, 0), 0);
    expect(CountUpText.valueAt(240, 1), 240);
    final mid = CountUpText.valueAt(240, 0.5);
    expect(mid, greaterThan(0));
    expect(mid, lessThan(240));
    expect(CountUpText.valueAt(0, 0.5), 0);
  });

  testWidgets('결산 오늘 수입이 0냥에서 올라가 끝값에 멈춘다', (tester) async {
    final s = CafeState()..earnedToday = 300;
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    final earned = find.byKey(const Key('summary-earned'));
    expect(find.descendant(of: earned, matching: find.text('0냥')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    final t = tester.widget<Text>(find.descendant(of: earned, matching: find.byType(Text))).data!;
    final n = int.parse(t.replaceAll('냥', ''));
    expect(n, greaterThan(0));
    expect(n, lessThan(300));
    await tester.pump(const Duration(seconds: 2));
    expect(find.descendant(of: earned, matching: find.text('300냥')), findsOneWidget);
  });
}
