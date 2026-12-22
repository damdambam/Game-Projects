import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';

void main() {
  test('상담 중인 부스 알림: 남은 초를 올림해서 알려 준다', () {
    expect(SajuGame.busyBoothHint(walking: false, progress: 0, speed: 1), '상담 중이에요 · 약 5초 뒤에 비어요');
    expect(SajuGame.busyBoothHint(walking: false, progress: 0.5, speed: 1), '상담 중이에요 · 약 3초 뒤에 비어요');
    expect(SajuGame.busyBoothHint(walking: false, progress: 0, speed: 1.5), '상담 중이에요 · 약 4초 뒤에 비어요');
    expect(SajuGame.busyBoothHint(walking: false, progress: 0.99, speed: 2), '상담 중이에요 · 약 1초 뒤에 비어요');
  });

  test('손님이 아직 걸어가는 중이면 그렇게 알려 준다', () {
    expect(SajuGame.busyBoothHint(walking: true, progress: 0, speed: 1), '손님이 이 부스로 가는 중이에요');
  });
}
