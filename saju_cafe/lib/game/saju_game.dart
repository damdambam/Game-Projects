import 'dart:math';
import 'dart:ui' hide TextStyle;

import 'package:flutter/painting.dart' show TextStyle;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';

import '../ui/character_sprite.dart' show paintCharacter;
import 'sprites.dart';
import 'state.dart';

const double kWorldW = 180;
const double kWorldH = 300;

/// 부스 자리 (테이블 왼쪽 위 기준). 2열 × 3행.
final List<Vector2> kBoothSlots = [
  Vector2(32, 58),
  Vector2(116, 58),
  Vector2(32, 116),
  Vector2(116, 116),
  Vector2(32, 174),
  Vector2(116, 174),
];

/// 대기석 (손님 발 위치 기준 왼쪽 위)
final List<Vector2> kWaitSeats = [for (var i = 0; i < 5; i++) Vector2(10 + i * 34, 240)];
final Vector2 kDoor = Vector2(82, 300);

final _textStyle = TextPaint(
  style: const TextStyle(fontFamily: 'Galmuri', fontSize: 11, color: Color(0xFFF4EBD9)),
);
final _textFull = TextPaint(
  style: const TextStyle(fontFamily: 'Galmuri', fontSize: 9, color: Color(0xFFFF6B7A)),
);
final _textSmall = TextPaint(
  style: const TextStyle(fontFamily: 'Galmuri', fontSize: 9, color: Color(0xFFFFD45E)),
);

class SajuGame extends FlameGame {
  SajuGame(this.state)
    : super(
        camera: CameraComponent.withFixedResolution(width: kWorldW, height: kWorldH),
      );

  final CafeState state;
  final _rng = Random();
  double _spawnTimer = 2;
  CustomerComponent? selected;
  final List<CustomerComponent?> waiting = List.filled(5, null);
  final List<BoothComponent> boothComps = [];
  bool dayEnded = false;

  /// '영업 끝' 간판이 내려온 뒤 결산 창을 띄우기까지 남은 시간.
  double _closeDelay = -1;
  ClosedSign? _sign;
  int _boothCount = -1;
  int _decorShown = -1;
  final List<Component> _decorComps = [];

  /// 게임이 하루 끝을 알릴 때 UI가 듣는다.
  void Function()? onDayEnd;
  void Function(String msg)? onToast;

  /// 부스를 길게 누르면(또는 역술가 없는 부스를 누르면) UI가 역술가 고르기 창을 연다.
  void Function(int booth)? onBoothMenu;

  /// 카운터 뒤에 서 있는 카페 주인(플레이어 캐릭터).
  final OwnerComponent owner = OwnerComponent();

  /// 지금 상담 중인 부스인가 (상담 중에는 역술가를 바꿀 수 없다).
  bool boothBusy(int i) => i < boothComps.length && boothComps[i].client != null;

  @override
  Color backgroundColor() => const Color(0xFF1B1226);

  @override
  Future<void> onLoad() async {
    Sprites.load();
    camera.viewfinder.anchor = Anchor.topLeft;
    world.add(Background());
    world.add(HintArrow());
    world.add(owner);
    _syncBooths();
    _syncDecor();
    state.addListener(_onState);
  }

  void _onState() {
    _syncBooths();
    _syncDecor();
  }

  void _syncBooths() {
    if (_boothCount != state.booths.length) {
      for (final b in boothComps) {
        b.removeFromParent();
      }
      boothComps.clear();
      for (var i = 0; i < CafeState.maxBooths; i++) {
        final c = BoothComponent(i);
        boothComps.add(c);
        world.add(c);
      }
      _boothCount = state.booths.length;
    }
  }

