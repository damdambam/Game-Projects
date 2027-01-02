import 'package:material_ui/material_ui.dart';

import '../app_brand.dart';
import '../controllers/character_controller.dart';
import '../data/character_options.dart';
import '../models/character_model.dart';
import '../ui/character_sprite.dart';
import '../ui/panels.dart' show PixelButton, kDeep, kGold, kInk, kPurple, kViolet, kRed;

/// 카페 주인(플레이어) 캐릭터를 만들고 꾸미는 화면.
/// 성별 → 얼굴형·눈·코·입술·머리·상의·하의·신발·액세서리 → 이름 순서로 고른다.
/// [onDone] 은 저장이 끝난 뒤 불린다.
/// [onCancel] 이 있으면 제목 줄에 '닫기' 단추가 생겨, 저장하지 않고 나갈 수 있다(꾸미기 때).
class CharacterCreatePage extends StatefulWidget {
  const CharacterCreatePage({super.key, required this.onDone, this.initial, this.controller, this.onCancel});

  final void Function(CharacterModel character) onDone;
  final VoidCallback? onCancel;
  final CharacterModel? initial;
  final CharacterController? controller;

  @override
  State<CharacterCreatePage> createState() => _CharacterCreatePageState();
}

class _CharacterCreatePageState extends State<CharacterCreatePage> {
  late final CharacterController _c;
  late final TextEditingController _name;

