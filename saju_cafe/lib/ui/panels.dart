import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../game/state.dart';
import 'character_sprite.dart';

const kInk = Color(0xFFF4EBD9);
const kGold = Color(0xFFFFD45E);
const kPurple = Color(0xFF4E2E8A);
const kViolet = Color(0xFF7A4FC4);
const kDeep = Color(0xFF1B1226);
const kRed = Color(0xFFE0475B);

/// 픽셀 느낌의 각진 버튼.
class PixelButton extends StatelessWidget {
  const PixelButton({super.key, required this.label, required this.onTap, this.enabled = true, this.big = false});
  final String label;
  final VoidCallback? onTap;
  final bool enabled;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final on = enabled && onTap != null;
    return GestureDetector(
      onTap: on ? onTap : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: on ? kGold : const Color(0xFF6B607A),
          border: Border.all(color: kDeep, width: 2),
          boxShadow: const [BoxShadow(color: kDeep, offset: Offset(0, 3))],
        ),
        child: Text(
          label,
          style: TextStyle(color: kDeep, fontSize: big ? 16 : 13),
        ),
      ),
    );
  }
}

class Hud extends StatelessWidget {
  const Hud({super.key, required this.state});
  final CafeState state;

  @override
  Widget build(BuildContext context) {
    final hit = state.earnedToday >= state.dayGoal;
    final (ratio, label, high) = state.goalBar;
    // 목표 전: 금색 / 목표 넘김(1.5배까지 채우는 중): 초록 / 1.5배 넘김: 분홍
    final barColor = high ? const Color(0xFFE88AA8) : hit ? const Color(0xFF5BB46A) : kGold;
    return Container(
      color: kPurple,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Column(
        children: [
          // 첫 줄: 주인 이름(왼쪽)과 지금 이어지는 딱 맞는 상담 연속(오른쪽). 둘 다 없으면 줄 없음.
          if (state.owner != null || state.streakLabel != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  if (state.owner != null) ...[
                    SizedBox(width: 12, height: 18, child: CharacterView(character: state.owner!, scale: 0.75)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${state.owner!.name} 사장님의 카페',
                        key: const Key('hud-owner'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: kGold, fontSize: 12),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (state.streakLabel != null)
                    Text(
                      state.streakLabel!,
                      key: const Key('hud-streak'),
                      style: const TextStyle(color: Color(0xFFE88AA8), fontSize: 12),
                    ),
                ],
              ),
            ),
          Row(
            children: [
              // 냥·평판은 남는 폭 안에서만 그린다. 좁은 폰에서 냥이 다섯 자리를 넘으면
              // 넘치는 대신 살짝 줄여 그린다(일차·남은 시간은 그대로).
              Expanded(
                child: FittedBox(
                  key: const Key('hud-stats'),
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CoinStat(coins: state.coins),
                      const SizedBox(width: 14),
                      RepStat(rep: state.rep),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('${state.day}일차', style: const TextStyle(color: kInk, fontSize: 14)),
              const SizedBox(width: 8),
              _TimeLeft(state: state),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text('목표', style: TextStyle(color: kInk, fontSize: 12)),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: kDeep,
                    border: Border.all(color: kDeep, width: 1),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: ratio,
                    child: Container(key: const Key('goal-fill'), color: barColor),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                key: const Key('goal-label'),
                style: TextStyle(color: hit ? barColor : kInk, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 남은 시간은 매 프레임 바뀌므로 따로 0.25초마다 다시 그린다.
class _TimeLeft extends StatefulWidget {
  const _TimeLeft({required this.state});
  final CafeState state;
  @override
  State<_TimeLeft> createState() => _TimeLeftState();
}

class _TimeLeftState extends State<_TimeLeft> {
  late final Stream<int> _ticks = Stream.periodic(const Duration(milliseconds: 250), (i) => i);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _ticks,
      builder: (_, snap) {
        final left = (CafeState.dayLength - widget.state.dayTime).clamp(0, CafeState.dayLength).ceil();
        // 마지막 10초는 0.5초마다 빨간 바탕/글자를 번갈아 깜빡인다.
        final hurry = left > 0 && left <= CafeState.lastCallSeconds;
        final flash = hurry && ((snap.data ?? 0) ~/ 2).isEven;
        return Container(
          key: const Key('time-left'),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          color: flash ? kRed : kDeep,
          child: Text('$left초', style: TextStyle(color: flash ? kInk : (hurry ? kRed : kInk), fontSize: 14)),
        );
      },
    );
  }
}

/// 전체 화면을 덮는 판넬 틀.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.title, required this.child, this.footer, this.subtitle});
  final String title;

  /// 제목 아래 작은 글(예: 상점의 '가진 돈 N냥').
  final String? subtitle;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: const Color(0xCC000000),
        padding: const EdgeInsets.all(12),
        child: Container(
          decoration: BoxDecoration(
            color: kDeep,
            border: Border.all(color: kGold, width: 3),
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                color: kPurple,
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: kGold, fontSize: 20),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, key: const Key('sheet-subtitle'), style: const TextStyle(color: kInk, fontSize: 12)),
                  ],
                ),
              ),
              Expanded(child: child),
              if (footer != null) Padding(padding: const EdgeInsets.all(10), child: footer),
            ],
          ),
        ),
      ),
    );
  }
}

