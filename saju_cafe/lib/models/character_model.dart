import '../data/character_options.dart';

/// 플레이어(카페 주인) 캐릭터. 성별, 부위별로 고른 선택지 번호, 이름.
class CharacterModel {
  const CharacterModel({this.gender = Gender.female, this.picks = const {}, this.name = ''});

  final Gender gender;

  /// 부위 → 고른 선택지 번호(0부터). 없으면 0번.
  final Map<PartType, int> picks;
  final String name;

  int pickOf(PartType part) {
    final i = picks[part] ?? 0;
    final n = optionsFor(part, gender).length;
    return (i >= 0 && i < n) ? i : 0;
  }

  PartOption optionOf(PartType part) => optionsFor(part, gender)[pickOf(part)];

  CharacterModel copyWith({Gender? gender, Map<PartType, int>? picks, String? name}) =>
      CharacterModel(gender: gender ?? this.gender, picks: picks ?? this.picks, name: name ?? this.name);

  CharacterModel withPick(PartType part, int index) =>
      copyWith(picks: {...picks, part: index});

  /// 저장용. 번호 대신 선택지 id 로 적어 두어, 나중에 선택지 순서가 바뀌어도 안전하다.
  Map<String, dynamic> toJson() => {
    'g': gender.name,
    'n': name,
    'p': {for (final part in PartType.values) part.name: optionOf(part).id},
  };

  static CharacterModel? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final g = Gender.values.where((x) => x.name == raw['g']).firstOrNull ?? Gender.female;
    final name = raw['n'];
    if (name is! String || name.trim().isEmpty) return null;
    final p = raw['p'] is Map ? raw['p'] as Map : const {};
    final picks = <PartType, int>{};
    for (final part in PartType.values) {
      final idx = optionsFor(part, g).indexWhere((o) => o.id == p[part.name]);
      picks[part] = idx < 0 ? 0 : idx;
    }
    return CharacterModel(gender: g, picks: picks, name: name);
  }
}
