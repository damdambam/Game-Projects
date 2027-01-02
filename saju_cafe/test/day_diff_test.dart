import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('어제와 비교: 첫날은 없고, 다음 날부터 차이와 저장', () async {
    final s = CafeState()..earnedToday = 100;
    s.closeDay();
    expect(s.dayDiffMessage, isNull);

    s.nextDay();
    s.earnedToday = 140;
    s.closeDay();
    expect(s.lastDayDiff, 40);
    expect(s.dayDiffMessage, '어제보다 40냥 더 벌었어요');

    s.nextDay();
    s.earnedToday = 90;
    s.closeDay();
    expect(s.dayDiffMessage, '어제보다 50냥 덜 벌었어요');
    expect(CafeState.diffMessage(0), '어제와 똑같이 벌었어요');

    await s.save();
    final t = CafeState();
    expect(await t.load(), isTrue);
    expect(t.prevDayEarned, 90);
  });

  testWidgets('결산 화면에 어제와 비교 줄', (tester) async {
    final s = CafeState()..earnedToday = 60;
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-diff')), findsNothing);

    s.nextDay();
    s.earnedToday = 80;
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('어제보다 20냥 더 벌었어요'), findsOneWidget);
  });
}
