import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('새 날 안내에 일차와 오늘 목표, 2·3일차엔 새 손님 소식', () {
    final s = CafeState();
    s.closeDay();
    s.nextDay();
    expect(s.dayStartMessage, contains('2일차 시작! 오늘 목표 ${CafeState.goalForDay(2)}냥'));
    expect(s.dayStartMessage, contains('학생과 직장인'));
    s.closeDay();
    s.nextDay();
    expect(s.dayStartMessage, contains('할머니'));
    s.closeDay();
    s.nextDay();
    expect(s.dayStartMessage, '4일차 시작! 오늘 목표 ${CafeState.goalForDay(4)}냥');
  });

  test('긴 안내는 더 오래 보이되 3.5초를 넘지 않음', () {
    expect(CafeState.toastMillis('짧은 글'), 1800);
    expect(CafeState.toastMillis('가' * 30), 2400);
    expect(CafeState.toastMillis('가' * 200), 3500);
  });
}
