import '../app_brand.dart';

/// 홈 화면에 보여 줄 내용.
class HomeModel {
  final String title;
  final String subtitle;
  final String startLabel;

  /// 저장된 게임이 있으면 그 날짜(일차), 없으면 null.
  final int? savedDay;

  const HomeModel({
    this.title = AppBrand.title,
    this.subtitle = AppBrand.subtitle,
    this.startLabel = AppBrand.startLabel,
    this.savedDay,
  });

  /// 버튼 아래 안내 한 줄.
  String get continueHint => savedDay == null ? '처음 오셨군요! 카페 문을 열어 볼까요?' : '$savedDay일차 카페가 기다리고 있어요';

  HomeModel copyWith({
    String? title,
    String? subtitle,
    String? startLabel,
    int? savedDay,
  }) {
    return HomeModel(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      startLabel: startLabel ?? this.startLabel,
      savedDay: savedDay ?? this.savedDay,
    );
  }
}
