import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('게임 화면이 뜨고 영업이 진행된다', (tester) async {
    // 캐릭터만 만들고 아직 영업한 적 없는 저장본 = 새 게임
    SharedPreferences.setMockInitialValues({'saju_cafe_save_v1': '{"owner":{"g":"male","n":"담","p":{}}}'});
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('영업 시작'), findsOneWidget);
    await tester.tap(find.text('영업 시작'));
    for (var i = 0; i < 200; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('상점'), findsOneWidget);
    await tester.tap(find.text('상점'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('닫고 영업하기'), findsOneWidget);
    await tester.tap(find.text('닫고 영업하기'));
    for (var i = 0; i < 800; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('다음 날 문 열기'), findsOneWidget);
  });

  testWidgets('3일차: 새 손님 종류가 와도 영업이 끝까지 돈다', (tester) async {
    SharedPreferences.setMockInitialValues({
      'saju_cafe_save_v1': '{"coins":500,"rep":10,"day":3,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0},{"l":1,"t":null}],"owner":{"g":"female","n":"담비","p":{}}}',
    });
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    if (find.text('영업 시작').evaluate().isNotEmpty) {
      await tester.tap(find.text('영업 시작'));
    }
    for (var i = 0; i < 1000; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('다음 날 문 열기'), findsOneWidget);
  });

  testWidgets('상점의 자리 버튼으로 역술가를 바꾼다', (tester) async {
    SharedPreferences.setMockInitialValues({
      'saju_cafe_save_v1': '{"coins":50,"rep":0,"day":1,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]},{"n":"도화","s":0,"k":[2,1,1,1]}],"booths":[{"l":1,"t":0},{"l":1,"t":null}],"owner":{"g":"female","n":"담비","p":{}}}',
    });
    await tester.pumpWidget(const SajuCafeApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('상점'));
    await tester.pump(const Duration(milliseconds: 100));
    // 못 사는 줄마다 'N냥 더'가 붙어 줄이 길어졌으니, 자리 버튼이 보이게 내린다.
    await tester.ensureVisible(find.text('자리').first);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('자리').first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('1번 부스에 앉힐 역술가'), findsOneWidget);
    expect(find.text('앉히기'), findsOneWidget);
    await tester.tap(find.text('앉히기'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('1번 부스에 앉힐 역술가'), findsNothing);
    expect(find.textContaining('도화 · 속도'), findsOneWidget);
    // 자리를 바꾸면 알림이 뜬다(쉬던 도화가 1번에 앉고 담비는 쉼).
    expect(find.text('도화 님이 1번 부스에 앉았어요 · 담비 님은 쉬어요'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}
