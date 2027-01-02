# 사주 카페 경영기 — PROGRESS

## 이어받는 법 (매 교대 시작)
작업용 컴퓨터가 매번 새로 만들어지고 /mnt/project-files 가 없다(2026-12-15 18시 교대에서 확인). 그래서:
1. 프로젝트 메모 `/channel_private/saju-cafe-progress.md` 를 읽는다 (이 파일의 사본).
2. 게시물(artifact)의 `src-bundle.json` 을 mcp__claude-artifacts__read_file 로 읽어 파일로 저장하고
   `python3 -I tools/bundle_source.py unpack /home/user/saju-cafe/src-bundle.json /home/user/saju-cafe` 로 소스를 되살린다. (대상·원본 둘 다 절대경로! 상대경로면 아무것도 안 풀림)
   (bundle_source.py 자체도 번들 안에 있음: tools/bundle_source.py 항목의 content 를 먼저 꺼내 쓰면 된다)
3. Flutter SDK 설치 (압축 푼 뒤 `git config --global --add safe.directory '*'` 필요): releases_linux.json 의 current stable (2026-12-15: 3.50.3) → /home/user/sdk/flutter
4. 빠진 바이너리(안드로이드 아이콘 png 등)는 `cd app && flutter create --org com.askdamby --project-name saju_cafe --platforms web,android .` 로 채운다(기존 파일은 유지됨).
5. 글꼴: `sh tools/get_font.sh /home/user/saju-cafe/app`
6. `cd app && flutter pub get && flutter analyze && flutter test`
7. 빌드: `flutter build web --release --no-web-resources-cdn --base-href /` 후 build/web/index.html 의 `<base href="/">` 삭제.
8. 게시 폴더: index.html flutter_bootstrap.js flutter.js main.dart.js manifest.json version.json favicon.png icons/ assets/ canvaskit/canvaskit.{js,wasm} canvaskit/chromium/canvaskit.{js,wasm} + src-bundle.json
   (`python3 tools/bundle_source.py pack app PROGRESS.md publish/src-bundle.json`)
9. publish_files 로 같은 slug 에 다시 게시(base_version 은 get_artifact 로). 새 artifact 만들지 말 것.

## 게시물
- slug: 9dbdf449-aaf9-44d9-82fc-19a4829701ad
- url: https://claude.ai/artifact/LUmCUiHRQ49Wws5yRrpnJQ
- live version: get_artifact 로 확인 (첫 게시 1797326465-d667, 12/15 18시 교대)
- 게시 가능한 확장자만 올릴 것: .bin, .frag, NOTICES 는 거절되므로 빼고 올린다(웹은 AssetManifest.bin.json 만 씀).

## 완료
- 12/15 18시 교대: 디자인 문서(docs/design.md), Flutter 3.50.3 + Flame 1.38 프로젝트, 핵심 루프 동작
  - 손님 등장 → 대기석(5석) → 손님/부스 탭으로 배정 → 상담 진행 막대 → 상담료·평판, 인내심 다 되면 화내고 나감
  - 상점: 역술가 고용, 부스 짓기(최대 6), 부스 업그레이드, 역술가 훈련, 인테리어(화분 표시)
  - 하루 90초, 하루 결산 창, 다음 날
  - 저장/불러오기(shared_preferences), 첫 실행 도움말
  - 도트 그림 전부 코드로 직접 그림, 갈무리11 글꼴 서브셋 포함
  - 단위 테스트 3개 + 화면 연기 테스트 1개 통과, flutter analyze 깨끗

- 12/15 21시 교대: 하루 목표 수입(100+70×(날짜−1)), 상단 목표 막대, 결산 별 3개(달성/1.5배/화난 손님 0) + 별 보너스(별당 목표 20%, 평판 +별 수),
  날짜별 난이도(손님 간격 −0.15초/일, 인내심 −0.5초/일), 첫 상담까지 노란 도트 화살표 튜토리얼(저장됨). 테스트 7개 통과. 게시 완료.

- 12/16 00시 교대: 손님 종류 4가지(CustomerType: 일반/학생/직장인/할머니). 2일차 학생·직장인, 3일차 할머니 등장(첫날 안내 토스트).
  종류별 고민 비율, 참을성(×0.8/×0.85/×1.4), 상담료(×0.8/×1.3/×1.1), 걸음(×1.2/×1.1/×0.6). 도트 3종(교복+가방, 정장+넥타이+서류가방, 은발 쪽머리+지팡이) 각 2색×2프레임.
  걸을 때 한 칸 통통, 상담 중 수정 구슬 보라빛+십자 반짝이. 도움말에 손님 종류 설명. 테스트 10개 통과(3일차 영업 연기 테스트 추가). 게시 완료.

