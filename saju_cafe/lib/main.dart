import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'app_brand.dart';
import 'game/saju_game.dart';
import 'game/state.dart';
import 'pages/character_create_page.dart';
import 'pages/home_page.dart';
import 'services/character_service.dart';
import 'ui/panels.dart';

void main() {
  runApp(const SajuCafeApp());
}

class SajuCafeApp extends StatelessWidget {
  const SajuCafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppBrand.title,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Galmuri',
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kDeep,
        colorScheme: ColorScheme.fromSeed(seedColor: kPurple, brightness: Brightness.dark),
      ),
      home: const HomeRoute(),
    );
  }
}

/// 앱 첫 화면: 홈 화면을 보여 준다.
/// Start → (캐릭터가 아직 없으면) 캐릭터 만들기 → 게임 화면.
/// 캐릭터가 있으면 Start 는 바로 게임 화면으로 간다.
class HomeRoute extends StatelessWidget {
  const HomeRoute({super.key});

  static PageRouteBuilder<void> _fade(Widget page) => PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
  );

  Future<void> _start(BuildContext context) async {
    final nav = Navigator.of(context);
    final owner = await CharacterService().load();
    if (owner != null) {
      nav.pushReplacement(_fade(const GameScreen()));
      return;
    }
    nav.pushReplacement(
      _fade(
        CharacterCreatePage(
          onDone: (_) => nav.pushReplacement(_fade(const GameScreen())),
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context) async {
    final nav = Navigator.of(context);
    final owner = await CharacterService().load();
    await nav.push(
      _fade(
        CharacterCreatePage(
          initial: owner,
          onDone: (_) => nav.pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HomePage(
      onStart: () => _start(context),
      onEditCharacter: () => _edit(context),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final state = CafeState();
  late final SajuGame game;
  bool ready = false;
  bool shopOpen = false;
  bool summaryOpen = false;
  bool helpOpen = false;
  int? pickerBooth; // 역술가 고르기 창이 열린 부스
  String? toast;

  @override
  void initState() {
    super.initState();
    game = SajuGame(state);
    game.onDayEnd = () => setState(() => summaryOpen = true);
    game.onToast = _showToast;
    game.onBoothMenu = _openPicker;
    state.load().then((had) {
      setState(() {
        ready = true;
        helpOpen = !had;
      });
      if (!had) game.pauseEngine();
    });
  }

  void _showToast(String msg) {
    setState(() => toast = msg);
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted && toast == msg) setState(() => toast = null);
    });
  }

  void _openPicker(int booth) {
    if (game.boothBusy(booth)) {
      _showToast('상담이 끝난 뒤에 역술가를 바꿀 수 있어요');
      return;
    }
    game.pauseEngine();
    setState(() => pickerBooth = booth);
  }

  void _closePicker() {
    setState(() => pickerBooth = null);
    if (!shopOpen && !summaryOpen && !helpOpen) game.resumeEngine();
  }

  void _openShop() {
    game.pauseEngine();
    setState(() => shopOpen = true);
  }

  void _closeShop() {
    setState(() => shopOpen = false);
    if (!summaryOpen) game.resumeEngine();
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) return const Scaffold(body: Center(child: Text('불러오는 중...')));
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Stack(
              children: [
                Column(
                  children: [
                    ListenableBuilder(
                      listenable: state,
                      builder: (_, _) => Hud(state: state),
                    ),
                    Expanded(child: GameWidget(game: game)),
                    _BottomBar(
                      onShop: _openShop,
                      onHelp: () {
                        game.pauseEngine();
                        setState(() => helpOpen = true);
                      },
                    ),
                  ],
                ),
                if (toast != null)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 76,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: kDeep,
                          border: Border.all(color: kGold, width: 2),
                        ),
                        child: Text(toast!, style: const TextStyle(color: kInk, fontSize: 13)),
                      ),
                    ),
                  ),
                if (shopOpen) ShopPanel(state: state, onClose: _closeShop, onToast: _showToast, onSeat: _openPicker),
                if (summaryOpen)
                  DaySummary(
                    state: state,
                    onNext: () {
                      setState(() => summaryOpen = false);
                      game.startNextDay();
                    },
                  ),
                if (pickerBooth != null)
                  TellerPicker(state: state, booth: pickerBooth!, busy: game.boothBusy, onClose: _closePicker),
                if (helpOpen)
                  HelpPanel(
                    onClose: () {
                      setState(() => helpOpen = false);
                      game.resumeEngine();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onShop, required this.onHelp});
  final VoidCallback onShop;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kPurple,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: PixelButton(label: '상점', onTap: onShop, big: true),
          ),
          const SizedBox(width: 8),
          PixelButton(label: '도움말', onTap: onHelp, big: true),
        ],
      ),
    );
  }
}