class ShopPanel extends StatelessWidget {
  const ShopPanel({super.key, required this.state, required this.onClose, required this.onToast, this.onSeat});
  final CafeState state;
  final VoidCallback onClose;
  final void Function(String) onToast;

  /// 부스 줄의 '자리' 버튼: 그 부스의 역술가 고르기 창을 연다.
  final void Function(int booth)? onSeat;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (_, _) {
        final rows = <Widget>[
          _section('가게'),
          _row('역술가 고용', '새 역술가가 옵니다. 전문 분야는 와 봐야 알아요. ${state.hireHint}', state.hireCost, () {
            final ok = state.hire();
            if (ok) {
              final i = state.tellers.length - 1;
              onToast(CafeState.hireMessage(state.tellers[i], seated: state.boothOf(i) != null));
            }
            return ok;
          }),
          _row(
            '부스 짓기 (${state.booths.length}/${CafeState.maxBooths})',
            '상담 부스를 하나 더 놓습니다. 쉬는 역술가가 있으면 바로 앉아요.',
            state.booths.length >= CafeState.maxBooths ? null : state.buildCost,
            () {
              final ok = state.build();
              if (ok) onToast(state.buildMessage);
              return ok;
            },
          ),
          _row(
            '인테리어 Lv${state.decor}',
            CafeState.decorLabelFor(state.decor),
            state.decor >= 5 ? null : state.decorCost,
            () {
              final ok = state.buyDecor();
              if (ok) onToast(state.decorMessage);
              return ok;
            },
          ),
          _section('부스'),
          for (var i = 0; i < state.booths.length; i++)
            _row(
              '${i + 1}번 부스 Lv${state.booths[i].level}',
              '${_seated(i)} · ${CafeState.boothSpeedLabel(state.booths[i].level)}',
              state.booths[i].level >= 5 ? null : state.boothUpgradeCost(state.booths[i]),
              () {
                final ok = state.upgradeBooth(i);
                if (ok) onToast(CafeState.boothUpgradeMessage(i, state.booths[i]));
                return ok;
              },
              extra: onSeat == null ? null : PixelButton(label: '자리', onTap: () => onSeat!(i)),
            ),
          _section('역술가'),
          for (var i = 0; i < state.tellers.length; i++)
            _row(
              '${state.tellers[i].name} · ${state.tellers[i].title}',
              '${state.seatLabel(i)} · 실력 ${_skills(state.tellers[i])}${state.demandLabel(i) == null ? '' : ' · ${state.demandLabel(i)}'}${CafeState.trainHintFor(state.tellers[i]) == null ? '' : ' · ${CafeState.trainHintFor(state.tellers[i])}'}',
              state.tellers[i].canTrain ? state.trainCost(state.tellers[i]) : null,
              () {
                final ok = state.trainTeller(i);
                if (ok) onToast(CafeState.trainMessage(state.tellers[i]));
                return ok;
              },
              buyLabel: '훈련',
            ),
        ];
        return _Sheet(
          title: '상점',
          subtitle: '가진 돈 ${state.coins}냥',
          footer: PixelButton(label: '닫고 영업하기', onTap: onClose, big: true),
          child: ListView(padding: const EdgeInsets.all(10), children: rows),
        );
      },
    );
  }

  String _seated(int booth) {
    final t = state.booths[booth].tellerIndex;
    return t == null ? '역술가 없음' : state.tellers[t].name;
  }

  String _skills(Teller t) => Worry.values.map((w) => '${w.label}${t.skillFor(w)}').join(' ');

  Widget _section(String s) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 4),
    child: Text(s, style: const TextStyle(color: kViolet, fontSize: 14)),
  );

  Widget _row(String title, String desc, int? cost, bool Function() buy, {String buyLabel = '구매', Widget? extra}) {
    final can = cost != null && state.coins >= cost;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1840),
        border: Border.all(color: kPurple, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: kInk, fontSize: 15)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(color: Color(0xFFBFB3D6), fontSize: 12, height: 1.4)),
              ],
            ),
          ),
          if (extra != null) ...[const SizedBox(width: 6), extra],
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelButton(
                label: cost == null ? '최대' : '$buyLabel\n$cost냥',
                enabled: can,
                onTap: () {
                  if (!buy()) onToast('돈이 모자라요');
                },
              ),
              if (cost != null && !can)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    '${CafeState.shortBy(state.coins, cost)}냥 더',
                    key: const Key('shop-short'),
                    style: const TextStyle(color: Color(0xFFFF8A8A), fontSize: 11),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class DaySummary extends StatelessWidget {
  const DaySummary({super.key, required this.state, required this.onNext});
  final CafeState state;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final repDelta = state.rep - state.repAtDayStart;
    Widget line(String a, Widget b) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(a, style: const TextStyle(color: kInk, fontSize: 16)),
          const Spacer(),
          b,
        ],
      ),
    );
    Widget val(String b, [Color c = kInk]) => Text(b, style: TextStyle(color: c, fontSize: 20));
    return _Sheet(
      title: '${state.day}일차 영업 끝',
      footer: PixelButton(label: '다음 날 문 열기', onTap: onNext, big: true),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            StarRow(stars: state.lastStars),
            const SizedBox(height: 4),
            Text(
              state.goalMessage,
              key: const Key('summary-goal'),
              textAlign: TextAlign.center,
              style: TextStyle(color: state.lastStars == 0 ? kRed : kGold, fontSize: 14),
            ),
            if (state.totalStarsLabel != null)
              Text(state.totalStarsLabel!, key: const Key('summary-total-stars'), style: const TextStyle(color: Color(0xFFBFB3D6), fontSize: 12)),
            const SizedBox(height: 10),
            line('상담한 손님', val('${state.servedToday}명')),
            if (state.servedToday > 0)
              Text('그중 딱 맞는 상담 ${state.matchedToday}명 ♥', key: const Key('summary-matched'), style: const TextStyle(color: Color(0xFFE88AA8), fontSize: 12)),
            if (state.bestStreak >= 2)
              Text('최고 ${state.bestStreak}번 연속으로 딱 맞았어요', key: const Key('summary-streak'), style: const TextStyle(color: Color(0xFFE88AA8), fontSize: 12)),
            if (state.missedToday > 0)
              Text('자리가 없어 돌아간 손님 ${state.missedToday}명', key: const Key('summary-missed'), style: const TextStyle(color: Color(0xFFBFB3D6), fontSize: 12)),
            if (state.topTeller != null)
              Text(state.topTeller!, key: const Key('summary-top-teller'), style: const TextStyle(color: kGold, fontSize: 12)),
            if (state.topWorry != null)
              Text(state.topWorry!, key: const Key('summary-top-worry'), style: const TextStyle(color: Color(0xFF8EC9F0), fontSize: 12)),
            line('화나서 간 손님', val('${state.angryToday}명', state.angryToday > 0 ? kRed : kInk)),
            line('오늘 수입', CountUpText(key: const Key('summary-earned'), value: state.earnedToday, suffix: '냥', style: const TextStyle(color: kGold, fontSize: 20))),
            if (state.lastWasRecord)
              const Text('새 기록!', key: Key('summary-record'), style: TextStyle(color: kGold, fontSize: 14))
            else if (state.bestDayEarned > 0)
              Text('최고 기록 ${state.bestDayEarned}냥', key: const Key('summary-best'), style: const TextStyle(color: Color(0xFFBFB3D6), fontSize: 12)),
            if (state.dayDiffMessage != null)
              Text(
                state.dayDiffMessage!,
                key: const Key('summary-diff'),
                style: TextStyle(color: (state.lastDayDiff ?? 0) >= 0 ? const Color(0xFF5BB46A) : const Color(0xFFBFB3D6), fontSize: 12),
              ),
            line('평판', val('${repDelta >= 0 ? '+' : ''}$repDelta', repDelta >= 0 ? const Color(0xFF5BB46A) : kRed)),
            Text(state.repHint, key: const Key('summary-rep'), textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFBFB3D6), fontSize: 12)),
            if (state.dayTip != null) ...[
              const SizedBox(height: 12),
              Container(
                key: const Key('summary-tip'),
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                color: const Color(0x33F2C14E),
                child: Text('내일을 위한 한마디\n${state.dayTip}', textAlign: TextAlign.center, style: const TextStyle(color: kInk, fontSize: 13, height: 1.5)),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 2,
              children: [
                for (final (i, (label, met)) in state.starChecks.indexed)
                  Text(
                    label,
                    key: Key('summary-star-$i${met ? '-met' : ''}'),
                    style: TextStyle(color: met ? kGold : const Color(0xFF7D7396), fontSize: 12, height: 1.5),
                  ),
              ],
            ),
            Text(
              '내일 목표는 ${CafeState.goalForDay(state.day + 1)}냥, 손님이 조금 더 급해져요.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFBFB3D6), fontSize: 12, height: 1.5),
            ),
            if (state.nextGuests != null)
              Text(
                state.nextGuests!,
                key: const Key('summary-next-guests'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF8EC9F0), fontSize: 12, height: 1.5),
              ),
          ],
        ),
      ),
    );
  }
}