  void _syncDecor() {
    if (_decorShown == state.decor) return;
    for (final c in _decorComps) {
      c.removeFromParent();
    }
    _decorComps.clear();
    final spots = [Vector2(2, 44), Vector2(164, 44), Vector2(2, 206), Vector2(164, 206), Vector2(84, 206)];
    for (var i = 0; i < state.decor && i < spots.length; i++) {
      final p = SpriteComponent(sprite: Sprites.plant, position: spots[i], priority: 1);
      _decorComps.add(p);
      world.add(p);
    }
    _decorShown = state.decor;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_closeDelay > 0) {
      _closeDelay -= dt;
      if (_closeDelay <= 0) onDayEnd?.call();
    }
    if (dayEnded || paused) return;
    if (state.tick(dt)) onToast?.call('10초 남았어요! 기다리는 손님부터 받아요');
    if (state.dayOver) {
      _endDay();
      return;
    }
    _spawnTimer -= dt;
    if (_spawnTimer <= 0) {
      _spawnTimer = state.spawnInterval * (0.7 + _rng.nextDouble() * 0.6);
      spawn();
    }
  }

  /// 대기석이 꽉 찼을 때 하루 한 번 띄우는 알림.
  static const seatsFullHint = '대기석이 꽉 찼어요 · 손님을 부스로 보내야 새 손님이 들어와요';
  int _seatsFullHintDay = 0;

  /// 대기석 이름표: '대기석 3/5'.
  static String seatsLabel(int filled, int total) => '대기석 $filled/$total';

  /// 대기석에 앉은(또는 걸어오는) 손님 수.
  int get seatsFilled => waiting.where((c) => c != null).length;

  /// 대기석 다섯 칸이 모두 찼는가.
  bool get seatsFull => waiting.every((c) => c != null);

  /// 손님 한 명을 문으로 들여보낸다(자리가 없으면 돌아간다).
  void spawn() {
    final seat = waiting.indexWhere((c) => c == null);
    if (seat < 0) {
      // 대기석이 꽉 찼으면 손님이 문 앞에서 돌아간다.
      state.missed();
      world.add(FloatText('자리가 없네…', Vector2(70, 268), color: const Color(0xFFBFB3D6)));
      return;
    }
    final types = CafeState.typesForDay(state.day);
    final type = types[_rng.nextInt(types.length)];
    final worry = type.worries[_rng.nextInt(type.worries.length)];
    final c = CustomerComponent(
      worry: worry,
      type: type,
      outfit: _rng.nextInt(Sprites.byType[type]!.length),
      seat: seat,
    );
    waiting[seat] = c;
    state.arrived(worry);
    world.add(c);
    ringBell();
    // 마지막 빈자리가 찬 순간, 다음 손님이 돌아가기 전에 하루 한 번 미리 알려 준다.
    if (seatsFull && _seatsFullHintDay != state.day) {
      _seatsFullHintDay = state.day;
      onToast?.call(seatsFullHint);
    }
  }

  /// 손님이 문을 열면 문 위 종이 흔들리고 '딸랑'이 뜬다.
  void ringBell() {
    world.add(DoorBell(Vector2(88, 278)));
    world.add(FloatText('딸랑', Vector2(96, 268), color: const Color(0xFFFFF4C2)));
  }

  void selectCustomer(CustomerComponent c) {
    selected = selected == c ? null : c;
    // 고른 순간 머리 위에 무슨 고민인지 글자로 잠깐 띄운다(그림만으로는 헷갈려서).
    if (selected == c) {
      world.add(FloatText(worryTip(c.worry), c.position + Vector2(-6, -12), color: const Color(0xFFCFE8FF)));
      // 역술가가 앉은 부스가 모두 상담 중이면, 손님을 골라 놓고 헤매지 않게 곧 비는 시간을 알려 준다.
      final left = <double?>[];
      for (var i = 0; i < state.booths.length && i < boothComps.length; i++) {
        final booth = state.booths[i];
        if (booth.tellerIndex == null) continue;
        final busy = boothComps[i].client;
        if (busy == null) {
          left.add(null);
        } else {
          final p = busy.phase == CustomerPhase.inSession ? boothComps[i].progress : 0.0;
          left.add((1 - p.clamp(0.0, 1.0)) * 5 / booth.speed);
        }
      }
      final hint = allBusyHint(left);
      if (hint != null) {
        onToast?.call(hint);
      } else if (state.tutorialDone && _noMatchHintDay != state.day) {
        // 딱 맞는 역술가가 없다는 알림은 하루에 한 번만(매번 뜨면 성가셔서).
        final nm = state.noMatchHintFor(c.worry);
        if (nm != null) {
          _noMatchHintDay = state.day;
          onToast?.call(nm);
        }
      }
    }
  }

  /// '딱 맞는 역술가가 없어요' 알림을 마지막으로 보여 준 날(하루 한 번).
  int _noMatchHintDay = 0;

  /// 역술가가 앉은 부스마다 '비기까지 남은 초'(빈 부스는 null)를 받아,
  /// 모두 상담 중일 때만 가장 빨리 비는 시간을 알려 준다. 빈 부스가 있거나 부스가 없으면 null.
  static String? allBusyHint(List<double?> secondsLeft) {
    if (secondsLeft.isEmpty || secondsLeft.any((s) => s == null)) return null;
    final soonest = secondsLeft.map((s) => s!).reduce(min).ceil().clamp(1, 99);
    return '빈 부스가 없어요 · 약 $soonest초 뒤에 하나 비어요';
  }

  /// 딱 맞는 상담을 받은 손님이 나가며 하는 인사(손님 종류마다 다름).
  static String thanksFor(CustomerType type) => switch (type) {
        CustomerType.regular => '감사합니다!',
        CustomerType.student => '고마워요!',
        CustomerType.worker => '덕분에 힘나요',
        CustomerType.grandma => '고맙구먼',
      };

  /// 기다리다 화나서 나가는 손님의 한마디(손님 종류마다 다름).
  static String grumbleFor(CustomerType type) => switch (type) {
        CustomerType.regular => '너무 오래 걸려요',
        CustomerType.student => '학원 늦겠어요!',
        CustomerType.worker => '회의 가야 해요',
        CustomerType.grandma => '에휴, 다음에 옴세',
      };

  /// 연속이 끊겼을 때 글자 색(회색 보라, 연속 분홍과 짝).
  static const Color streakBrokenColor = Color(0xFFB7AFC9);

  /// 딱 맞는 상담 연속이 3번 이상 이어지다 끊겼을 때 머리 위에 뜨는 글자. 2번 이하면 null(자주 떠서 성가심).
  static String? streakBrokenText(int streakBefore) => streakBefore >= 3 ? '$streakBefore연속 끝' : null;

  /// 손님을 골랐을 때 머리 위에 뜨는 글자. 예: '연애 고민'.
  static String worryTip(Worry w) => '${w.label} 고민';

  /// 손님을 고르지 않고 부스를 눌렀을 때 보낼 손님의 자리 번호. 참을성이 남은 비율이 가장 적은 손님,
  /// 같으면 더 오래 기다린 손님, 그것도 같으면 앞자리. 기다리는 손님이 없으면 null.
  static int? urgentPick(List<({double waited, double patience})?> seats) {
    int? best;
    double bestLeft = 0, bestWaited = 0;
    for (var i = 0; i < seats.length; i++) {
      final s = seats[i];
      if (s == null) continue;
      final left = s.patience <= 0 ? 0.0 : (1 - s.waited / s.patience).clamp(0.0, 1.0);
      if (best == null || left < bestLeft || (left == bestLeft && s.waited > bestWaited)) {
        best = i;
        bestLeft = left;
        bestWaited = s.waited;
      }
    }
    return best;
  }

  /// 손님이 없는데 역술가가 기다리는 빈 부스를 눌렀을 때 알림.
  static const String noCustomerHint = '기다리는 손님이 없어요 · 손님이 오면 이 부스를 눌러요';

  /// 상담 중인 부스를 눌렀을 때 알림. 상담 1번은 5초를 부스 속도로 나눈 만큼 걸린다.
  static String busyBoothHint({required bool walking, required double progress, required double speed}) {
    if (walking) return '손님이 이 부스로 가는 중이에요';
    final left = ((1 - progress.clamp(0.0, 1.0)) * 5 / speed).ceil().clamp(1, 99);
    return '상담 중이에요 · 약 $left초 뒤에 비어요';
  }

  /// 카운터의 주인을 누르면 주인이 폴짝 뛰며 오늘 상황을 알려 준다.
  void tapOwner() {
    if (state.owner == null) return;
    owner.cheer();
    onToast?.call(state.ownerGreeting);
  }

  void tapBooth(int i) {
    if (i >= state.booths.length) {
      onToast?.call('상점에서 부스를 지을 수 있어요');
      return;
    }
    final booth = state.booths[i];
    final comp = boothComps[i];
    if (booth.tellerIndex == null) {
      if (state.idleTellers > 0) {
        onBoothMenu?.call(i);
      } else {
        onToast?.call('이 부스에는 역술가가 없어요. 상점에서 고용하세요');
      }
      return;
    }
    final busy = comp.client;
    if (busy != null) {
      // 전에는 아무 반응이 없어 눌린 건지 몰랐다. 언제 비는지 알려 준다.
      onToast?.call(busyBoothHint(
        walking: busy.phase != CustomerPhase.inSession,
        progress: comp.progress,
        speed: booth.speed,
      ));
      return;
    }
    var c = selected;
    if (c == null || c.phase != CustomerPhase.waiting) {
      // 선택이 없으면 가장 급한 손님(참을성이 가장 적게 남은 손님).
      // 예전엔 가장 오래 기다린 손님이었는데, 학생처럼 참을성이 짧은 손님이 늦게 와도 먼저 화를 내서 바꿨다.
      final idx = urgentPick([
        for (final w in waiting)
          (w != null && w.phase == CustomerPhase.waiting) ? (waited: w.waited, patience: w.patience) : null,
      ]);
      c = idx == null ? null : waiting[idx];
    }
    if (c == null) {
      // 전에는 기다리는 손님이 없을 때 부스를 눌러도 아무 반응이 없어 고장 난 줄 알 수 있었다.
      onToast?.call(noCustomerHint);
      return;
    }
    selected = null;
    waiting[c.seat] = null;
    comp.client = c;
    c.goToBooth(i);
  }

  void finishSession(int boothIndex, CustomerComponent c) {
    final booth = state.booths[boothIndex];
    final t = state.tellers[booth.tellerIndex!];
    final pay = state.payFor(t, c.worry, c.type);
    final match = state.isMatch(t, c.worry);
    final streakBefore = state.matchStreak;
    final milestone = state.earn(pay, match: match, tellerIndex: booth.tellerIndex);
    world.add(FloatText('+$pay${match ? ' ♥' : ''}', c.position + Vector2(0, -10)));
    final broken = match ? null : streakBrokenText(streakBefore);
    if (broken != null) {
      world.add(FloatText(broken, c.position + Vector2(-2, -20), color: streakBrokenColor));
    }
    if (match && state.matchStreak >= 2) {
      world.add(FloatText('${state.matchStreak}연속!', c.position + Vector2(-2, -20), color: const Color(0xFFE88AA8)));
    }
    if (match) {
      final y = state.matchStreak >= 2 ? -30.0 : -20.0;
      world.add(FloatText(thanksFor(c.type), c.position + Vector2(-6, y), color: const Color(0xFFA8E6A1)));
    }
    world.add(CoinBurst(c.position + Vector2(8, 4), count: (pay / 8).round().clamp(3, 9), seed: _rng.nextInt(1 << 30)));
    boothComps[boothIndex].client = null;
    c.leave(happy: match);
    if (match || milestone > 0) owner.cheer();
    if (!state.tutorialDone) {
      state.finishTutorial();
      onToast?.call('잘했어요! 오늘 목표 ${state.dayGoal}냥을 벌어 보세요');
    } else if (milestone == 1) {
      onToast?.call('오늘 목표 달성! ★ ${(state.dayGoal * 1.5).round()}냥이면 별 하나 더');
    } else if (milestone == 2) {
      onToast?.call('별 하나 더! ★★ 화난 손님 없이 끝내면 별 3개');
    }
  }

  void customerAngry(CustomerComponent c) {
    if (waiting[c.seat] == c) waiting[c.seat] = null;
    if (selected == c) selected = null;
    final streakBefore = state.matchStreak;
    state.angry();
    world.add(FloatText('평판 -3', c.position + Vector2(-4, -10), color: const Color(0xFFE0475B)));
    world.add(FloatText(grumbleFor(c.type), c.position + Vector2(-8, -20), color: const Color(0xFFF2A3A3)));
    final broken = streakBrokenText(streakBefore);
    if (broken != null) {
      world.add(FloatText(broken, c.position + Vector2(-2, -30), color: streakBrokenColor));
    }
    c.leave(happy: false);
    owner.sigh();
  }

  void _endDay() {
    dayEnded = true;
    // 상담 중인 손님은 바로 정산, 대기 손님은 돌려보낸다.
    for (var i = 0; i < boothComps.length; i++) {
      final c = boothComps[i].client;
      if (c != null) finishSession(i, c);
    }
    for (var i = 0; i < waiting.length; i++) {
      final c = waiting[i];
      if (c != null) {
        waiting[i] = null;
        c.leave(happy: false);
      }
    }
    selected = null;
    state.closeDay();
    _sign = ClosedSign();
    world.add(_sign!);
    _closeDelay = ClosedSign.showTime;
  }

  void startNextDay() {
    state.nextDay();
    dayEnded = false;
    _closeDelay = -1;
    _sign?.removeFromParent();
    _sign = null;
    _spawnTimer = 1.5;
    onToast?.call(state.dayStartMessage);
  }
}

