import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/main.dart';
import 'package:saju_cafe/models/home_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('저장된 날이 있으면 가진 돈과 그날 목표를 한 줄로 만든다', () {
    expect(const HomeModel(savedDay: 4, savedCoins: 500).todayHint, '가진 돈 500냥 · 오늘 목표 283냥');
    expect(const HomeModel().todayHint, isNull);
    expect(const HomeModel(savedDay: 2).todayHint, isNull);
  });

  testWidgets('홈 화면에 가진 돈과 오늘 목표가 보이고, 새 게임이면 숨긴다', (tester) async {
    SharedPreferences.setMockInitialValues({
      'saju_cafe_save_v1': '{"coins":500,"rep":10,"day":4,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0},{"l":1,"t":null}]}',
    });
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('home-today')), findsOneWidget);
    expect(find.text('가진 돈 500냥 · 오늘 목표 283냥'), findsOneWidget);

    SharedPreferences.setMockInitialValues({'saju_cafe_save_v1': '{"owner":{"g":"male","n":"담","p":{}}}'});
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('home-today')), findsNothing);
  });
}
