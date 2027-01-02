import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/character_model.dart';

/// 손님의 고민 종류.
enum Worry {
  love('연애'),
  money('재물'),
  work('직장'),
  health('건강');

  const Worry(this.label);
  final String label;
}

/// 손님 종류. 종류마다 잘 가져오는 고민, 참을성, 내는 돈, 걷는 빠르기가 다르다.
enum CustomerType {
  regular('손님', [Worry.love, Worry.money, Worry.work, Worry.health], 1.0, 1.0, 1.0),
  student('학생', [Worry.love, Worry.love, Worry.work], 0.8, 0.8, 1.2),
  worker('직장인', [Worry.work, Worry.work, Worry.money], 0.85, 1.3, 1.1),
  grandma('할머니', [Worry.health, Worry.health, Worry.money, Worry.love], 1.4, 1.1, 0.6);

  const CustomerType(this.label, this.worries, this.patienceMul, this.payMul, this.walkMul);
  final String label;

  /// 여기서 하나를 뽑으므로, 여러 번 들어 있는 고민이 더 자주 나온다.
  final List<Worry> worries;
  final double patienceMul;
  final double payMul;
  final double walkMul;
}

/// 역술가. specialty 가 null 이면 만능(모든 분야 같은 실력).
class Teller {
  Teller({required this.name, required this.specialty, required this.skills});

  final String name;
  final Worry? specialty;
  final List<int> skills; // Worry.index 순서

  int skillFor(Worry w) => skills[w.index];
  String get title => specialty == null ? '만능' : '${specialty!.label} 전문';
  int get spriteIndex => specialty == null ? 4 : specialty!.index;

  /// 훈련: 전문 분야 실력 +1 (만능은 전 분야 +1)
  bool get canTrain => specialty == null ? skills.every((s) => s < 5) : skills[specialty!.index] < 5;
  int get trainLevel => specialty == null ? skills.first : skills[specialty!.index];
  void train() {
    if (specialty == null) {
      for (var i = 0; i < skills.length; i++) {
        skills[i] = min(5, skills[i] + 1);
      }
    } else {
      skills[specialty!.index] = min(5, skills[specialty!.index] + 1);
    }
  }

  Map<String, dynamic> toJson() => {'n': name, 's': specialty?.index, 'k': skills};
  static Teller fromJson(Map<String, dynamic> j) => Teller(
    name: j['n'] as String,
    specialty: j['s'] == null ? null : Worry.values[j['s'] as int],
    skills: (j['k'] as List).cast<int>().toList(),
  );
}

class Booth {
  Booth({this.level = 1, this.tellerIndex});
  int level;
  int? tellerIndex;

  double get speed => 1.0 + 0.25 * (level - 1);

  Map<String, dynamic> toJson() => {'l': level, 't': tellerIndex};
  static Booth fromJson(Map<String, dynamic> j) => Booth(level: j['l'] as int, tellerIndex: j['t'] as int?);
}

/// 게임 전체 상태. UI(위젯)와 게임(Flame)이 같이 본다.
class CafeState extends ChangeNotifier {
  static const maxBooths = 6;
  static const dayLength = 90.0;
  static const saveKey = 'saju_cafe_save_v1';
  static const tellerNames = ['도화', '청운', '백설', '무진', '하람', '소이', '은별', '태오', '달래', '여울'];

  int coins = 120;
  int rep = 0;
  int day = 1;
  double dayTime = 0;
  int decor = 0;
  bool tutorialDone = false;

  /// 플레이어가 만든 카페 주인 캐릭터 (아직 안 만들었으면 null).
  CharacterModel? owner;
  List<Teller> tellers = [
    Teller(name: '담비', specialty: null, skills: [1, 1, 1, 1]),
  ];
  List<Booth> booths = [Booth(tellerIndex: 0), Booth()];

  // 오늘 기록
  int servedToday = 0;
  int matchedToday = 0; // 전문 분야가 딱 맞은 상담 수
  int missedToday = 0; // 대기석이 꽉 차서 그냥 돌아간 손님 수(저장 안 함)
  Map<int, int> servedByTeller = {}; // 오늘 역술가(번호)별 상담 손님 수(저장 안 함)
  Map<Worry, int> worriesToday = {}; // 오늘 들어온 손님의 고민별 수(저장 안 함)
  int earnedToday = 0;
  int angryToday = 0;
  int repAtDayStart = 0;

