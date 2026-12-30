import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saju_cafe/controllers/character_controller.dart';
import 'package:saju_cafe/pages/character_create_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('이름 글자 수는 보이는 글자 단위로, 앞뒤 빈칸은 빼고 센다', () {
    expect(CharacterController.nameCountLabel(''), '0/8');
    expect(CharacterController.nameCountLabel(' 담이 '), '2/8');
    expect(CharacterController.nameCountLabel('담👨‍👩‍👧'), '2/8');
    expect(CharacterController.nameAtLimit('가나다라마바사'), isFalse);
    expect(CharacterController.nameAtLimit('가나다라마바사아'), isTrue);
  });

  testWidgets('이름 단계에서 적는 대로 글자 수가 바뀐다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = CharacterController();
    c.goTo(CharacterController.nameStep);
    await tester.pumpWidget(MaterialApp(home: CharacterCreatePage(controller: c, onDone: (_) {})));
    await tester.pump();
    Text count() => tester.widget<Text>(find.byKey(const Key('name-count')));
    expect(count().data, '0/8');
    await tester.enterText(find.byKey(const Key('name-field')), '담담');
    await tester.pump();
    expect(count().data, '2/8');
  });
}
