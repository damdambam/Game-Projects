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

## 다음 할 일 (우선순위)
0. GitHub push 재시도(매 교대 시작에 clone 후 saju_cafe/ 로 복사·커밋·push). 거절되면 메모만.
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