  // 마지막 결산 결과 (closeDay 가 채운다)
  int lastStars = 0;
  int lastBonus = 0;
  int bestStreak = 0; // 오늘 딱 맞는 상담 최고 연속 횟수(저장 안 함)
  int matchStreak = 0; // 지금 이어지는 딱 맞는 상담 연속 횟수(저장 안 함)

  /// 위 막대에 보일 지금 연속 표시. 2번 이상 이어질 때만 '♥ N연속', 아니면 null.
  String? get streakLabel => matchStreak >= 2 ? '♥ $matchStreak연속' : null;

  /// 지금까지 가장 많이 번 하루 수입(보너스 제외)과, 방금 결산에서 그 기록을 넘었는지.
  int bestDayEarned = 0;
  bool lastWasRecord = false;

  /// 바로 전 영업일 수입(저장 'prev', 아직 결산한 날이 없으면 null)과,
  /// 방금 결산에서 그날과 비교한 차이(어제 기록이 없으면 null).
  int? prevDayEarned;
  int? lastDayDiff;

  /// 지금까지 상담한 손님 수(모든 날 합계, 저장 'total').
  int totalServed = 0;

  /// 지금까지 결산에서 받은 별 수(모든 날 합계, 저장 'stars').
  int totalStars = 0;

  final _rng = Random();

  /// 날이 갈수록 손님이 조금 더 자주 오고, 덜 참는다.
  double get spawnInterval => spawnIntervalFor(rep, day);

  /// 평판 [r], [d]일차일 때 손님이 오는 간격(초). 결산 화면이 '내일 손님 간격'을 미리 보여줄 때도 쓴다.
  static double spawnIntervalFor(int r, int d) => max(2.0, 7.0 - r * 0.04 - (d - 1) * 0.15);

  /// 결산 화면 평판 줄 아래 안내: 평판과 날짜로 정해지는 내일 손님 간격.
  String get repHint => '평판이 오를수록 손님이 자주 와요 · 내일은 약 ${spawnIntervalFor(rep, day + 1).toStringAsFixed(1)}초마다';
  double get patience => max(14.0, 22.0 - (day - 1) * 0.5);

  /// 하루 목표 수입: 1일차 100냥, 처음엔 천천히(+57냥) 늘다가 날이 갈수록 조금씩 더 많이 는다.
  /// (3일차 218, 4일차 283, 10일차 757 — 시뮬레이션에서 3~4일차가 갑자기 어렵던 것을 완만하게)
  int get dayGoal => goalForDay(day);

  /// [d]일차 목표. 결산 화면이 '내일 목표'를 미리 보여줄 때도 쓴다.
  /// 값까지 모자란 돈(0 이상). 상점 'N냥 더' 표시에 쓴다.
  static int shortBy(int coins, int cost) => cost > coins ? cost - coins : 0;

  static int goalForDay(int d) {
    final n = d - 1;
    return 100 + 55 * n + 2 * n * n;
  }

  /// 별 계산: 목표 달성 ★, 목표의 1.5배 ★★, 그리고 화난 손님 0명이면 ★ 하나 더.
  /// 결산 화면 별 아래 한 줄. 목표에 못 미치면 몇 냥 모자랐는지 알려 준다.
  String get goalMessage {
    if (lastStars > 0) return '목표 달성! 보너스 +$lastBonus냥';
    final short = shortBy(earnedToday, dayGoal);
    return '목표 $dayGoal냥까지 $short냥 모자랐어요';
  }

  /// 결산 화면 목표 줄 아래: 지금까지 모은 별 수와 오늘 더한 별. 모은 별이 없으면 null.
  String? get totalStarsLabel => totalStarsFor(totalStars, lastStars);

  static String? totalStarsFor(int total, int today) {
    if (total <= 0) return null;
    return today > 0 ? '모은 별 모두 $total개 (오늘 +$today)' : '모은 별 모두 $total개';
  }

  /// 쉬기 창에 보이는 오늘 영업 상황: 날짜·남은 시간, 수입과 목표까지 남은 냥, 손님이 있었으면 손님 줄.
  String get pauseSummary {
    final left = max(0, (dayLength - dayTime).ceil());
    final short = shortBy(earnedToday, dayGoal);
    final goalLine = short == 0
        ? '오늘 수입 $earnedToday냥 · 목표 달성!'
        : '오늘 수입 $earnedToday냥 · 목표까지 $short냥';
    final people = pauseGuestsLine(served: servedToday, matched: matchedToday, angry: angryToday);
    return people == null ? '$day일차 · 남은 시간 $left초\n$goalLine' : '$day일차 · 남은 시간 $left초\n$goalLine\n$people';
  }

