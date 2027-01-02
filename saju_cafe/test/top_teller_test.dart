import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('오늘의 역술가: 가장 많이 받은 사람, 한 명뿐이면 없음, 다음 날 지움', () {
    final s = CafeState();
    s.tellers = [
      Teller(name: '담비', specialty: null, skills: [1, 1, 1, 1]),
      Teller(name: '도화', specialty: Worry.values.first, skills: [1, 1, 1, 1]),
    ];
    s.earn(10, match: true, tellerIndex: 0);
    expect(s.topTeller, isNull);
    s.earn(10, match: true, tellerIndex: 1);
    expect(s.topTeller, '오늘의 역술가: 담비 님 · 손님 1명'); // 같으면 먼저 고용한 쪽
    s.earn(10, match: false, tellerIndex: 1);
    expect(s.topTeller, '오늘의 역술가: 도화 님 · 손님 2명');
    s.closeDay();
    s.nextDay();
    expect(s.topTeller, isNull);
  });

  testWidgets('결산 화면에 오늘의 역술가 표시', (tester) async {
    final s = CafeState();
    s.tellers = [
      Teller(name: '담비', specialty: null, skills: [1, 1, 1, 1]),
      Teller(name: '도화', specialty: Worry.values.first, skills: [1, 1, 1, 1]),
    ];
    s.earn(10, match: true, tellerIndex: 1);
    s.earn(10, match: true, tellerIndex: 1);
    s.earn(10, match: true, tellerIndex: 0);
    s.closeDay();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(children: [DaySummary(state: s, onNext: () {})]))));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('summary-top-teller')), findsOneWidget);
    expect(find.text('오늘의 역술가: 도화 님 · 손님 2명'), findsOneWidget);
  });
}
