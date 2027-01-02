import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/saju_game.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/models/character_model.dart';

void main() {
  test('주인 인사 문구: 목표 전과 달성 후', () {
    final s = CafeState()..owner = const CharacterModel(name: '담');
    s.earnedToday = 0;
    expect(s.ownerGreeting, '담 사장님 · 오늘 수입 0냥 · 목표까지 ${s.dayGoal}냥');
    s.earnedToday = s.dayGoal;
    expect(s.ownerGreeting, '담 사장님 · 오늘 수입 ${s.dayGoal}냥 · 목표 달성!');
  });

  test('주인을 누르면 폴짝 뛰고 인사가 뜬다, 캐릭터가 없으면 아무 일도 없다', () async {
    final game = SajuGame(CafeState());
    final toasts = <String>[];
    game.onToast = toasts.add;
    await game.onLoad();
    game.tapOwner();
    expect(toasts, isEmpty);
    game.state.owner = const CharacterModel(name: '담');
    game.tapOwner();
    expect(toasts.single, startsWith('담 사장님 · 오늘 수입'));
    expect(game.owner.cheering, isTrue);
  });
}