  /// 쉬기 창 셋째 줄: 오늘 받은 손님과 그중 딱 맞은 상담, 화나서 간 손님. 아직 아무도 없으면 null.
  static String? pauseGuestsLine({required int served, required int matched, required int angry}) {
    if (served == 0 && angry == 0) return null;
    final head = matched > 0 ? '상담 $served명(딱 맞음 $matched명)' : '상담 $served명';
    return angry > 0 ? '$head · 화난 손님 $angry명' : head;
  }

  /// 카운터의 주인을 눌렀을 때 인사: 이름과 오늘 수입, 목표까지 남은 냥.
  String get ownerGreeting {
    final name = owner?.name.trim() ?? '';
    final who = name.isEmpty ? '사장님' : '$name 사장님';
    final short = shortBy(earnedToday, dayGoal);
    final goal = short == 0 ? '목표 달성!' : '목표까지 $short냥';
    return '$who · 오늘 수입 $earnedToday냥 · $goal';
  }

  static int starsFor({required int earned, required int goal, required int angry}) {
    if (earned < goal) return 0;
    var s = 1;
    if (earned >= (goal * 1.5).round()) s++;
    if (angry == 0) s++;
    return s;
  }

  /// 결산 화면의 별 조건 세 줄: (글, 오늘 이 조건으로 별을 받았는지).
  /// 목표를 못 넘기면 별이 0개이므로 나머지 두 조건도 받지 못한 것으로 보인다.
  static List<(String, bool)> starChecksFor({required int earned, required int goal, required int angry}) {
    final reached = earned >= goal;
    final high = (goal * 1.5).round();
    return [
      ('★ 목표 달성 ($goal냥)', reached),
      ('★ 목표의 1.5배 ($high냥)', reached && earned >= high),
      ('★ 화난 손님 0명', reached && angry == 0),
    ];
  }

  /// 위 목표 막대: 목표 전에는 목표까지, 목표를 넘긴 뒤에는 1.5배(별 하나 더)까지 채운다.
  /// (막대 비율, 오른쪽 글자, 1.5배까지 넘겼는지)
  static (double, String, bool) goalBarFor({required int earned, required int goal}) {
    final high = (goal * 1.5).round();
    if (earned < goal) return ((earned / goal).clamp(0.0, 1.0), '$earned/$goal', false);
    if (earned < high) return ((earned / high).clamp(0.0, 1.0), '★★ $earned/$high', false);
    return (1.0, '★★ 달성!', true);
  }

  (double, String, bool) get goalBar => goalBarFor(earned: earnedToday, goal: dayGoal);

  List<(String, bool)> get starChecks => starChecksFor(earned: earnedToday, goal: dayGoal, angry: angryToday);

  /// 별 하나당 목표의 20% 보너스.
  static int bonusFor(int stars, int goal) => (goal * 0.2 * stars).round();
  double get decorMultiplier => 1 + 0.1 * decor;

  int get hireCost => (80 * pow(tellers.length, 1.5)).round();
  int get buildCost => 150 * booths.length;
  int boothUpgradeCost(Booth b) => 60 * b.level;
  int trainCost(Teller t) => 50 * t.trainLevel;

  /// 상점에서 지금 살 수 있는 것 중 가장 싼 값 (살 수 있는 게 하나도 없으면 null).
  int? get cheapestAffordable {
    final costs = <int>[
      hireCost,
      if (booths.length < maxBooths) buildCost,
      if (decor < 5) decorCost,
      for (final b in booths)
        if (b.level < 5) boothUpgradeCost(b),
      for (final t in tellers)
        if (t.canTrain) trainCost(t),
    ].where((c) => c <= coins);
    return costs.isEmpty ? null : costs.reduce(min);
  }

  /// 상점 단추에 '살 수 있어요' 표시를 띄울지.
  bool get canBuySomething => cheapestAffordable != null;
  int get decorCost => 100 * (decor + 1);

