import 'package:material_ui/material_ui.dart';

import '../data/character_options.dart';
import '../models/character_model.dart';

/// 캐릭터를 도트로 그린다. [cell] 은 도트 한 칸의 크기.
/// Flutter 위젯(미리보기)과 Flame(카페 안 주인) 둘 다 이 함수 하나로 그린다.
void paintCharacter(Canvas canvas, CharacterModel c, {double cell = 1, Offset origin = Offset.zero}) {
  final paint = Paint()..isAntiAlias = false;
  final parts = [...PartType.values]..sort((a, b) => a.drawOrder.compareTo(b.drawOrder));
  for (final part in parts) {
    final opt = c.optionOf(part);
    for (final layer in opt.layers) {
      for (var y = 0; y < layer.rows.length; y++) {
        final row = layer.rows[y];
        for (var x = 0; x < row.length; x++) {
          final ch = row[x];
          if (ch == '.' || ch == ' ') continue;
          final color = opt.colors[ch] ?? kCharacterPalette[ch];
          if (color == null) continue;
          paint.color = Color(color);
          canvas.drawRect(
            Rect.fromLTWH(origin.dx + (layer.x + x) * cell, origin.dy + (layer.y + y) * cell, cell, cell),
            paint,
          );
        }
      }
    }
  }
}

/// 캐릭터를 정수 배율로 키워 보여 주는 위젯.
class CharacterView extends StatelessWidget {
  const CharacterView({super.key, required this.character, this.scale = 6});
  final CharacterModel character;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: kCharW * scale,
      height: kCharH * scale,
      child: CustomPaint(painter: _CharacterPainter(character, scale)),
    );
  }
}

class _CharacterPainter extends CustomPainter {
  _CharacterPainter(this.c, this.cell);
  final CharacterModel c;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) => paintCharacter(canvas, c, cell: cell);

  @override
  bool shouldRepaint(_CharacterPainter old) => true;
}