// ---------------------------------------------------------------- 배경
class Background extends PositionComponent with HasGameReference<SajuGame> {
  Background() : super(priority: -10, size: Vector2(kWorldW, kWorldH));

  final _wall = Paint()..color = const Color(0xFF3A2456);
  final _wallLine = Paint()..color = const Color(0xFF2A1840);
  final _trim = Paint()..color = const Color(0xFF5E3B25);
  final _floorA = Paint()..color = const Color(0xFF8A5A3A);
  final _floorB = Paint()..color = const Color(0xFF7A4E31);
  final _seat = Paint()..color = const Color(0xFF4E2E8A);
  final _seatTop = Paint()..color = const Color(0xFF7A4FC4);
  final _door = Paint()..color = const Color(0xFF1B1226);
  final _mat = Paint()..color = const Color(0xFFE0475B);
  final _sign = Paint()..color = const Color(0xFF1B1226);

  @override
  void render(Canvas canvas) {
    // 벽
    canvas.drawRect(const Rect.fromLTWH(0, 0, kWorldW, 44), _wall);
    for (double x = 6; x < kWorldW; x += 12) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 1, 42), _wallLine);
    }
    canvas.drawRect(const Rect.fromLTWH(0, 42, kWorldW, 3), _trim);
    // 바닥 (나무 마루)
    for (double y = 45; y < kWorldH; y += 8) {
      final odd = ((y - 45) / 8).floor().isOdd;
      canvas.drawRect(Rect.fromLTWH(0, y, kWorldW, 8), odd ? _floorA : _floorB);
      for (double x = odd ? 0 : 20; x < kWorldW; x += 40) {
        canvas.drawRect(Rect.fromLTWH(x, y, 1, 8), _trim);
      }
    }
    // 간판
    canvas.drawRect(const Rect.fromLTWH(50, 8, 80, 22), _sign);
    canvas.drawRect(const Rect.fromLTWH(51, 9, 78, 20), _seat);
    _textStyle.render(canvas, '사주 카페', Vector2(90, 19), anchor: Anchor.center);
    // 등불
    Sprites.lamp.render(canvas, position: Vector2(30, 14));
    Sprites.lamp.render(canvas, position: Vector2(142, 14));
    // 대기석 벤치
    canvas.drawRect(const Rect.fromLTWH(4, 252, 172, 6), _seat);
    canvas.drawRect(const Rect.fromLTWH(4, 252, 172, 2), _seatTop);
    // 대기석 몇 칸이 찼는지: 꽉 차면 빨간 글자로(새 손님이 돌아가요)
    final filled = game.seatsFilled;
    (filled >= game.waiting.length ? _textFull : _textSmall)
        .render(canvas, SajuGame.seatsLabel(filled, game.waiting.length), Vector2(6, 228));
    // 문
    canvas.drawRect(const Rect.fromLTWH(74, 286, 32, 14), _door);
    canvas.drawRect(const Rect.fromLTWH(78, 296, 24, 4), _mat);
  }
}

