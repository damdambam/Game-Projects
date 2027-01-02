import '../app_brand.dart';
import '../game/state.dart';
import 'character_model.dart';

/// 홈 화면에 보여 줄 내용.
class HomeModel {
  final String title;
  final String subtitle;
  final String startLabel;

  /// 저장된 게임이 있으면 그 날짜(일차), 없으면 null.
  final int? savedDay;

  /// 만들어 둔 카페 주인 캐릭터. 아직 없으면 null.
  final CharacterModel? owner;

  /// 저장된 하루 최고 수입(냥). 기록이 없으면 0.
  final int bestDayEarned;

  /// 지금까지 상담한 손님 수(모든 날 합계). 기록이 없으면 0.
  final int totalServed;

  /// 지금까지 결산에서 받은 별 수. 기록이 없으면 0.
  final int totalStars;

  /// 저장된 가진 돈(냥). 저장본이 없으면 null.
  final int? savedCoins;

  /// 만들어 둔 캐릭터 이름. 아직 없으면 null.
  String? get ownerName => owner?.name;

  const HomeModel({
    this.title = AppBrand.title,
    this.subtitle = AppBrand.subtitle,
    this.startLabel = AppBrand.startLabel,
    this.savedDay,
    this.owner,
    this.bestDayEarned = 0,
    this.totalServed = 0,
    this.totalStars = 0,
    this.savedCoins,
  });

  bool get hasCharacter => ownerName != null;

  /// 버튼 아래 안내 한 줄.
  String get continueHint {
    if (savedDay != null) {
      return ownerName == null ? '$savedDay일차 카페가 기다리고 있어요' : '$ownerName 사장님, $savedDay일차 카페가 기다리고 있어요';
    }
    if (ownerName != null) return '$ownerName 사장님, 첫 영업을 시작해 볼까요?';
    return '처음 오셨군요! 카페 문을 열어 볼까요?';
  }

  /// 최고 기록 한 줄. 기록이 없으면 null.
  String? get bestHint => bestDayEarned > 0 ? '하루 최고 수입 $bestDayEarned냥' : null;

  /// 지금까지 다녀간 손님 한 줄. 아직 없으면 null.
  String? get totalHint => totalServed > 0 ? '지금까지 손님 $totalServed명이 다녀갔어요' : null;

  /// 지금까지 모은 별 한 줄. 아직 없으면 null.
  String? get starsHint => totalStars > 0 ? '지금까지 모은 별 $totalStars개' : null;

  /// 이어서 할 날의 가진 돈과 목표 한 줄. 저장된 게임이 없으면 null.
  String? get todayHint {
    if (savedDay == null || savedCoins == null) return null;
    return '가진 돈 $savedCoins냥 · 오늘 목표 ${CafeState.goalForDay(savedDay!)}냥';
  }

  HomeModel copyWith({
    String? title,
    String? subtitle,
    String? startLabel,
    int? savedDay,
    CharacterModel? owner,
    int? bestDayEarned,
    int? totalServed,
    int? totalStars,
    int? savedCoins,
  }) {
    return HomeModel(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      startLabel: startLabel ?? this.startLabel,
      savedDay: savedDay ?? this.savedDay,
      owner: owner ?? this.owner,
      bestDayEarned: bestDayEarned ?? this.bestDayEarned,
      totalServed: totalServed ?? this.totalServed,
      totalStars: totalStars ?? this.totalStars,
      savedCoins: savedCoins ?? this.savedCoins,
    );
  }
}
