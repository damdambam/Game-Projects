import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpAt(WidgetTester tester, double width, CafeState s) async {
  tester.view.physicalSize = Size(width, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: Hud(state: s))));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('폭 320 폰에서 냥이 여섯 자리·평판 세 자리·99일차여도 위 막대가 넘치지 않음', (tester) async {
    final s = CafeState()
      ..coins = 999999
      ..rep = 999
      ..day = 99;
    await _pumpAt(tester, 320, s);
    expect(tester.takeException(), isNull);
    expect(find.text('999999'), findsOneWidget);
    expect(find.text('99일차'), findsOneWidget);
    // 냥·평판 묶음은 남는 폭 안에 들어간다.
    final stats = tester.getRect(find.byKey(const Key('hud-stats')));
    expect(stats.right, lessThanOrEqualTo(320));
  });

  testWidgets('넓은 폰(393)에서 작은 숫자는 줄이지 않고 그대로', (tester) async {
    final s = CafeState()..coins = 120;
    await _pumpAt(tester, 393, s);
    expect(tester.takeException(), isNull);
    final coinsSize = tester.getSize(find.text('120'));
    final s2 = CafeState()..coins = 120;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: CoinStat(coins: s2.coins)))));
    expect(tester.getSize(find.text('120')), coinsSize);
  });
}