// ---------------------------------------------------------------- 부스
/// 손님을 고른 동안 부스 표시: 없음 / 빈 부스(노랑) / 딱 맞는 역술가(분홍 ♥).
enum BoothHighlight { none, free, match }

class BoothComponent extends PositionComponent with TapCallbacks, HasGameReference<SajuGame> {
  BoothComponent(this.index) : super(position: kBoothSlots[index] - Vector2(4, 14), size: Vector2(40, 52), priority: 2);

  final int index;
  CustomerComponent? client;
  double progress = 0;

  final _empty = Paint()
    ..color = const Color(0x55F4EBD9)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  final _barBg = Paint()..color = const Color(0xFF1B1226);
  final _bar = Paint()..color = const Color(barNormal);
  final _barMatch = Paint()..color = const Color(barMatch);

  /// 상담 진행 막대 색: 딱 맞는 상담이면 분홍, 아니면 금색.
  static const int barNormal = 0xFFFFD45E;
  static const int barMatch = 0xFFE88AA8;
  static int barColorFor({required bool match}) => match ? barMatch : barNormal;
  final _hl = Paint()
    ..color = const Color(0xAAFFD45E)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;

  bool get built => index < game.state.booths.length;

  @override
  void update(double dt) {
    super.update(dt);
    _glow += dt;
    final c = client;
    if (!built || c == null || c.phase != CustomerPhase.inSession) return;
    final booth = game.state.booths[index];
    progress += dt * booth.speed / 5.0;
    if (progress >= 1) {
      progress = 0;
      game.finishSession(index, c);
    }
  }