  int payFor(Teller t, Worry w, [CustomerType type = CustomerType.regular]) =>
      (10 * (1 + 0.5 * t.skillFor(w)) * decorMultiplier * type.payMul).round();

  /// 손님 종류 뽑기: 1일차는 일반 손님만, 2일차부터 학생·직장인, 3일차부터 할머니가 섞인다.
  static List<CustomerType> typesForDay(int day) => [
    CustomerType.regular,
    if (day >= 2) CustomerType.student,
    if (day >= 2) CustomerType.worker,
    if (day >= 3) CustomerType.grandma,
  ];
  bool isMatch(Teller t, Worry w) => t.specialty == w || t.skillFor(w) >= 3;

  bool spend(int amount) {
    if (coins < amount) return false;
    coins -= amount;
    notifyListeners();
    save();
    return true;
  }

  /// 돈을 번다. 이번에 오늘 목표를 처음 넘으면 1, 목표 1.5배(별 하나 더)를 처음 넘으면 2, 아니면 0.
  int earn(int amount, {required bool match, int? tellerIndex}) {
    final before = earnedToday;
    final goal = dayGoal;
    final more = (goal * 1.5).round();
    coins += amount;
    earnedToday += amount;
    servedToday += 1;
    totalServed += 1;
    if (tellerIndex != null) servedByTeller[tellerIndex] = (servedByTeller[tellerIndex] ?? 0) + 1;
    if (match) {
      matchedToday += 1;
      matchStreak += 1;
      if (matchStreak > bestStreak) bestStreak = matchStreak;
    } else {
      matchStreak = 0;
    }
    rep += match ? 2 : 1;
    notifyListeners();
    if (before < more && earnedToday >= more) return 2;
    if (before < goal && earnedToday >= goal) return 1;
    return 0;
  }

  /// 손님이 대기석에 앉았다. 결산 화면의 '가장 많이 온 고민'에 쓴다.
  void arrived(Worry w) {
    worriesToday[w] = (worriesToday[w] ?? 0) + 1;
  }

  /// 결산 화면의 '가장 많이 온 고민'. 손님이 3명 이상 온 날만, 같으면 고민 순서가 앞선 쪽.
  static String? topWorryFor(Map<Worry, int> worries) {
    final total = worries.values.fold<int>(0, (a, b) => a + b);
    if (total < 3) return null;
    Worry? best;
    for (final w in Worry.values) {
      final n = worries[w] ?? 0;
      if (n > 0 && (best == null || n > (worries[best] ?? 0))) best = w;
    }
    if (best == null) return null;
    return '가장 많이 온 고민: ${best.label} 고민 ${worries[best]}명';
  }

  String? get topWorry => topWorryFor(worriesToday);

  /// 상점 역술가 줄에 붙일 '오늘 연애 손님 N명'. 전문 역술가만, 오늘 그 고민 손님이 왔을 때만.
  /// 누구를 훈련할지 고를 때 오늘 손님 흐름을 근거로 삼게 한다.
  static String? demandLabelFor(Teller t, Map<Worry, int> worries) {
    final w = t.specialty;
    if (w == null) return null;
    final n = worries[w] ?? 0;
    if (n <= 0) return null;
    return '오늘 ${w.label} 손님 $n명';
  }

  String? demandLabel(int tellerIndex) => demandLabelFor(tellers[tellerIndex], worriesToday);

  /// 대기석이 꽉 차서 손님이 돌아갔다.
  void missed() {
    missedToday += 1;
    notifyListeners();
  }

  void angry() {
    rep = max(0, rep - 3);
    angryToday += 1;
    matchStreak = 0;
    notifyListeners();
  }

  /// 새 역술가 고용. 빈 부스가 있으면 그 부스에 앉힌다.
  bool hire() {
    if (!spend(hireCost)) return false;
    final used = tellers.map((t) => t.name).toSet();
    final name = tellerNames.firstWhere((n) => !used.contains(n), orElse: () => '역술가${tellers.length + 1}');
    final spec = Worry.values[_rng.nextInt(4)];
    final skills = [1, 1, 1, 1];
    skills[spec.index] = 2;
    tellers.add(Teller(name: name, specialty: spec, skills: skills));
    final free = booths.indexWhere((b) => b.tellerIndex == null);
    if (free >= 0) booths[free].tellerIndex = tellers.length - 1;
    notifyListeners();
    save();
    return true;
  }