- 12/16 03시 교대: 역술가 자리 바꾸기(부스 길게 누르기, 상점 부스 줄 '자리' 버튼, 역술가 없는 부스 탭 시 쉬는 역술가 있으면 고르기 창).
  다른 부스 역술가 고르면 서로 교체, 상담 중 부스는 잠금. 상담 끝 도트 동전 튀기(CoinBurst), 결산 별 하나씩 '쿵' 애니메이션(StarRow).
  고용했는데 빈 부스 없으면 안내 토스트, 도움말 1줄. 테스트 14개 통과. 게시 완료.

- 12/16 08시 교대: 손님 올 때 문 위 도트 종 흔들림+'딸랑'(DoorBell), 하루 끝 '영업 끝' 나무 간판이 떨어져 통 튀고 1.2초 뒤 결산 창(ClosedSign). 테스트 16개 통과, 게시. 아침 소식 게시.

- 12/16 18시 교대: 홈(타이틀) 화면 추가. 앱을 열면 밤하늘 도트 별+둥실 수정 구슬, 제목·부제, "Start" 버튼 → 게임 화면(pushReplacement, 페이드).
  damdap-mvc 구조: lib/models/home_model.dart, services/home_service.dart(저장본 일차 읽기), controllers/home_controller.dart, pages/home_page.dart.
  이름·색은 lib/app_brand.dart 한 곳. CafeState._saveKey → saveKey(공개). 테스트 3개 추가(test/home_page_test.dart), 기존 스모크 테스트는 Start 누르고 시작. 19개 통과. 게시.
  GitHub: Game-Projects 를 clone 은 됐지만 push 는 git proxy 가 거절(403: "damdambam/Game-Projects is not in this session's authorized repository set"). 루틴 세션의 소스(sources)에 저장소가 없어서임 — 사용자 GitHub 앱 설정 문제가 아닐 수 있음. 커밋 내용: 저장소 루트에 saju_cafe/ 폴더(app 내용 + tools/ + README.md), build/.dart_tool/.idea/iml 제외, 글꼴 ttf 포함.

- 12/17 18시 교대: 캐릭터 만들기·꾸미기 화면 완성(사용자 요청). 홈 → Start → (캐릭터 없으면) 캐릭터 만들기 → 게임. 캐릭터 있으면 바로 게임, 홈에 '캐릭터 꾸미기'.
  성별(여/남) → 얼굴형·눈·코·입술·머리·상의·하의·신발·액세서리 각 3개 → 이름(1~8글자, 빈 이름 거절). 위 단계 단추로 아무 부위나 이동, 큰 미리보기 + 카드마다 작은 미리보기.
  파일: lib/data/character_options.dart(선택지 데이터, 16×24 도트 층), models/character_model.dart, services/character_service.dart(저장본 'owner' 칸, id 로 저장), controllers/character_controller.dart, pages/character_create_page.dart, ui/character_sprite.dart(paintCharacter, CharacterView).
  게임: CafeState.owner, 캐릭터만 있는 저장본=새 게임. 위 막대 "OO 사장님의 카페"+작은 캐릭터, 카페 위쪽 가운데 카운터 뒤 주인(OwnerComponent, 이름 표시). v0.3. 테스트 30개 통과(test/character_test.dart 11개). 게시.

- 12/17 21:37 교대(다듬기): 동전이 튄 뒤 위 '냥' 숫자 쪽으로 빨려 올라감(CoinBurst 0.4초부터 제곱 곡선, life 0.88, coinTarget (16,-6)), HUD '냥' 숫자가 0.45초 뒤 잠깐 1.3배(CoinStat, Timer 는 dispose 에서 취소). 캐릭터 이름 단계에서 키보드가 뜨면 미리보기 작게·단계 단추 숨김(키보드 높이는 Scaffold 바깥 context 에서 읽음), 카드·단추 HitTestBehavior.opaque. 테스트 33개 통과(effects 1개, character 2개 추가). decisions.md 4줄.

- 12/18 00:37 교대(밸런스): 손님 흐름 시뮬레이션(파이썬, 게임 밖; 200판×10일, 반응 1.5초/3초 플레이어)으로 확인 → 3~4일차 고비(느린 플레이어 4일차 실패 74%). 하루 목표를 100+55n+2n²(n=날짜−1)로 바꿈(3일차 218, 4일차 283, 10일차 757). CafeState.goalForDay 추가, 결산 화면 '내일 목표 N냥' 실제 숫자. design.md·decisions.md 갱신. 테스트 33개 통과.
  관찰(바꾸지 않음): 7일차 이후 수입이 약 700~780냥에서 멈춤 — 손님 간격 하한 2초+대기석 5칸이 손님 수를 묶음. 기획 문서 방향이 나오면 다룰 것.

- 12/18 03:37 교대(다듬기): 카페 주인 도트를 Picture 로 한 번 그려 두고 재사용(OwnerComponent, 캐릭터 바뀌면 다시 그림), 손님이 딱 맞는 상담을 받으면 주인이 '♪'와 0.6초 폴짝(SajuGame.owner.cheer()), 이름 글자 수를 보이는 글자(characters) 단위로 검사. 테스트 35개 통과. decisions.md 3줄.

