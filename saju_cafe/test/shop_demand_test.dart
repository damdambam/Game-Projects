import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('전문 역술가만, 오늘 그 고민 손님이 왔을 때만 표시', () {
    final love = Teller(name: '가', specialty: Worry.love, skills: [3, 1, 1, 1]);
    final all = Teller(name: '나', specialty: null, skills: [1, 1, 1, 1]);
    expect(CafeState.demandLabelFor(love, {}), isNull);
    expect(CafeState.demandLabelFor(love, {Worry.money: 2}), isNull);
    expect(CafeState.demandLabelFor(love, {Worry.love: 3}), '오늘 연애 손님 3명');
    expect(CafeState.demandLabelFor(all, {Worry.love: 3}), isNull);
  });

  testWidgets('상점 역술가 줄에 오늘 손님 수가 붙는다', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = CafeState();
    s.tellers.add(Teller(name: '연희', specialty: Worry.love, skills: [3, 1, 1, 1]));
    s.arrived(Worry.love);
    s.arrived(Worry.love);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Stack(children: [ShopPanel(state: s, onClose: () {}, onToast: (_) {})])),
    ));
    expect(find.textContaining('오늘 연애 손님 2명'), findsOneWidget);
  });
}
