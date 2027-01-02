import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('빈 부스가 있으면 바로 앉고, 없으면 쉬게 된다고 알려 준다', () {
    expect(CafeState.hireHintFor(free: 2, idle: 0, canBuild: true), '빈 부스 2개 · 바로 앉아요');
    expect(CafeState.hireHintFor(free: 0, idle: 0, canBuild: true), '빈 부스가 없어 쉬게 돼요 · 부스를 먼저 지어요');
    expect(CafeState.hireHintFor(free: 0, idle: 1, canBuild: true), '빈 부스가 없어 쉬게 돼요 · 부스를 먼저 지어요 (쉬는 역술가 1명)');
    expect(CafeState.hireHintFor(free: 0, idle: 2, canBuild: false), '빈 부스가 없어 쉬게 돼요 (쉬는 역술가 2명)');
  });

  testWidgets('상점 고용 줄에 빈 부스 안내가 붙는다', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = CafeState();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Stack(children: [ShopPanel(state: s, onClose: () {}, onToast: (_) {})])),
    ));
    expect(find.textContaining(s.hireHint), findsOneWidget);
    expect(s.hireHint.contains('빈 부스'), isTrue);
  });
}
