import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';
import 'package:saju_cafe/game/state.dart';

void main() {
  test('대기석 이름표 문구', () {
    expect(SajuGame.seatsLabel(0, 5), '대기석 0/5');
    expect(SajuGame.seatsLabel(3, 5), '대기석 3/5');
  });

  test('손님이 들어오고 나가면 찬 자리 수가 바뀐다', () async {
    final game = SajuGame(CafeState());
    await game.onLoad();
    expect(game.seatsFilled, 0);
    game.spawn();
    game.spawn();
    expect(game.seatsFilled, 2);
    game.waiting[0] = null;
    expect(game.seatsFilled, 1);
    for (var i = 0; i < 6; i++) {
      game.spawn();
    }
    expect(game.seatsFilled, 5);
    expect(game.seatsFull, isTrue);
  });
}