  @override
  void render(Canvas canvas) {
    if (!built) {
      canvas.drawRect(Rect.fromLTWH(4, 14, 32, 26), _empty);
      _textSmall.render(canvas, '+', Vector2(20, 27), anchor: Anchor.center);
      return;
    }
    final booth = game.state.booths[index];
    final ti = booth.tellerIndex;
    if (ti != null) {
      final t = game.state.tellers[ti];
      Sprites.tellers[t.spriteIndex]!.render(canvas, position: Vector2(12, 0));
      final icon = t.specialty == null ? Sprites.iconAll : Sprites.worryIcons[t.specialty!.index]!;
      icon.render(canvas, position: Vector2(30, 0));
    }
    Sprites.table.render(canvas, position: Vector2(4, 12));
    Sprites.stool.render(canvas, position: Vector2(14, 40));
    // 레벨 표시
    _textSmall.render(canvas, 'Lv${booth.level}', Vector2(4, 0));
    if (client != null && client!.phase == CustomerPhase.inSession) {
      _renderSparkle(canvas);
      canvas.drawRect(const Rect.fromLTWH(6, 30, 28, 3), _barBg);
      final m = ti != null && game.state.isMatch(game.state.tellers[ti], client!.worry);
      canvas.drawRect(Rect.fromLTWH(6, 30, 28 * progress, 3), m ? _barMatch : _bar);
    }
    final sel = game.selected;
    final hl = highlightFor(
      selected: sel != null && sel.phase == CustomerPhase.waiting,
      hasTeller: ti != null,
      busy: client != null,
      match: sel != null && ti != null && game.state.isMatch(game.state.tellers[ti], sel.worry),
    );
    if (hl == BoothHighlight.free) {
      canvas.drawRect(Rect.fromLTWH(0.5, 0.5, size.x - 1, size.y - 1), _hl);
    } else if (hl == BoothHighlight.match) {
      // 딱 맞는 부스: 분홍 테두리가 반짝이고, 위에 작은 도트 하트
      final on = (_glow * 4).floor() % 2 == 0;
      canvas.drawRect(Rect.fromLTWH(0.5, 0.5, size.x - 1, size.y - 1), on ? _hlMatch : _hlMatchDim);
      _renderHeart(canvas, size.x - 9, 6);
    }
  }

  /// 손님을 고른 동안 이 부스를 어떻게 표시할지. 상담 중이거나 역술가가 없으면 표시 안 함.
  static BoothHighlight highlightFor({
    required bool selected,
    required bool hasTeller,
    required bool busy,
    required bool match,
  }) {
    if (!selected || !hasTeller || busy) return BoothHighlight.none;
    return match ? BoothHighlight.match : BoothHighlight.free;
  }