  /// 방금 고용한 역술가 [t] 를 알리는 말. 앉은 부스가 없으면 자리 바꾸는 법을 덧붙인다.
  static String hireMessage(Teller t, {required bool seated}) {
    final spec = t.specialty == null ? '모든 고민' : '${t.specialty!.label} 고민';
    final head = '${t.name} 님이 왔어요 · 잘하는 건 $spec';
    return seated ? head : '$head · 빈 부스가 없어 쉬는 중(부스를 길게 눌러 바꿀 수 있어요)';
  }

  /// 훈련을 마친 역술가 [t] 를 알리는 말. 실력이 3이 되면 '딱 맞는 상담'이 됨을, 5면 최고임을 덧붙인다.
  static String trainMessage(Teller t) {
    final what = t.specialty == null ? '모든 고민' : t.specialty!.label;
    final lv = t.trainLevel;
    final head = '${t.name} 님 $what 실력 Lv$lv';
    if (lv >= 5) return '$head · 최고 실력이에요';
    if (t.specialty == null && lv == 3) return '$head · 이제 어떤 고민이든 딱 맞아요';
    return head;
  }

  /// 상점 역술가 줄 끝에 붙일 훈련 안내. 만능 역술가는 실력 3이 되면 모든 고민이 딱 맞으므로
  /// 그 전까지 몇 번 더 훈련하면 되는지 알려 준다. 전문 역술가나 이미 3 이상이면 null.
  static String? trainHintFor(Teller t) {
    if (t.specialty != null) return null;
    final left = 3 - t.trainLevel;
    if (left <= 0) return null;
    return '훈련 $left번이면 모든 고민이 딱 맞아요';
  }

  /// 업그레이드한 [i] 번(0부터) 부스를 알리는 말.
  static String boothUpgradeMessage(int i, Booth b) {
    final head = '${i + 1}번 부스 Lv${b.level} · 상담 속도 ×${b.speed.toStringAsFixed(2)}';
    return b.level >= 5 ? '$head · 최고 단계예요' : head;
  }

  /// 상점 부스 줄 설명 끝: 지금 속도와 업그레이드하면 될 속도. 최고 단계면 그렇게 알린다.
  static String boothSpeedLabel(int level) {
    String sp(int l) => (1.0 + 0.25 * (l - 1)).toStringAsFixed(2);
    return level >= 5 ? '속도 ×${sp(level)} · 최고 단계예요' : '속도 ×${sp(level)} → ×${sp(level + 1)}';
  }

  /// 상점 인테리어 줄 설명: 지금 상담료 보너스와 사면 될 보너스.
  static String decorLabelFor(int decor) {
    if (decor >= 5) return '화분과 소품으로 꾸몄어요. 상담료 +${decor * 10}% · 최고 단계예요';
    return '화분과 소품으로 꾸밉니다. 상담료 +${decor * 10}% → +${(decor + 1) * 10}%';
  }

  /// 인테리어를 산 뒤 알리는 말.
  String get decorMessage => '인테리어 Lv$decor · 상담료 +${decor * 10}%${decor >= 5 ? ' · 최고 단계예요' : ''}';

  /// 방금 지은 마지막 부스를 알리는 말. 앉은 역술가가 있으면 이름을, 없으면 고용하라고 덧붙인다.
  String get buildMessage {
    final i = booths.length - 1;
    final t = booths[i].tellerIndex;
    final head = '${i + 1}번 부스를 지었어요';
    return t == null ? '$head · 역술가를 고용하면 앉아요' : '$head · ${tellers[t].name} 님이 앉았어요';
  }

  bool build() {
    if (booths.length >= maxBooths) return false;
    if (!spend(buildCost)) return false;
    final idle = _idleTeller();
    booths.add(Booth(tellerIndex: idle));
    notifyListeners();
    save();
    return true;
  }

  int? _idleTeller() {
    final seated = booths.map((b) => b.tellerIndex).whereType<int>().toSet();
    for (var i = 0; i < tellers.length; i++) {
      if (!seated.contains(i)) return i;
    }
    return null;
  }

