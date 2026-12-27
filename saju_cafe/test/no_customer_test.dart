import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';
import 'package:saju_cafe/game/state.dart';

void main() {
  test('기다리는 손님이 없을 때 빈 부스 알림 문구', () {
    expect(SajuGame.noCustomerHint, '기다리는 손님이 없어요 · 손님이 오면 이 부스를 눌러요');
  });

  test('손님이 없을 때 빈 부스를 누르면 알림이 뜬다', () async {
    final game = SajuGame(CafeState());
    final toasts = <String>[];
    game.onToast = toasts.add;
    await game.onLoad();
    expect(game.state.booths, isNotEmpty);
    expect(game.state.booths.first.tellerIndex, isNotNull);
    game.tapBooth(0);
    expect(toasts, contains(SajuGame.noCustomerHint));
  });
}
