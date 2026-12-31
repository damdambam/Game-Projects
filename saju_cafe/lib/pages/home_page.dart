import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app_brand.dart';
import '../controllers/home_controller.dart';
import '../ui/character_sprite.dart';
import '../ui/panels.dart' show PixelButton;

/// 앱을 열면 처음 뜨는 홈(타이틀) 화면.
/// [onStart] 는 Start 버튼을 누르면 불린다. 보통 게임 화면으로 넘어간다.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.onStart, this.onEditCharacter, this.controller});

  final VoidCallback onStart;

  /// 캐릭터를 이미 만들었을 때 보이는 '캐릭터 꾸미기' 버튼. 꾸미기가 끝나면 홈 화면 내용을 다시 읽는다.
  final Future<void> Function()? onEditCharacter;
  final HomeController? controller;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late final HomeController _controller;
  late final AnimationController _twinkle;

  @override
  void initState() {
    super.initState();
    _controller = (widget.controller ?? HomeController())..initialize();
    _twinkle = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  }

  @override
  void dispose() {
    _twinkle.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBrand.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _twinkle,
              builder: (_, _) => CustomPaint(painter: _SkyPainter(_twinkle.value)),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    final s = _controller.state;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              AnimatedBuilder(
                                animation: _twinkle,
                                builder: (_, child) => Transform.translate(
                                  offset: Offset(0, (math.sin(_twinkle.value * 2 * math.pi) * 3).roundToDouble()),
                                  child: child,
                                ),
                                child: const SizedBox(width: 144, height: 144, child: CustomPaint(painter: _BallPainter())),
                              ),
                              if (s.owner != null) ...[
                                const SizedBox(width: 14),
                                // 내가 만든 카페 주인이 수정 구슬 옆에서 살짝 들썩인다(구슬과 반대 박자).
                                AnimatedBuilder(
                                  animation: _twinkle,
                                  builder: (_, child) => Transform.translate(
                                    offset: Offset(0, ((_twinkle.value * 2) % 1.0) < 0.5 ? 0 : -4),
                                    child: child,
                                  ),
                                  child: CharacterView(key: const Key('home-owner'), character: s.owner!, scale: 4),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            s.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppBrand.titleColor,
                              fontSize: 34,
                              height: 1.2,
                              shadows: [
                                Shadow(color: AppBrand.titleShadow, offset: Offset(3, 3)),
                                Shadow(color: Colors.black, offset: Offset(5, 5)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            s.subtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppBrand.textColor, fontSize: 13),
                          ),
                          const SizedBox(height: 40),
                          SizedBox(
                            width: 200,
                            child: PixelButton(
                              key: const Key('home-start'),
                              label: s.startLabel,
                              onTap: widget.onStart,
                              big: true,
                            ),
                          ),
                          if (s.hasCharacter && widget.onEditCharacter != null) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: 200,
                              child: PixelButton(
                                key: const Key('home-edit-character'),
                                label: '캐릭터 꾸미기',
                                onTap: () async {
                                  await widget.onEditCharacter!();
                                  if (mounted) await _controller.initialize();
                                },
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Text(
                            _controller.isLoading ? ' ' : s.continueHint,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppBrand.textColor.withValues(alpha: 0.7), fontSize: 12),
                          ),
                          if (!_controller.isLoading && s.todayHint != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              s.todayHint!,
                              key: const Key('home-today'),
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppBrand.textColor.withValues(alpha: 0.85), fontSize: 12),
                            ),
                          ],
                          if (!_controller.isLoading && s.bestHint != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              '★ ${s.bestHint}',
                              key: const Key('home-best'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Color(0xFFFFD45E), fontSize: 12),
                            ),
                          ],
                          if (!_controller.isLoading && s.totalHint != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              s.totalHint!,
                              key: const Key('home-total'),
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppBrand.textColor.withValues(alpha: 0.7), fontSize: 12),
                            ),
                          ],
                          if (!_controller.isLoading && s.starsHint != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              '★ ${s.starsHint}',
                              key: const Key('home-stars'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Color(0xFFFFD45E), fontSize: 12),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Positioned(
            right: 10,
            bottom: 8,
            child: SafeArea(
              child: Text(
                AppBrand.version,
                style: TextStyle(color: AppBrand.textColor.withValues(alpha: 0.4), fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 밤하늘 그라데이션 + 네모난 도트 별이 차례로 반짝인다.
class _SkyPainter extends CustomPainter {
  _SkyPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppBrand.backgroundTop, AppBrand.background],
        ).createShader(rect),
    );
    final rnd = math.Random(7); // 늘 같은 자리에 별이 뜨도록 고정 씨앗
    final star = Paint();
    for (var i = 0; i < 46; i++) {
      final x = (rnd.nextDouble() * size.width / 4).floorToDouble() * 4;
      final y = (rnd.nextDouble() * size.height / 4).floorToDouble() * 4;
      final phase = rnd.nextDouble();
      final on = ((t + phase) % 1.0) < 0.5;
      final big = i % 6 == 0;
      star.color = AppBrand.starColor.withValues(alpha: on ? 0.95 : 0.35);
      final s = big ? 4.0 : 2.0;
      canvas.drawRect(Rect.fromLTWH(x, y, s, s), star);
      if (big && on) {
        // 큰 별은 십자 모양으로
        canvas.drawRect(Rect.fromLTWH(x - 4, y, 4, s), star);
        canvas.drawRect(Rect.fromLTWH(x + s, y, 4, s), star);
        canvas.drawRect(Rect.fromLTWH(x, y - 4, s, 4), star);
        canvas.drawRect(Rect.fromLTWH(x, y + s, s, 4), star);
      }
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.t != t;
}

/// 받침 위 수정 구슬을 문자 지도로 그린다(직접 그린 도트).
class _BallPainter extends CustomPainter {
  const _BallPainter();

  static const _map = [
    '.....kkkkkk.....',
    '...kkvvvvvvkk...',
    '..kvvvvvvvvvvk..',
    '.kvvwwvvvvvvvvk.',
    '.kvwwvvvvvvvvvk.',
    'kvvwvvvvvpvvvvvk',
    'kvvvvvvvpppvvvvk',
    'kvvvvvvvvpvvvvvk',
    'kvvvvvvvvvvvvvvk',
    '.kvvvvvvvvvvvdk.',
    '.kvvvvvvvvvvddk.',
    '..kvvvvvvvvddk..',
    '...kkddddddkk...',
    '....kyyyyyyk....',
    '..kkyoyyyyoykk..',
    '.kyyyyyyyyyyyyk.',
  ];

  static const _colors = {
    'k': Color(0xFF1B1226),
    'v': Color(0xFF8E6BE0),
    'd': Color(0xFF5B3BA6),
    'w': Color(0xFFF4EBD9),
    'p': Color(0xFFFFD45E),
    'y': Color(0xFFC98A2E),
    'o': Color(0xFFFFD45E),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final cell = (size.shortestSide / _map.length).floorToDouble();
    final paint = Paint();
    for (var y = 0; y < _map.length; y++) {
      final row = _map[y];
      for (var x = 0; x < row.length; x++) {
        final c = _colors[row[x]];
        if (c == null) continue;
        paint.color = c;
        canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_BallPainter old) => false;
}
