import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('역술가 자리: 앉아 있으면 N번 부스, 아니면 쉬는 중', () {
    final s = CafeState()..coins = 100000;
    expect(s.seatLabel(0), '1번 부스');
    // 빈 부스가 없을 때 고용하면 쉬는 중
    final full = s.booths.every((b) => b.tellerIndex != null);
    s.hire();
    final last = s.tellers.length - 1;
    expect(s.seatLabel(last), full ? '쉬는 중' : '${s.boothOf(last)! + 1}번 부스');
  });

  testWidgets('상점 역술가 줄에 자리가 보인다', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = CafeState();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Stack(children: [ShopPanel(state: s, onClose: () {}, onToast: (_) {})])),
    ));
    expect(find.textContaining('1번 부스 · 실력'), findsOneWidget);
  });
}
