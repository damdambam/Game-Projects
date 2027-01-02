import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('1·2일차 결산만 내일 새 손님을 알려 준다', () {
    expect(CafeState.nextGuestsFor(1), contains('학생과 직장인'));
    expect(CafeState.nextGuestsFor(2), contains('할머니'));
    expect(CafeState.nextGuestsFor(3), isNull);
    expect(CafeState.nextGuestsFor(10), isNull);
  });

  testWidgets('1일차 결산 화면에 내일 새 손님 안내가 보이고 3일차엔 없다', (tester) async {
    final s = CafeState()..earnedToday = 40;
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-next-guests')), findsOneWidget);

    final t = CafeState()..day = 3..earnedToday = 40;
    t.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: t, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-next-guests')), findsNothing);
  });
}
