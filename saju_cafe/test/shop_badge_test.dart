import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('살 수 있는 것: 돈이 가장 싼 값 이상이면 true', () {
    final s = CafeState()..coins = 0;
    expect(s.canBuySomething, isFalse);
    // 시작 상태에서 가장 싼 건 1번 부스 업그레이드(60냥)·훈련(50냥) 중 훈련 50냥
    s.coins = 49;
    expect(s.canBuySomething, isFalse);
    s.coins = 50;
    expect(s.cheapestAffordable, 50);
    expect(s.canBuySomething, isTrue);
  });

  test('다 최대로 올린 것은 값에서 뺀다', () {
    final s = CafeState()..coins = 100;
    for (final b in s.booths) {
      b.level = 5;
    }
    s.tellers.first.skills.fillRange(0, 4, 5);
    s.decor = 5;
    // 남은 건 고용(80)·부스 짓기(300) → 100냥이면 고용만
    expect(s.cheapestAffordable, 80);
    s.coins = 79;
    expect(s.canBuySomething, isFalse);
  });

  testWidgets('상점 단추: 돈이 모자라면 표시 없음, 생기면 빨간 표시', (tester) async {
    final s = CafeState()..coins = 10;
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(children: [Expanded(child: ShopButton(state: s, onTap: () => taps++))]),
          ),
        ),
      ),
    ));
    expect(find.byKey(const Key('shop-badge')), findsNothing);
    s.coins = 500;
    s.touch();
    await tester.pump();
    expect(find.byKey(const Key('shop-badge')), findsOneWidget);
    await tester.tap(find.byKey(const Key('shop-button')));
    expect(taps, 1);
    // 단추가 줄 너비를 다 차지한다
    expect(tester.getSize(find.byKey(const Key('shop-button'))).width, greaterThan(300));
  });
}