  /// 자리 바꾸기 알림 문구. seatTeller 를 부르기 전에 계산한다.
  /// 다른 부스의 역술가와 바꾸면 두 사람 이름을, 쉬던 역술가를 앉히면 쉬러 가는 사람까지 알려 준다.
  String seatMessage(int boothIndex, int tellerIndex) {
    final t = tellers[tellerIndex];
    final curIndex = booths[boothIndex].tellerIndex;
    final from = boothOf(tellerIndex);
    final cur = curIndex == null ? null : tellers[curIndex];
    final where = '${boothIndex + 1}번 부스';
    if (from != null && cur != null) {
      return '${t.name} 님과 ${cur.name} 님이 자리를 바꿨어요 · ${t.name} 님은 이제 $where';
    }
    if (from != null) return '${t.name} 님이 $where로 옮겼어요 · ${from + 1}번 부스는 비었어요';
    if (cur != null) return '${t.name} 님이 $where에 앉았어요 · ${cur.name} 님은 쉬어요';
    return '${t.name} 님이 $where에 앉았어요 · 잘하는 건 ${t.specialty?.label ?? '모든 고민'}';
  }

  /// 부스 [boothIndex] 에 역술가 [tellerIndex] 를 앉힌다.
  /// 그 역술가가 다른 부스에 있으면 두 부스의 역술가를 서로 바꾼다. null 이면 부스를 비운다.
  void seatTeller(int boothIndex, int? tellerIndex) {
    final b = booths[boothIndex];
    if (tellerIndex != null) {
      final from = booths.indexWhere((x) => x.tellerIndex == tellerIndex);
      if (from == boothIndex) return;
      if (from >= 0) booths[from].tellerIndex = b.tellerIndex;
    }
    b.tellerIndex = tellerIndex;
    notifyListeners();
    save();
  }

  /// 역술가가 앉아 있는 부스 번호 (없으면 null).
  int? boothOf(int tellerIndex) {
    final i = booths.indexWhere((b) => b.tellerIndex == tellerIndex);
    return i < 0 ? null : i;
  }

  /// 상점 역술가 줄에 보여 줄 자리: 'N번 부스' 또는 '쉬는 중'.
  String seatLabel(int tellerIndex) {
    final b = boothOf(tellerIndex);
    return b == null ? '쉬는 중' : '${b + 1}번 부스';
  }

  /// 손님을 골랐을 때, 앉아 있는 역술가 중 이 고민에 딱 맞는 사람이 없으면 알려 줄 말.
  /// 쉬는 역술가 중에 맞는 사람이 있으면 자리를 바꾸라고, 아무도 없으면 고용·훈련을 권한다.
  /// 앉은 역술가 중 맞는 사람이 있거나, 앉은 역술가가 아무도 없으면 null.
  String? noMatchHintFor(Worry w) {
    final seated = <int>{for (final b in booths) if (b.tellerIndex != null) b.tellerIndex!};
    if (seated.isEmpty) return null;
    if (seated.any((i) => i < tellers.length && isMatch(tellers[i], w))) return null;
    for (var i = 0; i < tellers.length; i++) {
      if (!seated.contains(i) && isMatch(tellers[i], w)) {
        return '${tellers[i].name} 님이 ${w.label} 고민을 잘해요 · 부스를 길게 눌러 앉혀요';
      }
    }
    return '${w.label} 고민에 딱 맞는 역술가가 없어요 · 상점에서 고용하거나 훈련해요';
  }

  /// 비어 있는(역술가가 안 앉은) 부스 수.
  int get freeBooths => booths.where((b) => b.tellerIndex == null).length;

  /// 상점 '역술가 고용' 줄 끝에 붙는 말: 새 역술가가 바로 앉는지, 쉬게 되는지.
  String get hireHint => hireHintFor(free: freeBooths, idle: idleTellers, canBuild: booths.length < maxBooths);

  static String hireHintFor({required int free, required int idle, required bool canBuild}) {
    if (free > 0) return '빈 부스 $free개 · 바로 앉아요';
    final rest = idle > 0 ? ' (쉬는 역술가 $idle명)' : '';
    return canBuild ? '빈 부스가 없어 쉬게 돼요 · 부스를 먼저 지어요$rest' : '빈 부스가 없어 쉬게 돼요$rest';
  }

  int get idleTellers => tellers.length - booths.where((b) => b.tellerIndex != null).length;

  bool upgradeBooth(int i) {
    final b = booths[i];
    if (b.level >= 5) return false;
    if (!spend(boothUpgradeCost(b))) return false;
    b.level += 1;
    notifyListeners();
    save();
    return true;
  }

