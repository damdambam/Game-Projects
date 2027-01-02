import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show StringCharacters;

import '../data/character_options.dart';
import '../models/character_model.dart';
import '../services/character_service.dart';

/// 캐릭터 만들기 화면의 단계.
/// 0 = 성별, 1..9 = PartType 순서, 마지막 = 이름.
class CharacterController extends ChangeNotifier {
  CharacterController({CharacterService? service, CharacterModel? initial})
    : _service = service ?? CharacterService(),
      _state = initial ?? const CharacterModel();

  final CharacterService _service;
  CharacterModel _state;
  int _step = 0;
  String? _nameError;
  bool _saving = false;

  static int get stepCount => PartType.values.length + 2;
  static int get nameStep => stepCount - 1;

  CharacterModel get state => _state;
  int get step => _step;
  String? get nameError => _nameError;
  bool get saving => _saving;

  /// 지금 단계가 꾸미는 부위 (성별·이름 단계면 null).
  PartType? get currentPart => (_step >= 1 && _step <= PartType.values.length) ? PartType.values[_step - 1] : null;

  String stepLabel(int i) {
    if (i == 0) return '성별';
    if (i == nameStep) return '이름';
    return PartType.values[i - 1].label;
  }

  void goTo(int i) {
    _step = i.clamp(0, nameStep);
    notifyListeners();
  }

  void next() => goTo(_step + 1);
  void prev() => goTo(_step - 1);

  void selectGender(Gender g) {
    _state = _state.copyWith(gender: g);
    notifyListeners();
  }

  void pick(PartType part, int index) {
    final n = optionsFor(part, _state.gender).length;
    if (index < 0 || index >= n) return;
    _state = _state.withPick(part, index);
    notifyListeners();
  }

  /// 성별·이름은 그대로 두고 모든 부위를 무작위로 고른다.
  /// 지금과 똑같은 모습이 다시 나오면 한 부위를 바꿔, 누를 때마다 모습이 달라지게 한다.
  void randomize([Random? rng]) {
    final r = rng ?? Random();
    final picks = <PartType, int>{
      for (final part in PartType.values) part: r.nextInt(optionsFor(part, _state.gender).length),
    };
    final same = PartType.values.every((p) => picks[p] == _state.pickOf(p));
    if (same) {
      final part = PartType.values[r.nextInt(PartType.values.length)];
      final n = optionsFor(part, _state.gender).length;
      picks[part] = (picks[part]! + 1) % n;
    }
    _state = _state.copyWith(picks: picks);
    notifyListeners();
  }

  void setName(String name) {
    _state = _state.copyWith(name: name);
    if (_nameError != null) _nameError = null;
    notifyListeners();
  }

  /// 이름 검사. 문제가 없으면 null, 있으면 안내 문구.
  static String? validateName(String name) {
    final n = name.trim();
    if (n.isEmpty) return '이름을 적어 주세요';
    // 글자 수는 이름 칸(TextField maxLength)과 똑같이 '눈에 보이는 글자' 단위로 센다.
    if (n.characters.length > kNameMaxLength) return '이름은 $kNameMaxLength글자까지예요';
    return null;
  }

  /// 이름 칸 아래 오른쪽에 보이는 글자 수 'N/8' (눈에 보이는 글자 단위, 앞뒤 빈칸 빼고).
  static String nameCountLabel(String name) => '${name.trim().characters.length}/$kNameMaxLength';

  /// 글자 수가 한도에 닿았는지(더 못 적음).
  static bool nameAtLimit(String name) => name.trim().characters.length >= kNameMaxLength;

  /// 이름이 괜찮으면 저장하고 true. 아니면 안내 문구를 띄우고 false.
  Future<bool> confirm() async {
    final err = validateName(_state.name);
    if (err != null) {
      _nameError = err;
      _step = nameStep;
      notifyListeners();
      return false;
    }
    _saving = true;
    _state = _state.copyWith(name: _state.name.trim());
    notifyListeners();
    try {
      await _service.save(_state);
    } finally {
      _saving = false;
      notifyListeners();
    }
    return true;
  }
}