class HelpPanel extends StatelessWidget {
  const HelpPanel({super.key, required this.onClose});
  final VoidCallback onClose;

  /// 도움말 줄들. 게임에 새 규칙·표시가 생기면 여기도 함께 고친다(시험이 확인).
  static const steps = [
      '고민을 가진 손님이 대기석에 앉아요. 머리 위 그림이 고민이에요.\n♥ 연애 · 동전 재물 · 가방 직장 · 잎 건강',
      '손님을 누른 뒤 역술가가 있는 부스를 누르면 상담이 시작돼요. 부스만 누르면 가장 급한 손님(막대가 가장 짧은 손님)이 가요.',
      '역술가 옆 그림이 전문 분야예요. 고민과 맞으면 상담료와 평판이 더 올라요. 손님을 누르면 딱 맞는 부스에 분홍 ♥ 테두리가 떠요. 딱 맞는 상담은 부스의 진행 막대도 분홍이에요.',
      '부스를 길게 누르면 다른 역술가로 바꿀 수 있어요. 고민이 많은 분야의 전문가를 앞에 앉혀 보세요.',
      '손님 발밑 막대는 초록 → 노랑 → 빨강으로 줄어요. 다 줄면 화를 내고 나가요. 평판이 떨어져요.',
      '대기석은 다섯 칸이에요(바닥에 대기석 N/5 표시). 꽉 차면 빨간 글자가 되고 새 손님이 그냥 돌아가니 손님을 부지런히 부스로 보내요. 평판이 오를수록 손님이 자주 와요.',
      '2일차부터 학생(급하고 연애 고민), 직장인(돈을 많이 내고 직장 고민), 3일차부터 할머니(느긋하지만 걸음이 느리고 건강 고민)가 와요.',
      '별은 하루에 세 개까지예요. 목표 수입을 넘기면 하나, 목표의 1.5배면 하나 더, 그날 화난 손님이 없었으면 또 하나! 위 막대가 다음 별까지 남은 냥을 보여줘요.',
      '번 돈으로 상점에서 역술가를 고용하고 부스를 늘리고 훈련해요. 지금 살 수 있는 게 있으면 상점 단추에 빨간 ! 가 떠요.',
      '잠깐 자리를 비울 땐 아래 \'쉬기\'를 눌러요. 다른 앱으로 넘어가도 저절로 쉬어요. 쉬기 창에서 홈으로 갈 수도 있어요.',
  ];

