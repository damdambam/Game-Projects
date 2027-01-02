import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('가장 많이 온 고민: 3명 이상일 때만, 같으면 앞 순서, 다음 날 지움', () {
    final s = CafeState();
    s.arrived(Worry.work);
    s.arrived(Worry.love);
    expect(s.topWorry, isNull);
    s.arrived(Worry.work);
    expect(s.topWorry, '가장 많이 온 고민: 직장 고민 2명');
    s.arrived(Worry.love);
    expect(s.topWorry, '가장 많이 온 고민: 연애 고민 2명');
    s.closeDay();
    s.nextDay();
    expect(s.topWorry, isNull);
  });

  testWidgets('결산 화면에 가장 많이 온 고민 표시', (tester) async {
    final s = CafeState();
    for (var i = 0; i < 3; i++) {
      s.arrived(Worry.health);
    }
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-top-worry')), findsOneWidget);
    expect(find.text('가장 많이 온 고민: 건강 고민 3명'), findsOneWidget);
  });
}
