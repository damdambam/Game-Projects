import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _save =
    '{"coins":50,"rep":0,"day":1,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0}],"owner":{"g":"female","n":"담비","p":{}}}';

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
  testWidgets('쉬기 버튼을 누르면 쉬기 창이 뜨고, 계속하기로 닫힌다', (tester) async {
    await _openGame(tester);
    expect(find.text('잠깐 쉬는 중'), findsNothing);
    await tester.tap(find.byKey(const Key('pause-button')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('잠깐 쉬는 중'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pause-resume')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('잠깐 쉬는 중'), findsNothing);
  });

  testWidgets('앱이 뒤로 가면 저절로 쉬기 창이 뜬다', (tester) async {
    await _openGame(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(milliseconds: 100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('잠깐 쉬는 중'), findsOneWidget);
  });

  testWidgets('쉬는 동안에는 하루가 끝나지 않는다', (tester) async {
    await _openGame(tester);
    await tester.tap(find.byKey(const Key('pause-button')));
    for (var i = 0; i < 1000; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('다음 날 문 열기'), findsNothing);
    await tester.tap(find.byKey(const Key('pause-resume')));
    for (var i = 0; i < 1000; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('다음 날 문 열기'), findsOneWidget);
  });

  testWidgets('상점이 열려 있을 때는 앱이 뒤로 가도 쉬기 창을 겹쳐 띄우지 않는다', (tester) async {
    await _openGame(tester);
    await tester.tap(find.text('상점'));
    await tester.pump(const Duration(milliseconds: 100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(milliseconds: 100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('잠깐 쉬는 중'), findsNothing);
    expect(find.text('닫고 영업하기'), findsOneWidget);
  });
}
