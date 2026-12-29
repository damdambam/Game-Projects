import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';
import 'package:saju_cafe/game/state.dart';

void main() {
  test('대기석 꽉 참 알림 문구', () {
    expect(SajuGame.seatsFullHint, '대기석이 꽉 찼어요 · 손님을 부스로 보내야 새 손님이 들어와요');
  });

  test('다섯 번째 손님이 앉으면 하루 한 번만 알림이 뜬다', () async {
    final game = SajuGame(CafeState());
    final toasts = <String>[];
    game.onToast = toasts.add;
    await game.onLoad();
    for (var i = 0; i < 4; i++) {
      game.spawn();
    }
    expect(game.seatsFull, isFalse);
    expect(toasts, isNot(contains(SajuGame.seatsFullHint)));
    game.spawn();
    expect(game.seatsFull, isTrue);
    expect(toasts.where((t) => t == SajuGame.seatsFullHint).length, 1);
    // 자리가 하나 비었다가 다시 차도 같은 날엔 또 뜨지 않는다.
    game.waiting[0] = null;
    game.spawn();
    expect(game.seatsFull, isTrue);
    expect(toasts.where((t) => t == SajuGame.seatsFullHint).length, 1);
  });
}
