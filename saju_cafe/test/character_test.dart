import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:saju_cafe/pages/character_create_page.dart';
import 'package:saju_cafe/ui/panels.dart' show CoinStat;
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/controllers/character_controller.dart';
import 'package:saju_cafe/data/character_options.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/main.dart';
import 'package:saju_cafe/models/character_model.dart';
import 'package:saju_cafe/ui/character_sprite.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 화면 전환(0.3초 페이드)과 저장을 기다린다.
Future<void> settle(WidgetTester tester, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}


void main() {
  test('이름 글자 수는 보이는 글자 단위로 센다 (이모지 하나 = 1글자)', () {
    expect(CharacterController.validateName('담담👨‍👩‍👧별빛구슬'), isNull);
    expect(CharacterController.validateName('가나다라마바사아자'), isNotNull);
  });

  group('선택지 데이터', () {
    test('부위마다 성별별로 정확히 3개, id 는 겹치지 않는다', () {
      for (final g in Gender.values) {
        for (final part in PartType.values) {
          final opts = optionsFor(part, g);
          expect(opts.length, 3, reason: '${g.label} ${part.label}');
          expect(opts.map((o) => o.id).toSet().length, 3);
        }
      }
    });

    test('모든 그림은 16×24 캔버스 안에 있다', () {
      for (final g in Gender.values) {
        for (final part in PartType.values) {
          for (final o in optionsFor(part, g)) {
            for (final l in o.layers) {
              expect(l.y + l.rows.length <= kCharH, isTrue, reason: '${o.label} 세로');
              for (final r in l.rows) {
                expect(l.x + r.length <= kCharW, isTrue, reason: '${o.label} 가로');
              }
            }
          }
        }
      }
    });
  });

  group('캐릭터 컨트롤러', () {
    test('선택지를 고르면 모델이 바뀐다', () {
      final c = CharacterController();
      expect(c.state.pickOf(PartType.hair), 0);
      c.pick(PartType.hair, 2);
      c.pick(PartType.shoes, 1);
      expect(c.state.pickOf(PartType.hair), 2);
      expect(c.state.optionOf(PartType.shoes).label, '구두');
      c.pick(PartType.hair, 3); // 없는 번호는 무시
      expect(c.state.pickOf(PartType.hair), 2);
    });

    test('무작위는 성별·이름을 두고 부위를 바꾸며, 누를 때마다 모습이 달라진다', () {
      final c = CharacterController();
      c.selectGender(Gender.male);
      c.setName('담');
      final rng = Random(7);
      for (var i = 0; i < 30; i++) {
        final before = {for (final p in PartType.values) p: c.state.pickOf(p)};
        c.randomize(rng);
        final after = {for (final p in PartType.values) p: c.state.pickOf(p)};
        expect(after, isNot(equals(before)));
        expect(c.state.gender, Gender.male);
        expect(c.state.name, '담');
        for (final p in PartType.values) {
          expect(after[p], inInclusiveRange(0, optionsFor(p, Gender.male).length - 1));
        }
      }
    });

    testWidgets('만들기 화면의 무작위 단추를 누르면 미리보기가 바뀐다', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final c = CharacterController();
      await tester.pumpWidget(MaterialApp(home: CharacterCreatePage(controller: c, onDone: (_) {})));
      await tester.pump();
      CharacterView preview() => tester.widget<CharacterView>(find.byKey(const Key('char-preview')));
      final before = PartType.values.map((p) => preview().character.pickOf(p)).toList();
      await tester.tap(find.byKey(const Key('char-random')));
      await tester.pump();
      final after = PartType.values.map((p) => preview().character.pickOf(p)).toList();
      expect(after, isNot(equals(before)));
    });

    test('성별을 바꾸면 머리 선택지가 바뀐다', () {
      final c = CharacterController();
      expect(c.state.optionOf(PartType.hair).label, '긴 생머리');
      c.selectGender(Gender.male);
      expect(c.state.optionOf(PartType.hair).label, '짧은 머리');
    });

    test('이름 검사: 비었거나 너무 길면 거절', () {
      expect(CharacterController.validateName(''), isNotNull);
      expect(CharacterController.validateName('   '), isNotNull);
      expect(CharacterController.validateName('가나다라마바사아자'), isNotNull); // 9글자
      expect(CharacterController.validateName('가나다라마바사아'), isNull); // 8글자
    });

    test('이름이 비면 확인해도 저장하지 않는다', () async {
      SharedPreferences.setMockInitialValues({});
      final c = CharacterController();
      expect(await c.confirm(), isFalse);
      expect(c.nameError, '이름을 적어 주세요');
      expect(c.step, CharacterController.nameStep);
      final p = await SharedPreferences.getInstance();
      expect(p.getString(CafeState.saveKey), isNull);
    });

    test('확인하면 기존 저장본은 그대로 두고 캐릭터만 넣는다', () async {
      SharedPreferences.setMockInitialValues({
        CafeState.saveKey: '{"coins":777,"rep":1,"day":2,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0}]}',
      });
      final c = CharacterController()
        ..pick(PartType.top, 2)
        ..setName('  담이 ');
      expect(await c.confirm(), isTrue);
      final p = await SharedPreferences.getInstance();
      final j = jsonDecode(p.getString(CafeState.saveKey)!) as Map<String, dynamic>;
      expect(j['coins'], 777);
      expect(j['owner']['n'], '담이');
      expect(j['owner']['p']['top'], 'hanbok');
    });

    test('저장 형식을 다시 읽으면 같은 모습', () {
      final m = const CharacterModel(gender: Gender.male, name: '청운').withPick(PartType.bottom, 2).withPick(PartType.eyes, 1);
      final back = CharacterModel.fromJson(jsonDecode(jsonEncode(m.toJson())))!;
      expect(back.gender, Gender.male);
      expect(back.name, '청운');
      expect(back.optionOf(PartType.bottom).label, '한복 바지');
      expect(back.pickOf(PartType.eyes), 1);
    });
  });

  group('화면 흐름', () {
    testWidgets('캐릭터가 없으면 Start → 캐릭터 만들기 → 이름 넣고 시작하면 게임', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const SajuCafeApp());
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Start'));
      await settle(tester);
      expect(find.text('내 캐릭터 만들기'), findsOneWidget);
      expect(find.text('상점'), findsNothing);

      // 성별 → 남자, 미리보기가 바로 바뀐다
      await tester.tap(find.byKey(const Key('gender-male')));
      await tester.pump();
      CharacterView preview() => tester.widget<CharacterView>(find.byKey(const Key('char-preview')));
      expect(preview().character.gender, Gender.male);

      // 다음 → 얼굴형 3개 중 세 번째
      await tester.tap(find.byKey(const Key('char-next')));
      await tester.pump();
      expect(find.text('2/11  얼굴형'), findsOneWidget);
      expect(find.byKey(const Key('opt-face-2')), findsOneWidget);
      await tester.tap(find.byKey(const Key('opt-face-2')));
      await tester.pump();
      expect(preview().character.optionOf(PartType.face).label, '각진 얼굴');

      // 이름 단계로 바로 가서 빈 이름으로 확인 → 거절
      await tester.tap(find.byKey(const Key('step-10')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('char-confirm')));
      await tester.pump();
      expect(find.text('이름을 적어 주세요'), findsOneWidget);
      expect(find.text('내 캐릭터 만들기'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('name-field')), '담이');
      await tester.pump();
      expect(find.text('담이 사장님'), findsOneWidget);
      await tester.tap(find.byKey(const Key('char-confirm')));
      await settle(tester, 10);
      expect(find.text('상점'), findsOneWidget);
      expect(find.text('담이 사장님의 카페'), findsOneWidget);

      final p = await SharedPreferences.getInstance();
      final j = jsonDecode(p.getString(CafeState.saveKey)!) as Map<String, dynamic>;
      expect(j['owner']['n'], '담이');
      expect(j['owner']['g'], 'male');
      expect(j['owner']['p']['face'], 'square');
    });

    testWidgets('캐릭터가 저장돼 있으면 만들기 화면을 건너뛰고, 홈에 꾸미기 버튼이 있다', (tester) async {
      SharedPreferences.setMockInitialValues({
        CafeState.saveKey: '{"owner":{"g":"female","n":"담","p":{"hair":"bun"}}}',
      });
      await tester.pumpWidget(const SajuCafeApp());
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('home-edit-character')), findsOneWidget);
      expect(find.text('담 사장님, 첫 영업을 시작해 볼까요?'), findsOneWidget);
      await tester.tap(find.text('Start'));
      await settle(tester);
      expect(find.text('내 캐릭터 만들기'), findsNothing);
      expect(find.text('상점'), findsOneWidget);
    });

    testWidgets('홈의 캐릭터 꾸미기로 다시 고치면 저장되고 게임 저장본은 그대로', (tester) async {
      SharedPreferences.setMockInitialValues({
        CafeState.saveKey:
            '{"coins":500,"rep":10,"day":4,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0},{"l":1,"t":null}],"owner":{"g":"female","n":"담","p":{}}}',
      });
      await tester.pumpWidget(const SajuCafeApp());
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const Key('home-edit-character')));
      await settle(tester);
      expect(find.text('캐릭터 꾸미기'), findsWidgets);
      await tester.tap(find.byKey(const Key('step-6'))); // 상의
      await tester.pump();
      await tester.tap(find.byKey(const Key('opt-top-1')));
      await tester.tap(find.byKey(const Key('step-10')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('name-field')), '담담');
      await tester.tap(find.byKey(const Key('char-confirm')));
      await settle(tester);
      expect(find.text('Start'), findsOneWidget); // 홈으로 돌아옴
      expect(find.text('담담 사장님, 4일차 카페가 기다리고 있어요'), findsOneWidget);
      final p = await SharedPreferences.getInstance();
      final j = jsonDecode(p.getString(CafeState.saveKey)!) as Map<String, dynamic>;
      expect(j['coins'], 500);
      expect(j['owner']['p']['top'], 'hoodie');
    });
  });

  group('다듬기', () {
    testWidgets('꾸미기에서 닫기를 누르면 저장 없이 홈으로 돌아간다', (tester) async {
      const save = '{"coins":500,"rep":10,"day":4,"decor":0,"tut":true,"tellers":[{"n":"담비","s":null,"k":[1,1,1,1]}],"booths":[{"l":1,"t":0},{"l":1,"t":null}],"owner":{"g":"female","n":"담","p":{}}}';
      SharedPreferences.setMockInitialValues({CafeState.saveKey: save});
      await tester.pumpWidget(const SajuCafeApp());
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const Key('home-edit-character')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('step-6'))); // 상의
      await tester.pump();
      await tester.tap(find.byKey(const Key('opt-top-1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('char-close')));
      await settle(tester);
      expect(find.text('Start'), findsOneWidget);
      final p = await SharedPreferences.getInstance();
      expect(p.getString(CafeState.saveKey), save);
    });

    testWidgets('처음 만들 때는 닫기 단추가 없다', (tester) async {
      await tester.pumpWidget(MaterialApp(home: CharacterCreatePage(onDone: (_) {})));
      expect(find.byKey(const Key('char-close')), findsNothing);
    });

    testWidgets('키보드가 올라오면 미리보기가 작아지고 단계 단추가 숨는다', (tester) async {
      Widget page(double inset) => MaterialApp(
        home: Builder(
          builder: (ctx) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(viewInsets: EdgeInsets.only(bottom: inset)),
            child: CharacterCreatePage(onDone: (_) {}),
          ),
        ),
      );
      await tester.pumpWidget(page(0));
      expect(find.byKey(const Key('step-0')), findsOneWidget);
      expect(tester.widget<CharacterView>(find.byKey(const Key('char-preview'))).scale, 7);
      await tester.pumpWidget(page(336));
      expect(find.byKey(const Key('step-0')), findsNothing);
      expect(tester.widget<CharacterView>(find.byKey(const Key('char-preview'))).scale, 3);
    });

    testWidgets('냥이 늘면 위 숫자가 잠깐 커졌다 돌아온다', (tester) async {
      Widget stat(int c) => Directionality(textDirection: TextDirection.ltr, child: CoinStat(coins: c));
      double scale() => tester.widget<AnimatedScale>(find.byKey(const Key('hud-coins'))).scale;
      await tester.pumpWidget(stat(10));
      await tester.pumpWidget(stat(30));
      expect(scale(), 1.0);
      await tester.pump(const Duration(milliseconds: 460));
      expect(scale(), 1.3);
      await tester.pump(const Duration(milliseconds: 200));
      expect(scale(), 1.0);
    });
  });
}
