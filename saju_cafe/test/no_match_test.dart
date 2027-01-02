import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';
import 'package:saju_cafe/game/state.dart';

void main() {
  test('딱 맞는 역술가 알림: 앉은 사람이 맞으면 없음, 쉬는 사람이 맞으면 바꾸기, 아무도 없으면 고용·훈련', () {
    final s = CafeState();
    // 처음 역술가(만능 Lv1)는 어떤 고민에도 딱 맞지 않는다.
    expect(s.noMatchHintFor(Worry.love), '연애 고민에 딱 맞는 역술가가 없어요 · 상점에서 고용하거나 훈련해요');
    // 쉬는 연애 전문 역술가가 있으면 자리를 바꾸라고 한다.
    s.tellers.add(Teller(name: '청운', specialty: Worry.love, skills: [2, 1, 1, 1]));
    expect(s.noMatchHintFor(Worry.love), '청운 님이 연애 고민을 잘해요 · 부스를 길게 눌러 앉혀요');
    // 그 역술가가 앉으면 알림이 없다.
    s.booths[1].tellerIndex = 1;
    expect(s.noMatchHintFor(Worry.love), isNull);
    // 앉은 역술가가 아무도 없으면 알림이 없다.
    for (final b in s.booths) {
      b.tellerIndex = null;
    }
    expect(s.noMatchHintFor(Worry.money), isNull);
  });

  test('손님을 고르면 딱 맞는 역술가 알림은 하루에 한 번만 뜬다', () async {
    final game = SajuGame(CafeState()..tutorialDone = true);
    final toasts = <String>[];
    game.onToast = toasts.add;
    await game.onLoad();
    final a = CustomerComponent(worry: Worry.money, outfit: 0, seat: 0);
    final b = CustomerComponent(worry: Worry.work, outfit: 0, seat: 1);
    game.selectCustomer(a);
    game.selectCustomer(b);
    expect(toasts.where((t) => t.contains('딱 맞는 역술가가 없어요')).length, 1);
    expect(toasts.first, startsWith('재물 고민'));
  });
}