  bool trainTeller(int i) {
    final t = tellers[i];
    if (!t.canTrain) return false;
    if (!spend(trainCost(t))) return false;
    t.train();
    notifyListeners();
    save();
    return true;
  }

  bool buyDecor() {
    if (decor >= 5) return false;
    if (!spend(decorCost)) return false;
    decor += 1;
    notifyListeners();
    save();
    return true;
  }

  /// 하루가 끝나기 전 '곧 끝나요' 알림을 띄우는 남은 시간(초).
  static const lastCallSeconds = 10.0;

  /// 시간을 흘린다. 남은 시간이 [lastCallSeconds] 아래로 처음 내려간 순간에만 true.
  bool tick(double dt) {
    final before = dayLength - dayTime;
    dayTime += dt;
    final after = dayLength - dayTime;
    return before > lastCallSeconds && after <= lastCallSeconds && after > 0;
  }

  bool get dayOver => dayTime >= dayLength;

  /// 하루 끝 정산: 별과 보너스를 계산해 바로 지급한다. (보너스는 오늘 수입 기록에 넣지 않는다)
  void closeDay() {
    lastStars = starsFor(earned: earnedToday, goal: dayGoal, angry: angryToday);
    lastBonus = bonusFor(lastStars, dayGoal);
    coins += lastBonus;
    if (lastStars > 0) rep += lastStars;
    totalStars += lastStars;
    // 첫 기록(0냥)은 '새 기록'으로 치지 않는다: 1일차에 늘 뜨면 의미가 없다.
    lastWasRecord = bestDayEarned > 0 && earnedToday > bestDayEarned;
    if (earnedToday > bestDayEarned) bestDayEarned = earnedToday;
    lastDayDiff = prevDayEarned == null ? null : earnedToday - prevDayEarned!;
    prevDayEarned = earnedToday;
    notifyListeners();
    save();
  }

  void finishTutorial() {
    if (tutorialDone) return;
    tutorialDone = true;
    save();
  }

  void nextDay() {
    day += 1;
    dayTime = 0;
    servedToday = 0;
    matchedToday = 0;
    matchStreak = 0;
    bestStreak = 0;
    missedToday = 0;
    servedByTeller = {};
    worriesToday = {};
    earnedToday = 0;
    angryToday = 0;
    repAtDayStart = rep;
    notifyListeners();
    save();
  }