  @override
  Widget build(BuildContext context) {
    return _Sheet(
      title: '사주 카페 경영기',
      footer: PixelButton(label: '영업 시작', onTap: onClose, big: true),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    color: kGold,
                    child: Text('${i + 1}', style: const TextStyle(color: kDeep, fontSize: 14)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(steps[i], style: const TextStyle(color: kInk, fontSize: 14, height: 1.5)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 숫자가 0 에서 value 까지 짧게 차르르 올라가는 글자. (결산 '오늘 수입')
class CountUpText extends StatefulWidget {
  const CountUpText({super.key, required this.value, this.suffix = '', this.style, this.duration = const Duration(milliseconds: 900)});
  final int value;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  /// t(0~1) 때 보일 숫자. 처음엔 빠르게, 끝에선 천천히 멈춘다.
  static int valueAt(int value, double t) => (value * Curves.easeOutCubic.transform(t.clamp(0.0, 1.0))).round();

  @override
  State<CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends State<CountUpText> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) => Text('${CountUpText.valueAt(widget.value, _c.value)}${widget.suffix}', style: widget.style),
  );
}

/// 결산 별: 빈 별 세 개가 놓이고, 딴 별이 하나씩 크게 '쿵' 하고 박힌다.
class StarRow extends StatefulWidget {
  const StarRow({super.key, required this.stars});
  final int stars;

  @override
  State<StarRow> createState() => _StarRowState();
}

class _StarRowState extends State<StarRow> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [for (var i = 0; i < 3; i++) SizedBox(width: 52, height: 52, child: Center(child: _star(i)))],
      ),
    );
  }

  Widget _star(int i) {
    const empty = Text('☆', style: TextStyle(color: Color(0xFF6B607A), fontSize: 34));
    if (i >= widget.stars) return empty;
    // 별마다 0.3초씩 늦게 시작, 0.35초 동안 2배 크기에서 제자리로
    final start = 0.15 + i * 0.22;
    final t = ((_c.value - start) / 0.25).clamp(0.0, 1.0);
    if (t <= 0) return empty;
    final scale = 1 + (1 - Curves.easeOutBack.transform(t)) * 1.2;
    return Transform.scale(
      scale: scale.clamp(0.6, 2.4),
      child: const Text('★', style: TextStyle(color: kGold, fontSize: 34)),
    );
  }
}

