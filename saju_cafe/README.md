# 사주 카페 경영기

고민을 안고 찾아온 손님에게 알맞은 역술가를 배정해 상담하고, 번 돈으로 카페를 키우는 세로형 픽셀 경영 게임입니다. (Flutter + Flame)

## 처음 받았을 때
저장소에는 직접 쓴 코드만 들어 있어서, 아이콘 같은 기본 파일과 글꼴을 한 번 채워야 합니다.
```
flutter create --org com.askdamby --project-name saju_cafe --platforms web,android .
sh tools/get_font.sh "$(pwd)"
```

## 실행
```
flutter pub get
flutter run -d chrome
```
웹 배포용 빌드: `flutter build web --release --no-web-resources-cdn`

## 폴더
- `lib/game/state.dart` 돈·평판·역술가·부스 상태와 저장
- `lib/game/saju_game.dart` 카페 화면(손님, 부스, 배경)
- `lib/game/sprites.dart` 도트 그림(코드로 직접 그림)
- `lib/ui/panels.dart` 상단 정보줄, 상점, 하루 결산, 도움말
- `docs/design.md` 디자인 문서, `docs/decisions.md` 결정 기록

## 출처와 라이선스
- 그림: 모두 이 프로젝트에서 직접 그린 것(lib/game/sprites.dart).
- 글꼴: 갈무리(Galmuri) 11 by Lee Minseo, SIL Open Font License 1.1 — https://github.com/quiple/galmuri (상용 한글 2,350자 + ASCII로 줄여서 포함, `assets/fonts/Galmuri-OFL.txt`)
- 엔진: Flutter (BSD-3-Clause), Flame (MIT), shared_preferences (BSD-3-Clause)