  /// 결산 화면의 '오늘의 역술가'. 두 명 이상이 손님을 받은 날, 가장 많이 받은 역술가(같으면 먼저 고용한 쪽).
  static String? topTellerFor(List<Teller> tellers, Map<int, int> served) {
    final active = served.entries.where((e) => e.value > 0 && e.key >= 0 && e.key < tellers.length).toList();
    if (active.length < 2) return null;
    active.sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key));
    final best = active.first;
    return '오늘의 역술가: ${tellers[best.key].name} 님 · 손님 ${best.value}명';
  }

  String? get topTeller => topTellerFor(tellers, servedByTeller);

  /// 역술가 고르기 창에 붙는 '오늘 손님 N명'. 오늘 아직 한 명도 안 받았으면 null.
  String? servedTodayLabel(int tellerIndex) {
    final n = servedByTeller[tellerIndex] ?? 0;
    return n > 0 ? '오늘 손님 $n명' : null;
  }

  /// 결산 화면의 '내일을 위한 한마디'. 오늘 가장 아쉬웠던 점 하나만 고른다(없으면 null).
  static String? tipFor({
    required int served,
    required int matched,
    required int angry,
    required int missed,
    required int stars,
  }) {
    if (missed >= 3) return '자리가 없어 돌아간 손님이 많았어요. 상점에서 부스를 늘리거나 업그레이드해 상담을 빠르게 해 보세요.';
    if (angry >= 2) return '화난 손님이 있었어요. 발밑 막대가 짧은 손님부터 먼저 받아 보세요.';
    if (served >= 4 && matched * 2 < served) return '딱 맞는 상담이 적었어요. 손님을 누르면 맞는 부스에 분홍 ♥ 테두리가 떠요.';
    if (stars == 3) return '완벽한 하루였어요! 역술가를 훈련하면 더 많은 고민에 딱 맞게 상담해요.';
    return null;
  }

  String? get dayTip => tipFor(
        served: servedToday,
        matched: matchedToday,
        angry: angryToday,
        missed: missedToday,
        stars: lastStars,
      );

  /// 결산 화면에서 내일 처음 오는 손님을 미리 알려 준다([d]일차 결산 기준). 새 손님이 없으면 null.
  static String? nextGuestsFor(int d) {
    if (d == 1) return '내일부터 학생과 직장인 손님이 와요 · 학생은 참을성이 짧아요';
    if (d == 2) return '내일부터 할머니 손님도 와요 · 걸음이 느려요';
    return null;
  }

  String? get nextGuests => nextGuestsFor(day);

  /// 새 날을 열 때 띄우는 안내. 2·3일차는 새 손님 소식도 함께.
  String get dayStartMessage {
    final head = '$day일차 시작! 오늘 목표 $dayGoal냥';
    if (day == 2) return '$head · 학생과 직장인 손님이 와요';
    if (day == 3) return '$head · 할머니 손님도 와요(걸음이 느려요)';
    return head;
  }

  /// 안내 글이 길면 조금 더 오래 보여 준다(1.8초~3.5초).
  static int toastMillis(String msg) =>
      (1800 + (msg.length - 20).clamp(0, 1000) * 60).clamp(1800, 3500);

  /// 결산 화면의 '어제와 비교' 한 줄. 어제 기록이 없으면(1일차, 예전 저장본) null.
  static String? diffMessage(int? diff) {
    if (diff == null) return null;
    if (diff > 0) return '어제보다 $diff냥 더 벌었어요';
    if (diff < 0) return '어제보다 ${-diff}냥 덜 벌었어요';
    return '어제와 똑같이 벌었어요';
  }

  String? get dayDiffMessage => diffMessage(lastDayDiff);

  void touch() => notifyListeners();

  // ---------- 저장 ----------
  Map<String, dynamic> toJson() => {
    'coins': coins,
    'rep': rep,
    'day': day,
    'decor': decor,
    'tut': tutorialDone,
    'best': bestDayEarned,
    if (prevDayEarned != null) 'prev': prevDayEarned,
    'total': totalServed,
    'stars': totalStars,
    'tellers': tellers.map((t) => t.toJson()).toList(),
    'booths': booths.map((b) => b.toJson()).toList(),
    if (owner != null) 'owner': owner!.toJson(),
  };

  Future<void> save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(saveKey, jsonEncode(toJson()));
    } catch (_) {
      // 저장소가 막힌 환경(일부 웹 뷰)에서는 저장 없이 진행
    }
  }

  Future<bool> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(saveKey);
      if (raw == null) return false;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      owner = CharacterModel.fromJson(j['owner']);
      // 캐릭터만 저장되고 아직 영업한 적 없는 저장본은 새 게임으로 본다.
      if (!j.containsKey('coins')) {
        notifyListeners();
        return false;
      }
      coins = j['coins'] as int;
      rep = j['rep'] as int;
      day = j['day'] as int;
      decor = j['decor'] as int;
      bestDayEarned = (j['best'] as int?) ?? 0;
      prevDayEarned = j['prev'] as int?;
      totalServed = (j['total'] as int?) ?? 0;
      totalStars = (j['stars'] as int?) ?? 0;
      tutorialDone = (j['tut'] as bool?) ?? true; // 예전 저장본은 튜토리얼을 이미 본 것으로
      tellers = (j['tellers'] as List).map((e) => Teller.fromJson(e as Map<String, dynamic>)).toList();
      booths = (j['booths'] as List).map((e) => Booth.fromJson(e as Map<String, dynamic>)).toList();
      repAtDayStart = rep;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> reset() async {
    coins = 120;
    rep = 0;
    day = 1;
    dayTime = 0;
    decor = 0;
    tutorialDone = false;
    lastStars = 0;
    lastBonus = 0;
    bestDayEarned = 0;
    lastWasRecord = false;
    prevDayEarned = null;
    lastDayDiff = null;
    totalServed = 0;
    totalStars = 0;
    tellers = [
      Teller(name: '담비', specialty: null, skills: [1, 1, 1, 1]),
    ];
    booths = [Booth(tellerIndex: 0), Booth()];
    servedToday = 0;
    matchedToday = 0;
    matchStreak = 0;
    bestStreak = 0;
    missedToday = 0;
    servedByTeller = {};
    worriesToday = {};
    earnedToday = 0;
    angryToday = 0;
    repAtDayStart = 0;
    notifyListeners();
    await save();
  }
}