  final _hlMatch = Paint()
    ..color = const Color(0xFFE88AA8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  final _hlMatchDim = Paint()
    ..color = const Color(0x88E88AA8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  final _heart = Paint()..color = const Color(0xFFE88AA8);

  // 5×4 도트 하트
  static const _heartDots = ['.#.#.', '#####', '.###.', '..#..'];
  void _renderHeart(Canvas canvas, double x, double y) {
    for (var r = 0; r < _heartDots.length; r++) {
      for (var c = 0; c < 5; c++) {
        if (_heartDots[r][c] == '#') canvas.drawRect(Rect.fromLTWH(x + c, y + r, 1, 1), _heart);
      }
    }
  }

  double _glow = 0;

  // 수정 구슬 둘레에서 돌아가며 반짝이는 도트 (구슬은 탁자 기준 x 9~15, y 0~4)
  static const _sparkSpots = [
    [12.0, 10.0],
    [20.0, 11.0],
    [21.0, 15.0],
    [17.0, 9.0],
    [11.0, 14.0],
    [19.0, 18.0],
  ];
  final _sparkY = Paint()..color = const Color(0xFFFFD45E);
  final _sparkW = Paint()..color = const Color(0xFFF4EBD9);
  final _ballGlow = Paint()..color = const Color(0x557A4FC4);

  void _renderSparkle(Canvas canvas) {
    final f = (_glow * 8).floor();
    // 구슬이 은은하게 보라빛으로 빛난다
    if (f % 4 < 2) canvas.drawRect(const Rect.fromLTWH(12, 12, 9, 6), _ballGlow);
    for (var k = 0; k < 2; k++) {
      final p = _sparkSpots[(f + k * 3) % _sparkSpots.length];
      final paint = k == 0 ? _sparkY : _sparkW;
      // 십자 모양 반짝이
      canvas.drawRect(Rect.fromLTWH(p[0], p[1], 1, 1), paint);
      if (f % 2 == 0) {
        canvas.drawRect(Rect.fromLTWH(p[0] - 1, p[1], 1, 1), paint);
        canvas.drawRect(Rect.fromLTWH(p[0] + 1, p[1], 1, 1), paint);
        canvas.drawRect(Rect.fromLTWH(p[0], p[1] - 1, 1, 1), paint);
        canvas.drawRect(Rect.fromLTWH(p[0], p[1] + 1, 1, 1), paint);
      }
    }
  }

  // 짧게 누르면 손님 배정, 길게 누르면 역술가 바꾸기. 길게 누른 뒤 손을 뗄 때는 배정하지 않는다.
  bool _long = false;

  @override
  void onTapDown(TapDownEvent event) => _long = false;

  @override
  void onLongTapDown(TapDownEvent event) {
    _long = true;
    if (!built) {
      game.tapBooth(index);
    } else if (game.boothBusy(index)) {
      game.onToast?.call('상담이 끝난 뒤에 역술가를 바꿀 수 있어요');
    } else {
      game.onBoothMenu?.call(index);
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (!_long) game.tapBooth(index);
    _long = false;
  }
}

// ---------------------------------------------------------------- 손님
enum CustomerPhase { walkingIn, waiting, walkingToBooth, inSession, leaving }

class CustomerComponent extends PositionComponent with TapCallbacks, HasGameReference<SajuGame> {
  CustomerComponent({required this.worry, required this.outfit, required this.seat, this.type = CustomerType.regular})
    : super(position: kDoor.clone(), size: Vector2(16, 24), priority: 5);

  final Worry worry;
  final CustomerType type;
  final int outfit;
  final int seat;
  CustomerPhase phase = CustomerPhase.walkingIn;
  double waited = 0;
  late final double patience = game.state.patience * type.patienceMul;
  int? booth;
  bool _happy = false;
  double _anim = 0;
  Vector2? _target;

  final _sel = Paint()
    ..color = const Color(0xFFFFD45E)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  final _patBg = Paint()..color = const Color(0xFF1B1226);
  final _patOk = Paint()..color = const Color(0xFF5BB46A);
  final _patMid = Paint()..color = const Color(0xFFE8C14A);
  final _patLow = Paint()..color = const Color(0xFFE0475B);

  @override
  Future<void> onLoad() async {
    _target = kWaitSeats[seat] - Vector2(0, 8);
  }

  void goToBooth(int i) {
    booth = i;
    phase = CustomerPhase.walkingToBooth;
    _target = kBoothSlots[i] + Vector2(8, 20);
  }

  void leave({required bool happy}) {
    _happy = happy;
    phase = CustomerPhase.leaving;
    _target = kDoor + Vector2(0, 10);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _anim += dt;
    final t = _target;
    if (t != null) {
      final d = t - position;
      final step = 48 * type.walkMul * dt;
      if (d.length <= step) {
        position.setFrom(t);
        _target = null;
        _arrive();
      } else {
        position += d.normalized() * step;
      }
    }
    if (phase == CustomerPhase.waiting) {
      waited += dt;
      if (waited >= patience) game.customerAngry(this);
    }
    priority = phase == CustomerPhase.inSession ? 4 : 5;
  }

  void _arrive() {
    switch (phase) {
      case CustomerPhase.walkingIn:
        phase = CustomerPhase.waiting;
      case CustomerPhase.walkingToBooth:
        phase = CustomerPhase.inSession;
      case CustomerPhase.leaving:
        removeFromParent();
      default:
        break;
    }
  }

  bool get _moving => _target != null;

  /// 참을성이 35% 아래로 떨어져 곧 화낼 손님인가.
  bool get urgent => phase == CustomerPhase.waiting && isUrgent(waited, patience);

  /// 기다린 시간이 참을성의 65% 를 넘으면 '곧 화냄'.
  static bool isUrgent(double waited, double patience) => waited / patience > 0.65;

  /// 참을성 막대 색 단계: 0 초록(넉넉), 1 노랑(절반 아래), 2 빨강(곧 화냄, 35% 아래).
  static int patienceLevel(double left) {
    if (left < 0.35) return 2;
    if (left < 0.6) return 1;
    return 0;
  }

  /// 곧 화낼 손님은 0.8초마다 0.3초 동안 좌우로 1칸씩 떤다(그 밖에는 0).
  static double shakeAt(double anim, {required bool urgent}) {
    if (!urgent) return 0;
    if (anim % 0.8 >= 0.3) return 0;
    return (anim * 20).floor().isEven ? -1 : 1;
  }

  @override
  void render(Canvas canvas) {
    final frames = Sprites.byType[type]![outfit];
    final step = (_anim * 6 * type.walkMul).floor() % 2;
    final frame = _moving ? frames[step] : frames[0];
    final dx = shakeAt(_anim, urgent: urgent);
    // 걸을 때는 한 칸씩 통통 튄다, 곧 화낼 손님은 좌우로 떤다
    frame.render(canvas, position: Vector2(dx, _moving && step == 1 ? 7 : 8));
    if (phase == CustomerPhase.waiting || phase == CustomerPhase.walkingIn) {
      Sprites.worryIcons[worry.index]!.render(canvas, position: Vector2(4 + dx, -1));
    }
    if (phase == CustomerPhase.leaving) {
      (_happy ? Sprites.iconHappy : Sprites.iconAngry).render(canvas, position: Vector2(4, -1));
    }
    if (phase == CustomerPhase.waiting) {
      final left = (1 - waited / patience).clamp(0.0, 1.0);
      canvas.drawRect(const Rect.fromLTWH(1, 25, 14, 2), _patBg);
      final level = patienceLevel(left);
      canvas.drawRect(
        Rect.fromLTWH(1, 25, 14 * left, 2),
        level == 2 ? _patLow : (level == 1 ? _patMid : _patOk),
      );
    }
    if (game.selected == this) {
      canvas.drawRect(Rect.fromLTWH(-1.5, -2.5, 19, 31), _sel);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (phase == CustomerPhase.waiting) game.selectCustomer(this);
  }
}

// ---------------------------------------------------------------- 떠오르는 글자
class FloatText extends TextComponent {
  FloatText(String text, Vector2 pos, {Color color = const Color(0xFFFFD45E)})
    : super(
        text: text,
        position: pos,
        priority: 20,
        textRenderer: TextPaint(
          style: TextStyle(fontFamily: 'Galmuri', fontSize: 10, color: color),
        ),
      );

  double _life = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _life += dt;
    position.y -= 14 * dt;
    if (_life > 1.1) removeFromParent();
  }
}

// ---------------------------------------------------------------- 동전 튀기
/// 상담이 끝나면 도트 동전이 위로 튀었다가, 화면 위 '냥' 숫자 쪽으로 빨려 올라가며 사라진다.
/// 소리 없이도 '벌었다, 지갑에 들어갔다'는 손맛을 준다.
class CoinBurst extends PositionComponent {
  CoinBurst(Vector2 pos, {required int count, int seed = 0, Vector2? target})
    : _target = (target ?? coinTarget) - pos,
      super(position: pos, priority: 19) {
    final r = Random(seed);
    for (var i = 0; i < count; i++) {
      _p.add([0, 0, (r.nextDouble() - 0.5) * 70, -50 - r.nextDouble() * 40, r.nextDouble() * 0.15, 0, 0]);
    }
  }

  /// 동전이 날아갈 곳(세계 좌표). 게임 화면 바로 위, 왼쪽에 있는 '냥' 숫자 쪽이다.
  static final Vector2 coinTarget = Vector2(16, -6);

  // 각 동전: x, y, 가로 속도, 세로 속도, 출발 지연, 날기 시작한 x, y
  final List<List<double>> _p = [];
  final Vector2 _target;
  double _t = 0;
  static const life = 0.88;

  /// 이 시간부터 동전이 '냥' 쪽으로 날아간다.
  static const flyAt = 0.4;
  final _gold = Paint()..color = const Color(0xFFFFD45E);
  final _shine = Paint()..color = const Color(0xFFFFF4C2);
  final _edge = Paint()..color = const Color(0xFF8A5A1E);

  int get alive => _t < life ? _p.length : 0;

  /// 동전 하나의 지금 자리 (테스트용).
  Vector2 coinAt(int i) => Vector2(_p[i][0], _p[i][1]) + position;

  @override
  void update(double dt) {
    super.update(dt);
    final before = _t;
    _t += dt;
    for (final c in _p) {
      if (_t < c[4]) continue;
      if (_t < flyAt) {
        c[0] += c[2] * dt;
        c[1] += c[3] * dt;
        c[3] += 220 * dt; // 중력
      } else {
        if (before < flyAt) {
          c[5] = c[0];
          c[6] = c[1];
        }
        // 천천히 출발해 점점 빨라지는 곡선(제곱)으로 목표에 닿는다.
        final k = ((_t - flyAt) / (life - flyAt)).clamp(0.0, 1.0);
        final e = k * k;
        c[0] = c[5] + (_target.x - c[5]) * e;
        c[1] = c[6] + (_target.y - c[6]) * e;
      }
    }
    if (_t >= life) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final flip = (_t * 12).floor();
    for (var i = 0; i < _p.length; i++) {
      final c = _p[i];
      if (_t < c[4]) continue;
      final x = c[0].roundToDouble(), y = c[1].roundToDouble();
      // 돌면서 넓었다 좁았다 하는 3×3 동전
      if ((flip + i) % 3 == 0) {
        canvas.drawRect(Rect.fromLTWH(x + 1, y, 1, 3), _edge);
      } else {
        canvas.drawRect(Rect.fromLTWH(x, y, 3, 3), _edge);
        canvas.drawRect(Rect.fromLTWH(x, y, 2, 2), _gold);
        canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), _shine);
      }
    }
  }
}

// ---------------------------------------------------------------- 문 종
/// 문 위에 달린 작은 도트 종. 0.6초 동안 좌우로 흔들리다 사라진다.
class DoorBell extends PositionComponent {
  DoorBell(Vector2 pos) : super(position: pos, priority: 18);
  double _t = 0;
  static const life = 0.6;
  bool get done => _t >= life;
  final _gold = Paint()..color = const Color(0xFFFFD45E);
  final _dark = Paint()..color = const Color(0xFF8A5A1E);