- 12/19 03:37 교대(다듬기): 캐릭터 꾸미기(홈에서 들어갈 때만) 제목 줄 오른쪽 '닫기' 단추(key char-close, CharacterCreatePage.onCancel) — 저장 없이 홈으로. 처음 만들 때는 없음. 테스트 +2, 총 44개 통과. decisions.md 1줄. main.dart.js·src-bundle.json patch 게시.

- 12/19 21:37 교대(다듬기): 상점에서 지금 살 수 있는 게 있으면 아래 막대 '상점' 단추 오른쪽 위 빨간 '!'(ShopButton, key shop-button/shop-badge; CafeState.cheapestAffordable/canBuySomething, 최대 항목 제외). test/shop_badge_test.dart 3개, 총 50개 통과. decisions.md 1줄.

- 12/20 21:37 교대(다듬기): 영업 중 오늘 목표 처음 넘으면 토스트 '오늘 목표 달성! ★ N냥이면 별 하나 더', 1.5배 처음 넘으면 '별 하나 더! ★★ 화난 손님 없이 끝내면 별 3개' + 주인 cheer. CafeState.earn 이 int(0/1/2) 반환. test/goal_milestone_test.dart 2개, 총 58개 통과. decisions.md 1줄.

- 12/21 21:37 교대(다듬기): 딱 맞는 상담 연속 — CafeState.matchStreak/bestStreak(안 맞는 상담·화난 손님이면 끊김, nextDay·새 게임 때 0, 저장 안 함), 2연속부터 손님 위 분홍 'N연속!' FloatText, 결산 '최고 N번 연속으로 딱 맞았어요'(key summary-streak, 2 미만이면 숨김). test/streak_test.dart 2개, 총 66개 통과. decisions.md 1줄.
- 12/22 00:37 교대(다듬기): 손님을 고르면 그 고민에 딱 맞는 역술가의 빈 부스에 분홍 테두리 깜빡임+도트 ♥(BoothComponent.highlightFor → BoothHighlight none/free/match, 나머지 빈 부스는 예전 노란 테두리), 도움말 한 줄 보충. test/booth_hint_test.dart 2개, 총 68개 통과. decisions.md 1줄.
- 12/22 03:37 교대(다듬기): 손님을 누르면 머리 위에 '연애 고민'처럼 고민 이름이 하늘색 글자로 잠깐 떠오름(SajuGame.worryTip, selectCustomer 에서 FloatText; 선택 풀 때는 안 뜸). test/worry_tip_test.dart 2개, 총 70개 통과. decisions.md 1줄.

- 12/22 18:37 교대(다듬기): 상담 중인 부스를 누르면 '상담 중이에요 · 약 N초 뒤에 비어요'(걸어가는 중이면 '손님이 이 부스로 가는 중이에요') 알림(SajuGame.busyBoothHint; 예전엔 반응 없음). test/busy_booth_test.dart 2개, 총 72개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/22 21:37 교대(다듬기): 상점 제목 아래 '가진 돈 N냥'(_Sheet.subtitle, key sheet-subtitle), 못 사는 줄 구매 단추 아래 빨간 'N냥 더'(key shop-short, CafeState.shortBy). 줄이 길어져 스모크 테스트는 '자리' 단추 ensureVisible 후 탭. test/shop_short_test.dart 2개, 총 74개 통과. decisions.md 1줄.
- 12/23 00:37 교대(다듬기): 결산 화면 '내일을 위한 한마디'(key summary-tip, CafeState.tipFor/dayTip; 우선순위 돌아간 손님≥3 > 화난 손님≥2 > 딱 맞는 상담<절반(손님≥4) > 별 3개, 없으면 숨김). 이모지는 웹 글꼴에 없어 안 씀. test/day_tip_test.dart 2개, 총 76개 통과. decisions.md 1줄.
- 12/23 03:37 교대(다듬기): 손님을 골랐는데 역술가가 앉은 부스가 모두 상담 중이면 '빈 부스가 없어요 · 약 N초 뒤에 하나 비어요' 알림(SajuGame.allBusyHint, selectCustomer). test/all_busy_test.dart 2개, 총 78개 통과. decisions.md 1줄.

- 12/24 03:37 교대(다듬기): 홈 화면 안내 아래 '★ 하루 최고 수입 N냥'(key home-best, 저장 'best' 읽음, 기록 없으면 숨김; HomeModel.bestDayEarned/bestHint, HomeService). test/home_page_test.dart +2, 총 86개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/24 18:37 교대(다듬기): 결산 화면에서 목표에 못 미치면 '목표 N냥까지 M냥 모자랐어요'(CafeState.goalMessage, key summary-goal; 달성하면 예전처럼 '목표 달성! 보너스 +N냥'). test/goal_message_test.dart 2개, 총 88개 통과. decisions.md 1줄. Flutter 3.50.4. main.dart.js·src-bundle.json patch.

- 12/24 21:37 교대(다듬기): 쉬기 창에 오늘 영업 상황 두 줄('N일차 · 남은 시간 N초', '오늘 수입 N냥 · 목표까지 N냥'/'목표 달성!'; CafeState.pauseSummary, key pause-summary). test/pause_summary_test.dart 2개, 총 90개 통과. decisions.md 1줄. Flutter 3.50.4.