/// 부스에 앉힐 역술가 고르기. 다른 부스에 있던 역술가를 고르면 두 부스가 서로 바꾼다.
class TellerPicker extends StatelessWidget {
  const TellerPicker({super.key, required this.state, required this.booth, required this.busy, required this.onClose, this.onToast});
  final CafeState state;
  final void Function(String msg)? onToast;
  final int booth;
  final bool Function(int booth) busy;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final cur = state.booths[booth].tellerIndex;
    return _Sheet(
      title: '${booth + 1}번 부스에 앉힐 역술가',
      footer: PixelButton(label: '닫기', onTap: onClose, big: true),
      child: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              '손님 고민과 전문 분야가 맞으면 상담료와 평판이 더 올라요.',
              style: TextStyle(color: Color(0xFFBFB3D6), fontSize: 12, height: 1.4),
            ),
          ),
          for (var i = 0; i < state.tellers.length; i++) _tellerRow(i, cur),
        ],
      ),
    );
  }

  Widget _tellerRow(int i, int? cur) {
    final t = state.tellers[i];
    final at = state.boothOf(i);
    final where = at == null ? '쉬는 중' : '${at + 1}번 부스';
    final here = i == cur;
    final locked = at != null && at != booth && busy(at);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: here ? const Color(0xFF3A2456) : const Color(0xFF2A1840),
        border: Border.all(color: here ? kGold : kPurple, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${t.name} · ${t.title}', style: const TextStyle(color: kInk, fontSize: 15)),
                const SizedBox(height: 4),
                Text(
                  '$where · ${Worry.values.map((w) => '${w.label}${t.skillFor(w)}').join(' ')}',
                  style: const TextStyle(color: Color(0xFFBFB3D6), fontSize: 12),
                ),
                if (state.servedTodayLabel(i) != null) ...[
                  const SizedBox(height: 2),
                  Text(state.servedTodayLabel(i)!, key: Key('picker-served-$i'), style: const TextStyle(color: kGold, fontSize: 12)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          PixelButton(
            label: here ? '여기 있음' : (locked ? '상담 중' : (at == null ? '앉히기' : '바꾸기')),
            enabled: !here && !locked,
            onTap: () {
              final msg = state.seatMessage(booth, i);
              state.seatTeller(booth, i);
              onClose();
              onToast?.call(msg);
            },
          ),
        ],
      ),
    );
  }
}


