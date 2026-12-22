import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('모자란 돈: 값보다 적으면 차이, 넉넉하면 0', () {
    expect(CafeState.shortBy(30, 80), 50);
    expect(CafeState.shortBy(80, 80), 0);
    expect(CafeState.shortBy(200, 80), 0);
  });

  Future<void> pumpShop(WidgetTester tester, CafeState s) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Stack(children: [ShopPanel(state: s, onClose: () {}, onToast: (_) {})]),
      ),
    ));
  }

  testWidgets('상점: 가진 돈을 보여 주고, 못 사는 줄엔 N냥 더', (tester) async {
    final s = CafeState()..coins = 30;
    await pumpShop(tester, s);
    expect(find.text('가진 돈 30냥'), findsOneWidget);
    // 고용 80냥 → 50냥 더
    expect(find.text('50냥 더'), findsOneWidget);
    expect(find.byKey(const Key('shop-short')), findsWidgets);
    s.coins = 100000;
    s.touch();
    await tester.pump();
    expect(find.text('가진 돈 100000냥'), findsOneWidget);
    expect(find.byKey(const Key('shop-short')), findsNothing);
  });
}
