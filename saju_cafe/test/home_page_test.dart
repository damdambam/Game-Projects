import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/app_brand.dart';
import 'package:saju_cafe/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('앱을 열면 홈 화면과 Start 버튼이 먼저 뜬다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(AppBrand.title), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('상점'), findsNothing); // 아직 게임 화면이 아니다
    expect(find.text('처음 오셨군요! 카페 문을 열어 볼까요?'), findsOneWidget);
    expect(find.byKey(const Key('home-owner')), findsNothing); // 캐릭터가 없으면 주인 그림도 없다
  });

  testWidgets('캐릭터가 있으면 홈 화면에 주인 그림과 이름이 보인다', (tester) async {
    SharedPreferences.setMockInitialValues({'saju_cafe_save_v1': '{"owner":{"g":"male","n":"담","p":{}}}'});
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('home-owner')), findsOneWidget);
    expect(find.text('담 사장님, 첫 영업을 시작해 볼까요?'), findsOneWidget);
  });

  testWidgets('캐릭터가 있으면 Start 를 누르면 게임 화면으로 넘어간다', (tester) async {
    SharedPreferences.setMockInitialValues({'saju_cafe_save_v1': '{"owner":{"g":"female","n":"담","p":{}}}'});
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Start'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Start'), findsNothing);
    expect(find.text('상점'), findsOneWidget);
  });

  testWidgets('저장된 게임이 있으면 몇 일차인지 알려 준다', (tester) async {
    SharedPreferences.setMockInitialValues({
      'saju_cafe_save_v1': '{"coins":500,"rep":10,"day":4,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0},{"l":1,"t":null}]}',
    });
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('4일차 카페가 기다리고 있어요'), findsOneWidget);
  });

  testWidgets('하루 최고 기록이 있으면 홈 화면에 보인다', (tester) async {
    SharedPreferences.setMockInitialValues({
      'saju_cafe_save_v1': '{"coins":500,"rep":10,"day":3,"best":245,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0},{"l":1,"t":null}]}',
    });
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('home-best')), findsOneWidget);
    expect(find.text('★ 하루 최고 수입 245냥'), findsOneWidget);
  });

  testWidgets('최고 기록이 없으면 기록 줄을 숨긴다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('home-best')), findsNothing);
  });
}
