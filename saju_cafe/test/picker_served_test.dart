import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('오늘 받은 손님 수 표시 문구: 0명이면 없음, 다음 날 지움', () {
    final s = CafeState();
    expect(s.servedTodayLabel(0), isNull);
    s.earn(10, match: true, tellerIndex: 0);
    s.earn(10, match: false, tellerIndex: 0);
    expect(s.servedTodayLabel(0), '오늘 손님 2명');
    s.closeDay();
    s.nextDay();
    expect(s.servedTodayLabel(0), isNull);
  });

  testWidgets('역술가 고르기 창에 오늘 손님 수가 보임', (tester) async {
    final s = CafeState();
    s.tellers = [
      Teller(name: '담비', specialty: null, skills: [1, 1, 1, 1]),
      Teller(name: '도화', specialty: Worry.values.first, skills: [1, 1, 1, 1]),
    ];
    s.earn(10, match: true, tellerIndex: 1);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Stack(children: [TellerPicker(state: s, booth: 1, busy: (_) => false, onClose: () {})]),
      ),
    ));
    expect(find.byKey(const Key('picker-served-1')), findsOneWidget);
    expect(find.text('오늘 손님 1명'), findsOneWidget);
    expect(find.byKey(const Key('picker-served-0')), findsNothing);
  });
}