  /// 지금 종이 기울어진 칸 수 (-1, 0, 1).
  int get tilt => done ? 0 : ((_t * 16).floor() % 4 == 0 ? -1 : ((_t * 16).floor() % 4 == 2 ? 1 : 0));

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    if (done) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final dx = tilt.toDouble();
    canvas.drawRect(const Rect.fromLTWH(2, -3, 1, 3), _dark); // 줄
    canvas.drawRect(Rect.fromLTWH(1 + dx, 0, 3, 1), _gold);
    canvas.drawRect(Rect.fromLTWH(0 + dx, 1, 5, 3), _gold);
    canvas.drawRect(Rect.fromLTWH(0 + dx, 4, 5, 1), _dark);
    canvas.drawRect(Rect.fromLTWH(2 - dx, 5, 1, 1), _dark); // 추
  }
}

// ---------------------------------------------------------------- 영업 끝 간판
/// 하루가 끝나면 나무 간판이 위에서 떨어져 통 튀고, 잠시 뒤 결산 창이 열린다.
class ClosedSign extends PositionComponent {
  ClosedSign() : super(position: Vector2(40, -40), size: Vector2(100, 34), priority: 30);
  static const showTime = 1.2;
  static const targetY = 120.0;
  double _vy = 0;
  bool landed = false;
  final _wood = Paint()..color = const Color(0xFF8A5A1E);
  final _woodHi = Paint()..color = const Color(0xFFB07A34);
  final _rope = Paint()..color = const Color(0xFF3A2A1A);
  final _text = TextPaint(
    style: const TextStyle(fontFamily: 'Galmuri', fontSize: 14, color: Color(0xFFFFF4C2)),
  );

  @override
  void update(double dt) {
    super.update(dt);
    if (landed) return;
    _vy += 600 * dt;
    position.y += _vy * dt;
    if (position.y >= targetY) {
      position.y = targetY;
      if (_vy < 60) {
        landed = true;
      } else {
        _vy = -_vy * 0.35; // 통 튀기
      }
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(Rect.fromLTWH(20, -200, 1, 200), _rope);
    canvas.drawRect(Rect.fromLTWH(79, -200, 1, 200), _rope);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), _wood);
    canvas.drawRect(Rect.fromLTWH(2, 2, size.x - 4, size.y - 4), _woodHi);
    canvas.drawRect(Rect.fromLTWH(4, 4, size.x - 8, size.y - 8), _wood);
    _text.render(canvas, '영업 끝', Vector2(size.x / 2, size.y / 2), anchor: Anchor.center);
  }
}

