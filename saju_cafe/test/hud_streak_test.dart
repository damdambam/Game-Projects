import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/game/state.dart';
import 'package:saju_cafe/ui/panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('위 막대 연속 표시: 2번 이상 이어질 때만, 끊기면 사라짐', () {
    final s = CafeState();
    expect(s.streakLabel, isNull);
    s.earn(10, match: true);
    expect(s.streakLabel, isNull);
    s.earn(10, match: true);
    expect(s.streakLabel, '♥ 2연속');
    s.earn(10, match: true);
    expect(s.streakLabel, '♥ 3연속');
    s.earn(10, match: false);
    expect(s.streakLabel, isNull);
  });

  testWidgets('Hud: 연속 중이면 hud-streak 보이고, 아니면 숨김', (tester) async {
    final s = CafeState();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Hud(state: s))));
    expect(find.byKey(const Key('hud-streak')), findsNothing);
    s.earn(10, match: true);
    s.earn(10, match: true);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Hud(state: s, key: const Key('h2')))));
    expect(find.text('♥ 2연속'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
