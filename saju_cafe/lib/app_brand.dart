import 'package:material_ui/material_ui.dart';

/// 게임 이름과 홈 화면 색을 한 곳에 모아 둔 파일.
/// 이름이나 색을 바꾸고 싶으면 이 파일만 고치면 된다.
class AppBrand {
  AppBrand._();

  /// 게임 이름(임시). 홈 화면 큰 글씨와 브라우저 탭 제목에 쓰인다.
  static const title = '사주 카페 경영기';

  /// 이름 아래 작은 한 줄.
  static const subtitle = '골목 끝, 별이 뜨면 문을 여는 운세 카페';

  /// 시작 버튼 글자. (사용자 요청: 정확히 "Start")
  static const startLabel = 'Start';

  /// 화면 아래 작은 버전 표시.
  static const version = 'v0.2';

  // 홈 화면 색
  static const background = Color(0xFF1B1226); // 밤하늘
  static const backgroundTop = Color(0xFF2A1A45); // 하늘 위쪽
  static const titleColor = Color(0xFFFFD45E); // 금색 제목
  static const titleShadow = Color(0xFF4E2E8A); // 제목 그림자(보라)
  static const textColor = Color(0xFFF4EBD9); // 크림색 글씨
  static const starColor = Color(0xFFFFF3C4); // 반짝이는 별
}