- 12/26 21:37 교대(다듬기): 역술가 고르기 창 각 줄에 '오늘 손님 N명'(CafeState.servedTodayLabel, key picker-served-N, 0명이면 숨김, 저장 안 함). test/picker_served_test.dart 2개, 총 107개 통과. decisions.md 1줄. Flutter 3.50.4. main.dart.js·src-bundle.json patch(다른 파일 sha 동일).

- 12/27 00:37 교대(다듬기): 손님 참을성 막대 세 색(60% 이상 초록, 35~60% 노랑, 35% 아래 빨강; CustomerComponent.patienceLevel, _patMid), 도움말 막대 줄 보충. test/patience_bar_test.dart 2개, 총 109개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/27 03:37 교대(다듬기): 위 막대 평판 숫자가 오르면 0.6초 초록·1.25배, 떨어지면 0.6초 빨강(ui/panels.dart RepStat, key hud-rep; 쓰지 않게 된 _stat 삭제). test/rep_stat_test.dart 2개, 총 111개 통과. decisions.md 1줄. Flutter 3.50.4.

- 12/27 18:37 교대(다듬기): 기다리는 손님이 없을 때 역술가 있는 빈 부스를 누르면 '기다리는 손님이 없어요 · 손님이 오면 이 부스를 눌러요' 알림(SajuGame.noCustomerHint; 예전엔 반응 없음). test/no_customer_test.dart 2개(SajuGame(CafeState()).onLoad() 후 tapBooth 직접 시험 가능), 총 113개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/27 21:37 교대(다듬기): 결산 화면 '오늘 수입' 아래 '어제보다 N냥 더/덜 벌었어요'(같으면 '어제와 똑같이 벌었어요'; CafeState.prevDayEarned 저장 'prev'·lastDayDiff·diffMessage/dayDiffMessage, key summary-diff, 1일차·예전 저장본·새 게임은 숨김). test/day_diff_test.dart 2개, 총 115개 통과. decisions.md 1줄. Flutter 3.50.4. 작업 u11fc… 열림(Ready for you). 채팅에 사용자 새 사주 카페 요청 없음.
- 12/28 00:37 교대(다듬기): 손님을 골랐는데 앉은 역술가 중 그 고민에 딱 맞는 사람이 없으면 알림(쉬는 역술가가 맞으면 'OO 님이 연애 고민을 잘해요 · 부스를 길게 눌러 앉혀요', 아무도 없으면 '연애 고민에 딱 맞는 역술가가 없어요 · 상점에서 고용하거나 훈련해요'; CafeState.noMatchHintFor, SajuGame._noMatchHintDay 로 하루 한 번, 튜토리얼 뒤, 빈 부스 없음 알림이 우선). worryTip 문서 주석 자리 바로잡음. test/no_match_test.dart 2개, 총 117개 통과. decisions.md 1줄. Flutter 3.50.4. 작업 u11fc… 열림(Ready for you).

- 12/28 18:37 교대(다듬기): 상점 역술가 줄 설명 앞에 'N번 부스'/'쉬는 중'(CafeState.seatLabel). test/shop_seat_test.dart 2개, 총 121개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/28 21:37 교대(다듬기): 딱 맞는 상담이 3번 이상 이어지다 안 맞는 상담·화난 손님으로 끊기면 손님 머리 위에 회색 보라 'N연속 끝'(SajuGame.streakBrokenText/streakBrokenColor; finishSession·customerAngry 에서 earn/angry 전 matchStreak 저장). test/streak_broken_test.dart 2개, 총 123개 통과. decisions.md 1줄. Flutter 3.50.4. main.dart.js·src-bundle.json patch(다른 파일 sha 동일). 07:37 교대: 아침 소식에 '연속 끝 표시'도 짧게 넣어도 됨.

- 12/29 18:37 교대(다듬기): 대기석 5칸이 처음 꽉 차는 순간 하루 한 번 '대기석이 꽉 찼어요 · 손님을 부스로 보내야 새 손님이 들어와요' 알림(SajuGame.seatsFullHint/seatsFull, spawn() 공개). test/seats_full_test.dart 2개, 총 129개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/29 21:37 교대(다듬기): 위 목표 막대가 목표를 넘긴 뒤 1.5배(별 하나 더)까지 다시 채워짐 — 목표 전 금색 'N/목표', 넘긴 뒤 초록 '★★ N/1.5배', 1.5배 넘기면 분홍 '★★ 달성!'(CafeState.goalBarFor/goalBar, key goal-fill/goal-label). test/goal_bar_test.dart 2개, 총 131개 통과. decisions.md 1줄. Flutter 3.50.4.

- 12/30 18:37 교대(다듬기): 바닥 '대기석' 글자를 '대기석 N/5'로(꽉 차면 빨간 글자; SajuGame.seatsLabel/seatsFilled, _textFull), 도움말 대기석 줄 보충. test/seats_label_test.dart 2개, 총 137개 통과. decisions.md 1줄. Flutter 3.50.4.

