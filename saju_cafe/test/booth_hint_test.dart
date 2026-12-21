import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';
import 'package:saju_cafe/game/state.dart';

void main() {
  test('부스 표시: 손님을 고르고 비어 있는 역술가 부스만, 딱 맞으면 분홍', () {
    BoothHighlight h({bool sel = true, bool teller = true, bool busy = false, bool match = false}) =>
        BoothComponent.highlightFor(selected: sel, hasTeller: teller, busy: busy, match: match);
    expect(h(sel: false), BoothHighlight.none);
    expect(h(teller: false), BoothHighlight.none);
    expect(h(busy: true, match: true), BoothHighlight.none);
    expect(h(), BoothHighlight.free);
    expect(h(match: true), BoothHighlight.match);
  });

  test('딱 맞음 판단: 전문 분야이거나 실력 3 이상', () {
    final s = CafeState();
    final love = Teller(name: 'a', specialty: Worry.love, skills: [2, 1, 1, 1]);
    expect(s.isMatch(love, Worry.love), true);
    expect(s.isMatch(love, Worry.money), false);
    final all = Teller(name: 'b', specialty: null, skills: [3, 3, 3, 3]);
    expect(s.isMatch(all, Worry.health), true);
  });
}
