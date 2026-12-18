import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';

void main() {
  test('상담료: 만능 Lv1, 인테리어 0 이면 15냥', () {
    final s = CafeState();
    expect(s.payFor(s.tellers.first, Worry.love), 15);
  });

  test('돈이 모자라면 고용 실패', () {
    final s = CafeState()..coins = 10;
    expect(s.hire(), isFalse);
    expect(s.tellers.length, 1);
  });

  test('고용하면 빈 부스에 앉는다', () {
    final s = CafeState()..coins = 1000;
    expect(s.hire(), isTrue);
    expect(s.booths[1].tellerIndex, 1);
  });
  test('하루 목표: 1일차 100냥, 3일차 218냥, 10일차 757냥', () {
    final s = CafeState();
    expect(s.dayGoal, 100);
    s.day = 3;
    expect(s.dayGoal, 218);
    s.day = 10;
    expect(s.dayGoal, 757);
    expect(CafeState.goalForDay(4), 283);
  });

  test('별: 미달 0, 달성 1, 1.5배 2, 화난 손님 없으면 +1', () {
    expect(CafeState.starsFor(earned: 99, goal: 100, angry: 0), 0);
    expect(CafeState.starsFor(earned: 100, goal: 100, angry: 2), 1);
    expect(CafeState.starsFor(earned: 150, goal: 100, angry: 1), 2);
    expect(CafeState.starsFor(earned: 150, goal: 100, angry: 0), 3);
  });

  test('결산하면 보너스가 돈에 들어간다', () {
    final s = CafeState()
      ..coins = 0
      ..earnedToday = 120
      ..angryToday = 1;
    s.closeDay();
    expect(s.lastStars, 1);
    expect(s.lastBonus, 20);
    expect(s.coins, 20);
  });

  test('손님 종류: 1일차 일반만, 2일차 학생·직장인, 3일차 할머니까지', () {
    expect(CafeState.typesForDay(1), [CustomerType.regular]);
    expect(CafeState.typesForDay(2), contains(CustomerType.worker));
    expect(CafeState.typesForDay(2), isNot(contains(CustomerType.grandma)));
    expect(CafeState.typesForDay(3).length, 4);
  });

  test('직장인은 상담료를 더 낸다 (15냥 → 20냥)', () {
    final s = CafeState();
    expect(s.payFor(s.tellers.first, Worry.work, CustomerType.worker), 20);
    expect(s.payFor(s.tellers.first, Worry.love, CustomerType.student), 12);
  });

  test('역술가 자리 바꾸기: 다른 부스에 있던 역술가를 고르면 서로 바뀐다', () {
    final s = CafeState()..coins = 1000;
    s.hire(); // 1번 역술가가 2번 부스(index 1)에 앉음
    expect(s.booths[0].tellerIndex, 0);
    expect(s.booths[1].tellerIndex, 1);
    s.seatTeller(0, 1);
    expect(s.booths[0].tellerIndex, 1);
    expect(s.booths[1].tellerIndex, 0);
    expect(s.boothOf(0), 1);
  });

  test('쉬는 역술가를 앉히면 원래 역술가는 쉬게 된다', () {
    final s = CafeState()..coins = 5000;
    s.hire(); // 빈 부스에 앉음
    s.hire(); // 빈 부스가 없어 쉼
    expect(s.idleTellers, 1);
    s.seatTeller(0, 2);
    expect(s.booths[0].tellerIndex, 2);
    expect(s.boothOf(0), isNull);
    expect(s.idleTellers, 1);
  });
}
