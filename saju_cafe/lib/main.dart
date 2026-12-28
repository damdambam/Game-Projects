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
          onCancel: () => nav.pop(),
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

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  final state = CafeState();
  late final SajuGame game;
  bool ready = false;
  bool shopOpen = false;
  bool summaryOpen = false;
  bool helpOpen = false;
  bool pauseOpen = false;
  int? pickerBooth; // 역술가 고르기 창이 열린 부스
  String? toast;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 앱이 화면 뒤로 가면(다른 앱으로 전환, 화면 잠금, 탭 바꾸기) 쉬기 창을 띄운다.
  /// 돌아왔을 때 손님이 화나서 나가 있지 않게 하려는 것.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed || !mounted) return;
    _pause();
  }

  bool get _panelOpen => shopOpen || summaryOpen || helpOpen || pauseOpen || pickerBooth != null;

  /// 다른 창이 하나도 없을 때만 영업을 다시 돌린다.
  void _resumeIfFree() {
    if (!_panelOpen) game.resumeEngine();
  }

  void _pause() {
    // 이미 다른 창 때문에 멈춰 있거나 하루가 끝났으면 쉬기 창은 필요 없다.
    if (!ready || _panelOpen || game.dayEnded) return;
    game.pauseEngine();
    setState(() => pauseOpen = true);
  }

  void _resume() {
    setState(() => pauseOpen = false);
    _resumeIfFree();
  }

  /// 쉬기 창의 '홈으로': 저장한 뒤 홈 화면으로 돌아간다. 오늘 영업은 다음에 Start 하면 처음부터 연다.
  Future<void> _goHome() async {
    final nav = Navigator.of(context);
    await state.save();
    nav.pushReplacement(HomeRoute._fade(const HomeRoute()));
  }

  void _showToast(String msg) {
    setState(() => toast = msg);
    Future.delayed(Duration(milliseconds: CafeState.toastMillis(msg)), () {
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
    _resumeIfFree();
  }

  void _openShop() {
    game.pauseEngine();
    setState(() => shopOpen = true);
  }

  void _closeShop() {
    setState(() => shopOpen = false);
    _resumeIfFree();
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
                      state: state,
                      onShop: _openShop,
                      onPause: _pause,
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
                  TellerPicker(state: state, booth: pickerBooth!, busy: game.boothBusy, onClose: _closePicker, onToast: _showToast),
                if (helpOpen)
                  HelpPanel(
                    onClose: () {
                      setState(() => helpOpen = false);
                      _resumeIfFree();
                    },
                  ),
                if (pauseOpen) PausePanel(onResume: _resume, summary: state.pauseSummary, onHome: _goHome),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.state, required this.onShop, required this.onPause, required this.onHelp});
  final CafeState state;
  final VoidCallback onShop;
  final VoidCallback onPause;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kPurple,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: ShopButton(state: state, onTap: onShop),
          ),
          const SizedBox(width: 8),
          PixelButton(key: const Key('pause-button'), label: '쉬기', onTap: onPause, big: true),
          const SizedBox(width: 8),
          PixelButton(label: '도움말', onTap: onHelp, big: true),
        ],
      ),
    );
  }
}
