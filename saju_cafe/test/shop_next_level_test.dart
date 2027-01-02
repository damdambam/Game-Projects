import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('부스 속도와 인테리어 상담료가 지금 → 다음 단계로 보인다', () {
    expect(CafeState.boothSpeedLabel(1), '속도 ×1.00 → ×1.25');
    expect(CafeState.boothSpeedLabel(4), '속도 ×1.75 → ×2.00');
    expect(CafeState.boothSpeedLabel(5), '속도 ×2.00 · 최고 단계예요');
    expect(CafeState.decorLabelFor(0), '화분과 소품으로 꾸밉니다. 상담료 +0% → +10%');
    expect(CafeState.decorLabelFor(2), '화분과 소품으로 꾸밉니다. 상담료 +20% → +30%');
    expect(CafeState.decorLabelFor(5), '화분과 소품으로 꾸몄어요. 상담료 +50% · 최고 단계예요');
  });

  testWidgets('상점 부스·인테리어 줄에 다음 단계가 보인다', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = CafeState();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Stack(children: [ShopPanel(state: s, onClose: () {}, onToast: (_) {})])),
    ));
    expect(find.textContaining('상담료 +0% → +10%'), findsOneWidget);
    expect(find.textContaining('속도 ×1.00 → ×1.25'), findsWidgets);
  });
}