- 12/31 03:37 교대(다듬기): 상담 중 부스의 진행 막대가 딱 맞는 상담이면 분홍, 아니면 금색(BoothComponent.barColorFor/barMatch/barNormal), 도움말 셋째 줄 보충. test/match_bar_test.dart 2개, 총 143개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/31 18:37 교대(다듬기): 결산에서 받은 별을 모두 더해 저장(CafeState.totalStars, 저장 'stars', closeDay 때 +lastStars, reset 때 0), 홈 화면 누적 손님 아래 '★ 지금까지 모은 별 N개'(HomeModel.totalStars/starsHint, HomeService, key home-stars; 0이면 숨김). test/total_stars_test.dart 2개, 총 145개 통과. decisions.md 1줄. Flutter 3.50.4.

- 01/01 00:37 교대(다듬기): 딱 맞는 상담이 2번 이상 이어지는 동안 위 막대 첫 줄 오른쪽에 분홍 '♥ N연속'(CafeState.streakLabel, key hud-streak; 끊기면 사라짐, 주인 없어도 줄 표시). test/hud_streak_test.dart 2개, 총 149개 통과. decisions.md 1줄. 관찰(안 고침): 위 막대 둘째 줄(냥·평판·일차·시간)은 폭 320px 폰에서 냥이 5자리면 약 10px 넘침(아이폰 15 폭 393 은 괜찮음).

- 01/01 03:37 교대(다듬기): 위 막대 둘째 줄 냥·평판 묶음을 Expanded+FittedBox(scaleDown, key hud-stats)로 — 폭 320 폰에서 냥 다섯 자리 이상이면 넘치던 문제(CoinStat/RepStat Row mainAxisSize.min). test/hud_narrow_test.dart 2개, 총 151개 통과. decisions.md 1줄. Flutter 3.50.4.
- 01/01 18:37 교대(다듬기): 결산 화면 '오늘의 역술가' 아래 하늘색 '가장 많이 온 고민: 연애 고민 N명'(CafeState.arrived/worriesToday/topWorryFor, spawn 에서 arrived 호출, key summary-top-worry; 손님 3명 미만이면 숨김, 같으면 고민 순서 앞쪽, nextDay·reset 때 비움, 저장 안 함). test/top_worry_test.dart 2개, 총 153개 통과. decisions.md 1줄. Flutter 3.50.4. main.dart.js·src-bundle.json patch(다른 파일 sha 동일). 작업 u11fc… 열림(Ready for you). 07:37 교대: 아침 소식에 '결산 가장 많이 온 고민'도 짧게 넣어도 됨. 아침 GitHub 반영은 PR #3(미합침, 6fccfe7=1/1 00:37분까지) 뒤에 1/1 03:37분·이번 분 추가 필요.

- 01/02 18:37 교대(다듬기): 상점 부스 줄 '속도 ×A → ×B'(최고면 '· 최고 단계예요'), 인테리어 줄 '상담료 +N% → +M%'(예전엔 늘 '+10%'; CafeState.boothSpeedLabel/decorLabelFor). test/shop_next_level_test.dart 2개, 총 161개 통과. decisions.md 1줄. Flutter 3.50.4.
- 01/02 21:37 교대(다듬기): 1·2일차 결산 화면 '내일 목표' 줄 아래 하늘색 내일 새 손님 안내(학생·직장인 / 할머니; CafeState.nextGuestsFor/nextGuests, key summary-next-guests, 3일차부터 숨김). test/next_guests_test.dart 2개, 총 163개 통과. decisions.md 1줄. Flutter 3.50.4.

## 다음 할 일 (우선순위)
0. 루틴에서는 GitHub push 하지 않음(403). 아침에 메인 채팅 스레드가 반영. 캐릭터 화면은 12/17 18시에 완료 → 남은 교대는 다듬기·버그·밸런스만(기획 문서 방향 바꾸지 말 것).
1. 아이폰 화면에서 실제로 뜨는지 확인(게시 후 사용자 확인 대기). 글꼴·캔버스킷 로딩 문제 있으면 최우선.
2. (완료 12/15 21시) 하루 목표·보상·난이도
3. (완료 12/16 00시) 손님 종류·걷기·수정구슬 반짝임
4. (완료 12/15 21시) 첫 손님 배정 화살표 안내
5. (완료 12/16 03시) 역술가 배치 바꾸기
5b. 손맛 더하기: 손님 들어올 때 문 종 흔들림, 동전이 위쪽 냥 표시로 날아가기, 하루 끝 '영업 끝' 간판
6. 밸런스: 시작 몇 분 플레이 기록을 보고 손님 간격·가격 조정
7. 안드로이드 빌드(AAB), 앱 아이콘, 스플래시 (12/24~25 목표)

