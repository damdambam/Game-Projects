import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('평판이 높을수록 내일 손님 간격이 짧아진다', () {
    final a = CafeState();
    a.closeDay();
    final b = CafeState()..rep = 50;
    b.closeDay();
    expect(CafeState.spawnIntervalFor(0, 2), closeTo(6.85, 0.001));
    expect(CafeState.spawnIntervalFor(500, 30), 2.0);
    expect(a.repHint, contains('초마다'));
    expect(b.spawnInterval, lessThan(a.spawnInterval));
  });

  testWidgets('결산 화면 평판 줄 아래 내일 손님 간격이 보인다', (tester) async {
    final s = CafeState()..earnedToday = 40;
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-rep')), findsOneWidget);
    expect(find.textContaining('내일은 약'), findsOneWidget);
  });
}
