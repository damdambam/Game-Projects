import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('만능 역술가는 실력 3까지 남은 훈련 횟수를 알려 준다', () {
    final t = Teller(name: '담비', specialty: null, skills: [1, 1, 1, 1]);
    expect(CafeState.trainHintFor(t), '훈련 2번이면 모든 고민이 딱 맞아요');
    t.train();
    expect(CafeState.trainHintFor(t), '훈련 1번이면 모든 고민이 딱 맞아요');
    t.train();
    expect(CafeState.trainHintFor(t), isNull);
    final spec = Teller(name: '별이', specialty: Worry.values.first, skills: [3, 1, 1, 1]);
    expect(CafeState.trainHintFor(spec), isNull);
  });

  testWidgets('상점 역술가 줄에 훈련 안내가 보인다', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = CafeState();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Stack(children: [ShopPanel(state: s, onClose: () {}, onToast: (_) {})])),
    ));
    expect(find.textContaining('훈련 2번이면 모든 고민이 딱 맞아요'), findsOneWidget);
  });
}
