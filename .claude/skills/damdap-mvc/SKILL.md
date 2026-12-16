---
name: damdap-mvc
description: Flutter 프로젝트에 MVC 구조(Model, Service, Controller, Page)의 폴더와 Dart 파일을 템플릿으로 생성한다. 사용자가 새 기능·화면·페이지의 MVC 코드 생성, 스캐폴딩, 보일러플레이트를 요청하거나 /damdap-mvc 를 실행할 때 사용한다.
argument-hint: <기능이름> [기능이름...]
---

# damdap-mvc

요청 인자: `$ARGUMENTS`

`Templates/`의 템플릿으로 기능마다 아래 파일을 만든다. 폴더가 없으면 함께 만든다.

```
lib/
├── models/<snake_name>_model.dart
├── services/<snake_name>_service.dart
├── controllers/<snake_name>_controller.dart
└── pages/<snake_name>_page.dart
```

## 절차

1. **이름 결정**: 인자나 대화에서 기능 이름을 정한다. 알 수 없으면 사용자에게 묻는다. 한글 이름은 의미에 맞는 영어로 바꾼다(예: 로그인 → `login`). `user_profile`, `UserProfile`, `user-profile`은 모두 같은 이름으로 처리된다. `Page`, `Controller` 같은 접미사는 템플릿이 붙이므로 뺀다.

2. **생성**: Flutter 프로젝트 루트(`pubspec.yaml`이 있는 폴더)에서 실행한다. 파일을 직접 작성하지 말고 반드시 스크립트를 쓴다.

   ```
   dart "${CLAUDE_SKILL_DIR}/scripts/generate.dart" <이름> [이름...]
   ```

   - `--dry-run`: 파일을 쓰지 않고 생성할 경로만 출력한다.
   - `--force`: 기존 파일을 덮어쓴다. 사용자가 덮어쓰기를 명시적으로 승인한 경우에만 쓴다.

   대상 파일이 하나라도 이미 있으면 스크립트는 아무것도 쓰지 않고 종료한다. 이때는 충돌한 파일을 알리고 덮어쓸지 사용자에게 묻는다.

3. **검증**: `flutter analyze lib`을 실행하고, 생성한 파일에서 나온 문제는 고친다.

4. **보고**: 생성한 파일 목록과 페이지 클래스 이름(`<PascalName>Page`)을 알린다. `main.dart`나 라우팅은 사용자가 요청한 경우에만 수정한다.

## 템플릿 수정

생성되는 코드를 바꾸려면 `Templates/*.dart.tmpl`을 수정한다. 사용할 수 있는 치환자는 `{{PascalName}}`과 `{{snake_name}}`이다. 템플릿 파일을 추가하거나 출력 폴더를 바꾸려면 `scripts/generate.dart`의 `outputs`도 수정한다.