// ---------------------------------------------------------------- 튜토리얼 화살표
/// 첫 상담을 마칠 때까지 "누를 곳"을 위아래로 통통 튀는 화살표로 알려 준다.
class HintArrow extends PositionComponent with HasGameReference<SajuGame> {
  HintArrow() : super(priority: 30, size: Vector2(9, 7));

  double _t = 0;
  bool _show = false;
  final _fill = Paint()..color = const Color(0xFFFFD45E);
  final _edge = Paint()..color = const Color(0xFF1B1226);

  // 아래를 가리키는 9×7 도트 화살표
  static const _map = ['..#####..', '..#ooo#..', '###ooo###', '#ooooooo#', '.#ooooo#.', '..#ooo#..', '...###...'];

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    _show = false;
    final s = game.state;
    if (s.tutorialDone || game.dayEnded) return;
    Vector2? target;
    final sel = game.selected;
    if (sel == null) {
      for (final w in game.waiting) {
        if (w != null && w.phase == CustomerPhase.waiting) {
          target = w.position + Vector2(4, -10);
          break;
        }
      }
    } else {
      for (var i = 0; i < s.booths.length; i++) {
        if (s.booths[i].tellerIndex != null && game.boothComps[i].client == null) {
          target = kBoothSlots[i] + Vector2(12, -24);
          break;
        }
      }
    }
    if (target == null) return;
    _show = true;
    position.setFrom(target + Vector2(0, (_t * 4).floor().isEven ? 0 : 2));
  }

  @override
  void render(Canvas canvas) {
    if (!_show) return;
    for (var y = 0; y < _map.length; y++) {
      for (var x = 0; x < _map[y].length; x++) {
        final ch = _map[y][x];
        if (ch == '.') continue;
        canvas.drawRect(Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1), ch == '#' ? _edge : _fill);
      }
    }
  }
}

// ---------------------------------------------------------------- 주인(플레이어 캐릭터)
/// 플레이어가 만든 캐릭터가 위쪽 두 부스 사이 작은 카운터 뒤에 서 있다.
class OwnerComponent extends PositionComponent with TapCallbacks, HasGameReference<SajuGame> {
  OwnerComponent() : super(position: Vector2(82, 46), size: Vector2(16, 24), priority: 1);

  /// 기뻐서 폴짝 뛰는 시간(초).
  static const double cheerTime = 0.6;

  double _t = 0;
  double _cheer = 0;
  double _sigh = 0;
  final _desk = Paint()..color = const Color(0xFF5E3B25);
  final _deskTop = Paint()..color = const Color(0xFF8A5A3A);
  final _edge = Paint()..color = const Color(0xFF1B1226);

  // 캐릭터 도트(약 300칸)를 매 프레임 새로 칠하지 않도록 한 번 그려 둔 그림을 다시 쓴다.
  Object? _cachedFor;
  Picture? _picture;

  /// 지금 폴짝 뛰는 중인가 (테스트용).
  bool get cheering => _cheer > 0;

  /// 손님이 고민에 딱 맞는 상담을 받고 기뻐 나갈 때 주인도 폴짝 뛴다.
  void cheer() {
    _cheer = cheerTime;
    _sigh = 0;
  }

  /// 한숨 쉬는 시간(초).
  static const double sighTime = 0.9;

  /// 지금 한숨 쉬는 중인가 (테스트용).
  bool get sighing => _sigh > 0;

  /// 손님이 기다리다 화나서 나가면 주인이 어깨를 한 칸 떨구고 '…' 한숨을 쉰다.
  /// 기뻐 뛰는 중이면 그 기쁨을 끊지 않는다.
  void sigh() {
    if (_cheer > 0) return;
    _sigh = sighTime;
  }

  @override
  void onTapUp(TapUpEvent event) => game.tapOwner();

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    if (_cheer > 0) _cheer = (_cheer - dt).clamp(0, cheerTime);
    if (_sigh > 0) _sigh = (_sigh - dt).clamp(0, sighTime);
  }

  Picture? _pictureFor(Object owner) {
    if (!identical(owner, _cachedFor)) {
      _picture?.dispose();
      final rec = PictureRecorder();
      paintCharacter(Canvas(rec), game.state.owner!);
      _picture = rec.endRecording();
      _cachedFor = owner;
    }
    return _picture;
  }

  @override
  void onRemove() {
    _picture?.dispose();
    _picture = null;
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    final owner = game.state.owner;
    if (owner == null) return;
    // 1.2초마다 한 칸 숨쉬듯 들썩, 기쁠 때는 2칸 폴짝
    // 한숨 쉴 때는 1칸 내려앉은 채로 멈춘다
    final double bob = _cheer > 0
        ? -2.0 * sin(pi * (1 - _cheer / cheerTime))
        : _sigh > 0
        ? 1.0
        : ((_t % 1.2) < 0.6 ? 0.0 : 1.0);
    canvas.save();
    canvas.translate(0, bob.roundToDouble());
    canvas.drawPicture(_pictureFor(owner)!);
    canvas.restore();
    if (_cheer > 0) _textSmall.render(canvas, '♪', Vector2(17, -2 + bob.roundToDouble()), anchor: Anchor.center);
    if (_sigh > 0) _textSmall.render(canvas, '…', Vector2(17, -1), anchor: Anchor.center);
    // 카운터: 허리 아래를 가린다
    canvas.drawRect(const Rect.fromLTWH(-6, 17, 28, 9), _edge);
    canvas.drawRect(const Rect.fromLTWH(-5, 18, 26, 7), _desk);
    canvas.drawRect(const Rect.fromLTWH(-5, 18, 26, 2), _deskTop);
    _textSmall.render(canvas, owner.name, Vector2(8, 27), anchor: Anchor.topCenter);
  }
}