/// 위쪽 '냥' 숫자. 돈이 늘면 숫자가 잠깐 커졌다가 돌아와서, 날아온 동전이 '들어갔다'는 느낌을 준다.
/// 동전이 날아오는 시간(약 0.5초)에 맞춰 조금 늦게 커진다.
class CoinStat extends StatefulWidget {
  const CoinStat({super.key, required this.coins});

  final int coins;

  @override
  State<CoinStat> createState() => _CoinStatState();
}

class _CoinStatState extends State<CoinStat> {
  bool _pop = false;
  Timer? _timer;

  @override
  void didUpdateWidget(CoinStat old) {
    super.didUpdateWidget(old);
    if (widget.coins > old.coins) {
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 450), () {
        if (!mounted) return;
        setState(() => _pop = true);
        _timer = Timer(const Duration(milliseconds: 160), () {
          if (mounted) setState(() => _pop = false);
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('냥', style: TextStyle(color: kInk, fontSize: 12)),
      const SizedBox(width: 4),
      AnimatedScale(
        key: const Key('hud-coins'),
        scale: _pop ? 1.3 : 1.0,
        duration: const Duration(milliseconds: 120),
        alignment: Alignment.centerLeft,
        child: Text('${widget.coins}', style: const TextStyle(color: kGold, fontSize: 18)),
      ),
    ],
  );
}

/// 위 막대의 평판 숫자. 평판이 오르면 잠깐 초록으로 커지고, 떨어지면 잠깐 빨갛게 바뀐다.
class RepStat extends StatefulWidget {
  const RepStat({super.key, required this.rep});

  final int rep;

  /// 평소 평판 색.
  static const normalColor = Color(0xFFFF9EB0);
  static const upColor = Color(0xFF7BD88A);
  static const downColor = Color(0xFFE0475B);

  /// 반짝이는 시간.
  static const flash = Duration(milliseconds: 600);

  @override
  State<RepStat> createState() => _RepStatState();
}

class _RepStatState extends State<RepStat> {
  int _dir = 0; // 1 오름, -1 내림, 0 평소
  Timer? _timer;

  @override
  void didUpdateWidget(RepStat old) {
    super.didUpdateWidget(old);
    if (widget.rep != old.rep) {
      _timer?.cancel();
      setState(() => _dir = widget.rep > old.rep ? 1 : -1);
      _timer = Timer(RepStat.flash, () {
        if (mounted) setState(() => _dir = 0);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Color get color => _dir > 0 ? RepStat.upColor : (_dir < 0 ? RepStat.downColor : RepStat.normalColor);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('평판', style: TextStyle(color: kInk, fontSize: 12)),
      const SizedBox(width: 4),
      AnimatedScale(
        scale: _dir > 0 ? 1.25 : 1.0,
        duration: const Duration(milliseconds: 120),
        alignment: Alignment.centerLeft,
        child: Text('${widget.rep}', key: const Key('hud-rep'), style: TextStyle(color: color, fontSize: 18)),
      ),
    ],
  );
}

/// 잠깐 쉬기 창. '쉬기' 버튼을 누르거나 앱이 뒤로 가면(아이폰에서 다른 앱으로 전환·잠금) 뜬다.
/// 쉬는 동안 손님 참을성·영업 시간이 멈춘다.
class PausePanel extends StatelessWidget {
  const PausePanel({super.key, required this.onResume, this.summary, this.onHome});
  final VoidCallback onResume;

  /// '홈으로' 단추를 눌렀을 때. 없으면 단추를 숨긴다.
  final VoidCallback? onHome;

  /// 오늘 영업 상황(CafeState.pauseSummary). 없으면 줄을 숨긴다.
  final String? summary;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: const Color(0xCC000000),
        alignment: Alignment.center,
        child: Container(
          width: 260,
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
          decoration: BoxDecoration(
            color: kDeep,
            border: Border.all(color: kGold, width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('잠깐 쉬는 중', style: TextStyle(color: kGold, fontSize: 20)),
              const SizedBox(height: 10),
              const Text(
                '손님들도 차 한 잔 마시며 기다려요.\n영업 시간이 멈춰 있어요.',
                textAlign: TextAlign.center,
                style: TextStyle(color: kInk, fontSize: 13, height: 1.5),
              ),
              if (summary != null) ...[
                const SizedBox(height: 12),
                Text(
                  summary!,
                  key: const Key('pause-summary'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: kGold, fontSize: 13, height: 1.5),
                ),
              ],
              const SizedBox(height: 16),
              PixelButton(key: const Key('pause-resume'), label: '계속하기', onTap: onResume, big: true),
              if (onHome != null) ...[
                const SizedBox(height: 10),
                PixelButton(key: const Key('pause-home'), label: '홈으로', onTap: onHome!),
                const SizedBox(height: 6),
                const Text(
                  '번 돈과 상점에서 산 것은 저장돼요.\n오늘 영업은 처음부터 다시 열어요.',
                  key: Key('pause-home-note'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFBFB3D6), fontSize: 11, height: 1.4),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 아래 막대의 '상점' 단추. 지금 돈으로 살 수 있는 게 있으면 오른쪽 위에 빨간 '!' 표시가 붙는다.
class ShopButton extends StatelessWidget {
  const ShopButton({super.key, required this.state, required this.onTap});
  final CafeState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (_, _) {
        final show = state.canBuySomething;
        return Stack(
          clipBehavior: Clip.none,
          fit: StackFit.passthrough, // 아래 막대에서 단추가 남은 너비를 다 차지하도록
          children: [
            PixelButton(key: const Key('shop-button'), label: '상점', onTap: onTap, big: true),
            if (show)
              Positioned(
                right: -4,
                top: -6,
                child: IgnorePointer(
                  child: Container(
                    key: const Key('shop-badge'),
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: kRed,
                      border: Border.all(color: kDeep, width: 2),
                    ),
                    child: const Text('!', style: TextStyle(color: kInk, fontSize: 11, height: 1)),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