  bool get _editing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    _c = widget.controller ?? CharacterController(initial: widget.initial);
    _name = TextEditingController(text: _c.state.name);
  }

  @override
  void dispose() {
    if (widget.controller == null) _c.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    _c.setName(_name.text);
    final ok = await _c.confirm();
    if (ok && mounted) widget.onDone(_c.state);
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold 는 안쪽(body)에서 키보드 높이를 지워 버리므로, Scaffold 바깥에서 먼저 읽어 둔다.
    final keyboard = _keyboardOpen(context);
    return Scaffold(
      backgroundColor: AppBrand.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListenableBuilder(
              listenable: _c,
              builder: (context, _) => Column(
                children: [
                  _titleBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      child: Column(
                        children: [
                          _preview(compact: keyboard),
                          const SizedBox(height: 12),
                          // 아이폰 키보드가 올라오면 화면이 좁아지므로 단계 단추는 잠시 숨겨 이름 칸이 보이게 한다.
                          if (!keyboard) ...[
                            _stepChips(),
                            const SizedBox(height: 12),
                          ],
                          _stepBody(),
                        ],
                      ),
                    ),
                  ),
                  _bottomBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _titleBar() => Container(
    color: kPurple,
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Text(
          _editing ? '캐릭터 꾸미기' : '내 캐릭터 만들기',
          textAlign: TextAlign.center,
          style: const TextStyle(color: kGold, fontSize: 18),
        ),
        // 꾸미기 도중 마음이 바뀌면 저장하지 않고 홈으로 돌아간다(아이폰 웹에는 뒤로 단추가 없다).
        if (widget.onCancel != null)
          Positioned(
            right: 8,
            child: PixelButton(key: const Key('char-close'), label: '닫기', onTap: widget.onCancel),
          ),
      ],
    ),
  );

  /// 화면 아래에 키보드가 떠 있는가.
  bool _keyboardOpen(BuildContext context) => MediaQuery.viewInsetsOf(context).bottom > 80;

  /// [compact] 이면 키보드 때문에 좁아진 화면에 맞춰 미리보기를 작게 그린다.
  Widget _preview({bool compact = false}) {
    final s = _c.state;
    final name = s.name.trim();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: compact ? 6 : 12),
      decoration: BoxDecoration(
        color: const Color(0xFF3A2456),
        border: Border.all(color: kDeep, width: 2),
      ),
      child: Column(
        children: [
          // 발밑에 나무 바닥 한 줄을 깔아 카페 안에 서 있는 느낌을 준다.
          // 오른쪽 위 '무작위' 단추는 고르기 어려울 때 한 번에 모습을 정해 준다(키보드가 뜨면 숨김).
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(width: compact ? 70 : 150, height: compact ? 8 : 14, color: const Color(0xFF8A5A3A)),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: CharacterView(key: const Key('char-preview'), character: s, scale: compact ? 3 : 7),
              ),
            ],
          ),
          if (!compact)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 10, top: 4),
                child: PixelButton(key: const Key('char-random'), label: '무작위', onTap: _c.randomize),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            name.isEmpty ? '이름을 지어 주세요' : '$name 사장님',
            style: TextStyle(color: name.isEmpty ? kInk.withValues(alpha: 0.5) : kGold, fontSize: 15),
          ),
        ],
      ),
    );
  }

  /// 단계 단추를 줄바꿈으로 모두 보여 줘서, 원하는 부위로 한 번에 갈 수 있게 한다.
  Widget _stepChips() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        for (var i = 0; i < CharacterController.stepCount; i++)
          GestureDetector(
            key: Key('step-$i'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _c.goTo(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: i == _c.step ? kGold : kPurple,
                border: Border.all(color: kDeep, width: 2),
              ),
              child: Text(
                _c.stepLabel(i),
                style: TextStyle(color: i == _c.step ? kDeep : kInk, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }

  Widget _stepBody() {
    final step = _c.step;
    final title = '${step + 1}/${CharacterController.stepCount}  ${_c.stepLabel(step)}';
    Widget body;
    if (step == 0) {
      body = Row(
        children: [
          for (final g in Gender.values) ...[
            Expanded(
              child: _choiceCard(
                key: Key('gender-${g.name}'),
                selected: _c.state.gender == g,
                label: g.label,
                child: CharacterView(character: _c.state.copyWith(gender: g), scale: 3),
                onTap: () => _c.selectGender(g),
              ),
            ),
            if (g != Gender.values.last) const SizedBox(width: 8),
          ],
        ],
      );
    } else if (step == CharacterController.nameStep) {
      body = _nameField();
    } else {
      final part = _c.currentPart!;
      final opts = optionsFor(part, _c.state.gender);
      body = Row(
        children: [
          for (var i = 0; i < opts.length; i++) ...[
            Expanded(
              child: _choiceCard(
                key: Key('opt-${part.name}-$i'),
                selected: _c.state.pickOf(part) == i,
                label: opts[i].label,
                child: CharacterView(character: _c.state.withPick(part, i), scale: 3),
                onTap: () => _c.pick(part, i),
              ),
            ),
            if (i != opts.length - 1) const SizedBox(width: 8),
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: kInk, fontSize: 14)),
        const SizedBox(height: 8),
        body,
      ],
    );
  }

  Widget _choiceCard({
    required Key key,
    required bool selected,
    required String label,
    required Widget child,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? kViolet : const Color(0xFF2A1A45),
          border: Border.all(color: selected ? kGold : kDeep, width: selected ? 3 : 2),
        ),
        child: Column(
          children: [
            child,
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(color: selected ? kGold : kInk, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: kInk,
            border: Border.all(color: kDeep, width: 2),
          ),
          child: TextField(
            key: const Key('name-field'),
            controller: _name,
            maxLength: kNameMaxLength,
            style: const TextStyle(color: kDeep, fontSize: 16, fontFamily: 'Galmuri'),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: '사장님 이름 (최대 $kNameMaxLength글자)',
              counterText: '',
            ),
            onChanged: _c.setName,
            onSubmitted: (_) => _confirm(),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                _c.nameError ?? '카페 손님들이 이 이름으로 불러요',
                style: TextStyle(color: _c.nameError != null ? kRed : kInk.withValues(alpha: 0.7), fontSize: 12),
              ),
            ),
            Text(
              CharacterController.nameCountLabel(_c.state.name),
              key: const Key('name-count'),
              style: TextStyle(
                color: CharacterController.nameAtLimit(_c.state.name) ? kGold : kInk.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _bottomBar() {
    final last = _c.step == CharacterController.nameStep;
    return Container(
      color: kPurple,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          PixelButton(key: const Key('char-prev'), label: '이전', onTap: _c.step == 0 ? null : _c.prev, big: true),
          const SizedBox(width: 8),
          Expanded(
            child: last
                ? PixelButton(
                    key: const Key('char-confirm'),
                    label: _editing ? '저장하기' : '이 모습으로 시작',
                    onTap: _c.saving ? null : _confirm,
                    big: true,
                  )
                : PixelButton(key: const Key('char-next'), label: '다음', onTap: _c.next, big: true),
          ),
        ],
      ),
    );
  }
}