## 결정 (한 줄 이유) — 자세한 것은 app/docs/decisions.md
- Flutter+Flame: 웹과 안드로이드를 한 코드로.
- 180×300 논리 해상도: 도트가 흐려지지 않게 정수 확대.
- 그림은 코드로 직접: 저작권 걱정 없음.
- 갈무리11 서브셋 포함: claude.ai 페이지에서 외부 글꼴을 못 받아서.
- 소스는 게시물 안 src-bundle.json + 메모 사본: 작업 컴퓨터에 영구 폴더가 없어서.
- 홈 화면 MVC + app_brand.dart: 저장소 규칙을 따르고 이름을 한 곳에서 바꾸게.

## 문제/메모
- /mnt/project-files 없음 → 위 이어받는 법으로 대체.
- 로컬 헤드리스 브라우저 설치 실패(playwright 다운로드 막힘) → 브라우저 확인은 사용자의 아이폰에 의존.

- 12/18 18:37 교대(다듬기): 아래 막대 '쉬기' 버튼(key pause-button) + PausePanel('잠깐 쉬는 중', '계속하기' key pause-resume), 앱이 뒤로 가면(AppLifecycleState != resumed) 자동 쉬기(다른 창 열려 있거나 하루 끝이면 생략), 창 닫을 때 _resumeIfFree 로 통일, 도움말 한 줄. test/pause_test.dart 4개, 총 39개 통과. decisions.md 3줄.

- 12/18 21:37 교대(다듬기): 홈 화면에 캐릭터가 있으면 수정 구슬 옆에 주인 캐릭터(CharacterView scale 4, key home-owner)가 들썩이며 서 있음. HomeModel 이 이름 대신 CharacterModel owner 를 갖고 ownerName 은 getter. 꾸미기 끝나면 홈이 다시 읽어 그림도 바뀜. 테스트 40개 통과. decisions.md 1줄.

- 12/19 00:37 교대(다듬기): 캐릭터 만들기 미리보기 아래 '무작위' 단추(key char-random, 키보드 뜨면 숨김) — 성별·이름은 두고 9개 부위를 무작위로, 이전과 같은 모습이면 한 부위를 바꿔 누를 때마다 달라짐(CharacterController.randomize([Random])). 테스트 +2, 총 42개 통과. decisions.md 1줄.

- 12/19 03:37 교대(다듬기): 캐릭터 꾸미기(홈에서 들어갈 때만) '닫기' 단추(key char-close) — 저장 없이 홈으로. 테스트 44개 통과.

- 12/19 18:37 교대(다듬기): 하루 최고 수입 기록 — CafeState.bestDayEarned(저장 'best'), lastWasRecord(closeDay 에서, 첫 기록은 새 기록 아님). 결산 화면 오늘 수입 아래 '새 기록!'(key summary-record) 또는 '최고 기록 N냥'(key summary-best). test/record_test.dart 3개, 총 47개 통과. decisions.md 1줄.

