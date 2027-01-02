import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('결산 한마디: 가장 아쉬운 점 하나를 고른다', () {
    String? tip({int served = 5, int matched = 5, int angry = 0, int missed = 0, int stars = 1}) =>
        CafeState.tipFor(served: served, matched: matched, angry: angry, missed: missed, stars: stars);
    expect(tip(missed: 3, angry: 5), contains('자리가 없어'));
    expect(tip(angry: 2), contains('막대가 짧은'));
    expect(tip(served: 6, matched: 2), contains('분홍 ♥'));
    expect(tip(stars: 3), contains('훈련'));
    expect(tip(), isNull);
    expect(tip(served: 2, matched: 0), isNull);
  });

  testWidgets('결산 화면에 한마디가 뜨고, 없으면 숨는다', (tester) async {
    final s = CafeState()
      ..earnedToday = 50
      ..servedToday = 2
      ..angryToday = 2;
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-tip')), findsOneWidget);

    final t = CafeState()
      ..earnedToday = 50
      ..servedToday = 2
      ..matchedToday = 2;
    t.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: t, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-tip')), findsNothing);
  });
}
