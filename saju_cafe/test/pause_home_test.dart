import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _save =
    '{"coins":50,"rep":0,"day":2,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0}],"owner":{"g":"female","n":"담비","p":{}}}';

Future<void> _openGame(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'saju_cafe_save_v1': _save});
  await tester.pumpWidget(const SajuCafeApp());
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(find.text('Start'));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('쉬기 창에 홈으로 단추와 안내가 있다', (tester) async {
    await _openGame(tester);
    await tester.tap(find.byKey(const Key('pause-button')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('pause-home')), findsOneWidget);
    expect(find.byKey(const Key('pause-home-note')), findsOneWidget);
  });

  testWidgets('홈으로를 누르면 홈 화면으로 돌아가고 저장본은 그대로다', (tester) async {
    await _openGame(tester);
    await tester.tap(find.byKey(const Key('pause-button')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('pause-home')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('home-start')), findsOneWidget);
    expect(find.text('잠깐 쉬는 중'), findsNothing);
    final p = await SharedPreferences.getInstance();
    expect(p.getString('saju_cafe_save_v1'), contains('"day":2'));
    // 다시 Start 하면 게임으로 바로 들어간다(캐릭터가 저장돼 있으니까).
    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('pause-button')), findsOneWidget);
  });
}