- 12/20 00:37 교대(다듬기): 참을성 35% 아래(곧 화낼) 손님이 0.8초마다 0.3초씩 좌우로 1칸 떨기(CustomerComponent.isUrgent/shakeAt, 걱정 아이콘도 함께, 참을성 막대는 고정). test/urgent_test.dart 2개, 총 52개 통과. decisions.md 1줄.
- 12/20 03:37 교대(다듬기): 결산 화면 '상담한 손님' 아래 '그중 딱 맞는 상담 N명 ♥'(key summary-matched, 손님 0명이면 숨김). CafeState.matchedToday(earn(match) 때 +1, nextDay/새 게임 때 0, 저장 안 함). test/matched_test.dart 2개, 총 54개 통과. decisions.md 1줄.
- 12/20 18:37 교대(다듬기): 화난 손님이 나가면 주인이 0.9초 한숨(OwnerComponent.sigh()/sighing, 1칸 내려앉고 '…', cheer 중이면 무시, cheer 가 sigh 끊음; customerAngry 에서 호출). test/effects_test.dart +2, 총 56개 통과. decisions.md 1줄.
- 12/21 00:37 교대(다듬기): 하루 남은 시간 10초 아래로 처음 내려가면 토스트 '10초 남았어요! 기다리는 손님부터 받아요'(CafeState.tick 이 bool 반환, lastCallSeconds=10), 위 남은 시간 칸이 마지막 10초 동안 0.5초마다 빨간 바탕으로 깜빡임(key time-left). test/last_call_test.dart 2개, 총 60개 통과. decisions.md 1줄.
- 12/21 03:37 교대(다듬기): 대기석 5칸이 꽉 차서 손님이 못 들어오면 문 앞에 '자리가 없네…'(연보라) 떠오르고 CafeState.missed()/missedToday(+1, nextDay·새 게임 때 0, 저장 안 함). 결산 '화나서 간 손님' 위에 '자리가 없어 돌아간 손님 N명'(key summary-missed, 0명이면 숨김). test/missed_test.dart 2개, 총 62개 통과. decisions.md 1줄.
- 12/21 18:37 교대(다듬기): 새 날 시작 토스트 'N일차 시작! 오늘 목표 N냥'(CafeState.dayStartMessage; 2일차 '· 학생과 직장인 손님이 와요', 3일차 '· 할머니 손님도 와요(걸음이 느려요)'; startNextDay 의 예전 2·3일차 토스트를 대신함), 토스트 표시 시간 CafeState.toastMillis(20자 넘으면 글자당 +60ms, 1.8~3.5초). test/day_start_test.dart 2개. decisions.md 1줄.
- 12/23 18:37 교대(다듬기): 역술가 고용 시 'OO 님이 왔어요 · 잘하는 건 연애 고민' 알림(빈 부스 없으면 '쉬는 중(부스를 길게 눌러 바꿀 수 있어요)' 덧붙임; CafeState.hireMessage, panels.dart 고용 줄). 예전 '빈 부스가 없어요' 알림 대신. test/hire_toast_test.dart 2개, 총 80개 통과. decisions.md 1줄. Flutter 3.50.4. main.dart.js·src-bundle.json patch.
- 12/23 21:37 교대(다듬기): 훈련 시 'OO 님 연애 실력 Lv3'(만능 3단계면 '· 이제 어떤 고민이든 딱 맞아요', 5면 '· 최고 실력이에요'), 부스 업그레이드 시 'N번 부스 LvN · 상담 속도 ×1.25', 인테리어 시 '인테리어 LvN · 상담료 +N%' 알림(CafeState.trainMessage/boothUpgradeMessage/decorMessage, panels.dart). test/upgrade_toast_test.dart 2개, 총 82개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/24 00:37 교대(다듬기): 결산 화면 '오늘 수입'이 0냥에서 0.9초 동안 올라가 멈춤(ui/panels.dart CountUpText, key summary-earned; DaySummary line() 이 Widget 을 받도록). test/count_up_test.dart 2개, 총 84개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/25 00:37 교대(다듬기): 딱 맞는 상담을 받은 손님이 나갈 때 머리 위에 손님 종류별 인사('감사합니다!'/'고마워요!'/'덕분에 힘나요'/'고맙구먼', 연두색 FloatText; SajuGame.thanksFor). test/thanks_test.dart 2개, 총 92개 통과. decisions.md 1줄. Flutter 3.50.4. main.dart.js·src-bundle.json patch(flutter_bootstrap.js sha 동일).
- 12/25 03:37 교대(다듬기): 결산 화면 평판 줄 아래 '평판이 오를수록 손님이 자주 와요 · 내일은 약 N초마다'(CafeState.repHint/spawnIntervalFor, key summary-rep). test/rep_hint_test.dart 2개, 총 94개 통과. decisions.md 1줄. Flutter 3.50.4. main.dart.js·src-bundle.json patch 게시.
- 12/25 18:37 교대(다듬기): 상점에서 부스를 지으면 'N번 부스를 지었어요 · OO 님이 앉았어요'(쉬는 역술가 없으면 '· 역술가를 고용하면 앉아요') 알림(CafeState.buildMessage, panels.dart). test/build_toast_test.dart 2개, 총 96개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/25 21:37 교대(다듬기): 역술가 고르기 창에서 앉히기/바꾸기 하면 누가 어느 부스로 갔는지 알림(CafeState.seatMessage, TellerPicker.onToast; 서로 바꿈/쉬던 역술가 앉힘/빈 부스로 옮김/빈 부스에 앉힘). test/seat_toast_test.dart 3개 + game_smoke_test 알림 확인, 총 99개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/26 00:37 교대(다듬기): 화나서 나가는 손님 머리 위에 손님 종류별 한마디('너무 오래 걸려요'/'학원 늦겠어요!'/'회의 가야 해요'/'에휴, 다음에 옴세', 연분홍 FloatText, '평판 -3' 위; SajuGame.grumbleFor). test/grumble_test.dart 2개, 총 101개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/26 03:37 교대(다듬기): 결산 화면에 '오늘의 역술가: OO 님 · 손님 N명'(가장 많이 받은 역술가, 두 명 이상이 받은 날만, 같으면 먼저 고용한 쪽; CafeState.servedByTeller/topTellerFor, earn(tellerIndex:), key summary-top-teller, 저장 안 함). test/top_teller_test.dart 2개, 총 103개 통과. decisions.md 1줄.
- 12/26 18:37 교대(다듬기): 누적 상담 손님 수 CafeState.totalServed(earn 때 +1, 저장 'total', reset 때 0), 홈 화면 최고 기록 아래 '지금까지 손님 N명이 다녀갔어요'(key home-total, HomeModel.totalServed/totalHint, HomeService; 0이면 숨김). test/total_served_test.dart 2개, 총 105개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/28 03:37 교대(다듬기): 쉬기 창에 '홈으로' 단추(key pause-home, PausePanel.onHome, main.dart _goHome: save 후 HomeRoute 로 pushReplacement)와 안내(key pause-home-note: 번 돈·산 것은 저장, 오늘 영업은 처음부터). 예전엔 게임에서 홈으로 갈 길이 없었음. test/pause_home_test.dart 2개, 총 119개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/29 00:37 교대(다듬기): 결산 화면 별 조건 세 줄('★ 목표 달성 (N냥)', '★ 목표의 1.5배 (N냥)', '★ 화난 손님 0명')을 오늘 받은 것은 금색, 못 받은 것은 흐린 색으로(CafeState.starChecks/starChecksFor, key summary-star-N / summary-star-N-met; 목표 못 넘기면 셋 다 흐림). test/star_checks_test.dart 2개, 총 125개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/29 03:37 교대(다듬기): 홈 화면 이어하기 안내 아래 '가진 돈 N냥 · 오늘 목표 N냥'(HomeModel.savedCoins/todayHint, HomeService 가 저장 'coins' 읽음, key home-today; 저장된 게임 없으면 숨김). test/home_today_test.dart 2개, 총 127개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/30 00:37 교대(다듬기): 도움말 고침 — 별 세 개 조건(목표·1.5배·목표 넘긴 날 화난 손님 0), 대기석 다섯 칸·평판 오르면 손님 자주, 상점 훈련·빨간 !, 쉬기 창 홈으로(HelpPanel.steps static, 10줄). test/help_test.dart 2개, 총 133개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/30 03:37 교대(다듬기): 손님을 고르지 않고 부스만 누르면 가장 오래 기다린 손님 대신 참을성이 가장 적게 남은 손님(같으면 더 오래 기다린 손님)을 보냄(SajuGame.urgentPick), 도움말 둘째 줄·design.md 고침. test/urgent_pick_test.dart 2개, 총 135개 통과. decisions.md 1줄. Flutter 3.50.4. main.dart.js·src-bundle.json patch.
- 12/30 21:37 교대(다듬기): 캐릭터 만들기 이름 칸 아래 오른쪽 'N/8' 글자 수(보이는 글자 단위, 앞뒤 빈칸 제외, 8글자면 금색; CharacterController.nameCountLabel/nameAtLimit, key name-count). test/name_count_test.dart 2개, 총 139개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/31 00:37 교대(다듬기): 카운터의 주인을 누르면 폴짝(cheer) + 'OO 사장님 · 오늘 수입 N냥 · 목표까지 N냥/목표 달성!' 알림(OwnerComponent TapCallbacks onTapUp → SajuGame.tapOwner, CafeState.ownerGreeting; 캐릭터 없으면 무반응). test/owner_tap_test.dart 2개, 총 141개 통과. decisions.md 1줄. Flutter 3.50.4.
- 12/31 21:37 교대(다듬기): 결산 화면 목표 줄 아래 '모은 별 모두 N개 (오늘 +M)'(CafeState.totalStarsLabel/static totalStarsFor, key summary-total-stars; 모은 별 없으면 숨김). test/summary_stars_test.dart 2개, 총 147개 통과. decisions.md 1줄. Flutter 3.50.4.
- 01/01 21:37 교대(다듬기): 상점 역술가 줄 설명 끝에 '· 오늘 연애 손님 N명'(전문 역술가만, 오늘 그 고민 손님이 왔을 때만; CafeState.demandLabelFor/demandLabel, worriesToday 사용). test/shop_demand_test.dart 2개, 총 155개 통과. decisions.md 1줄. Flutter 3.50.4. 작업 u11fc… 열림(Ready for you). 채팅에 사용자 새 사주 카페 요청 없음. 07:37 교대: 아침 소식에 '결산 가장 많이 온 고민'·'상점 역술가 오늘 손님 수'도 짧게 넣어도 됨. 아침 GitHub 반영은 PR #3(미합침, 6fccfe7=1/1 00:37분까지) 뒤에 1/1 03:37분·18:37분·이번 분 추가 필요.
- 01/02 00:37 교대(다듬기): 쉬기 창 요약 셋째 줄 '상담 N명(딱 맞음 M명) · 화난 손님 K명'(CafeState.pauseGuestsLine; 손님 없으면 숨김). test/pause_guests_test.dart 2개, 총 157개 통과. decisions.md 1줄. Flutter 3.50.4.
- 01/02 03:37 교대(다듬기): 상점 '역술가 고용' 줄 설명 끝에 빈 부스 안내('빈 부스 N개 · 바로 앉아요' / '빈 부스가 없어 쉬게 돼요 · 부스를 먼저 지어요 (쉬는 역술가 N명)'; CafeState.freeBooths/hireHint/static hireHintFor). test/hire_hint_test.dart 2개, 총 159개 통과. decisions.md 1줄. Flutter 3.50.4. main.dart.js·src-bundle.json patch.
- 01/03 00:37 교대(다듬기): 상점 만능 역술가 줄 끝에 '훈련 N번이면 모든 고민이 딱 맞아요'(실력 3 전까지; CafeState.trainHintFor, 전문 역술가는 없음). test/train_hint_test.dart 2개, 총 165개 통과. decisions.md 1줄. Flutter 3.50.4.
