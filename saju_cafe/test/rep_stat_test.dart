import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saju_cafe/ui/panels.dart';

Color _repColor(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('hud-rep'))).style!.color!;

Widget _wrap(int rep) => MaterialApp(home: Scaffold(body: Center(child: RepStat(rep: rep))));

void main() {
  testWidgets('평판이 오르면 잠깐 초록, 0.6초 뒤 평소 색', (tester) async {
    await tester.pumpWidget(_wrap(5));
    expect(_repColor(tester), RepStat.normalColor);
    await tester.pumpWidget(_wrap(7));
    expect(find.text('7'), findsOneWidget);
    expect(_repColor(tester), RepStat.upColor);
    await tester.pump(const Duration(milliseconds: 700));
    expect(_repColor(tester), RepStat.normalColor);
  });

  testWidgets('평판이 떨어지면 잠깐 빨강', (tester) async {
    await tester.pumpWidget(_wrap(5));
    await tester.pumpWidget(_wrap(2));
    expect(_repColor(tester), RepStat.downColor);
    await tester.pump(const Duration(milliseconds: 700));
    expect(_repColor(tester), RepStat.normalColor);
  });
}
