import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('모은 별: 결산마다 더해지고, 저장했다 불러와도 남고, 새 게임이면 0', () async {
    SharedPreferences.setMockInitialValues({});
    final s = CafeState();
    s.earn(s.dayGoal, match: true); // 목표 달성 → 별 1개 이상
    s.closeDay();
    final first = s.lastStars;
    expect(first, greaterThan(0));
    expect(s.totalStars, first);
    s.nextDay();
    s.closeDay(); // 0냥 → 별 0개
    expect(s.totalStars, first);
    await s.save();
    final t = CafeState();
    expect(await t.load(), isTrue);
    expect(t.totalStars, first);
    await t.reset();
    expect(t.totalStars, 0);
  });

  testWidgets('홈 화면에 지금까지 모은 별이 보이고, 없으면 숨긴다', (tester) async {
    SharedPreferences.setMockInitialValues({
      'saju_cafe_save_v1': '{"coins":500,"rep":10,"day":3,"stars":7,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0},{"l":1,"t":null}]}',
    });
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('★ 지금까지 모은 별 7개'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SajuCafeApp(key: ValueKey('b')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('home-stars')), findsNothing);
  });
}
