import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('누적 손님: 상담마다 늘고, 저장했다 불러와도 남고, 새 게임이면 0', () async {
    SharedPreferences.setMockInitialValues({});
    final s = CafeState();
    s.earn(10, match: true);
    s.earn(10, match: false);
    s.nextDay();
    s.earn(10, match: false);
    expect(s.totalServed, 3);
    expect(s.servedToday, 1);
    await s.save();
    final t = CafeState();
    expect(await t.load(), isTrue);
    expect(t.totalServed, 3);
    await t.reset();
    expect(t.totalServed, 0);
  });

  testWidgets('홈 화면에 지금까지 다녀간 손님 수가 보이고, 없으면 숨긴다', (tester) async {
    SharedPreferences.setMockInitialValues({
      'saju_cafe_save_v1': '{"coins":500,"rep":10,"day":3,"total":42,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0},{"l":1,"t":null}]}',
    });
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('지금까지 손님 42명이 다녀갔어요'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SajuCafeApp(key: ValueKey('b')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('home-total')), findsNothing);
  });
}
