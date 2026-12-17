import 'dart:ui' as ui;

import 'package:flame/components.dart';

import 'state.dart';

/// 모든 픽셀 그림은 여기서 문자 지도로 직접 그린다.
/// '.' 은 투명, 나머지 문자는 [_palette] 의 색.
const Map<String, int> _palette = {
  'k': 0xFF1B1226, // 외곽선
  'w': 0xFFF4EBD9, // 흰색
  's': 0xFFF0C8A0, // 피부
  'S': 0xFFC98F6B, // 피부 그림자
  'h': 0xFF3B2A1E, // 머리카락
  'p': 0xFF7A4FC4, // 자수정 보라
  'P': 0xFF4E2E8A, // 짙은 보라
  'y': 0xFFFFD45E, // 촛불 노랑
  'o': 0xFFE8913A, // 주황
  'r': 0xFFE0475B, // 빨강
  'b': 0xFF4C8DE0, // 파랑
  'g': 0xFF5BB46A, // 초록
  'G': 0xFF367A47, // 짙은 초록
  'n': 0xFF8A5A3A, // 나무
  'N': 0xFF5E3B25, // 짙은 나무
  'c': 0xFFB8E4F0, // 수정 구슬
  'C': 0xFF6FB3D2, // 수정 구슬 그림자
  'm': 0xFF9A8FB0, // 회보라
};

ui.Image _bake(List<String> rows, {Map<String, int> swap = const {}}) {
  final h = rows.length;
  var w = 0;
  for (final r in rows) {
    if (r.length > w) w = r.length;
  }
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec);
  final paint = ui.Paint()..isAntiAlias = false;
  for (var y = 0; y < h; y++) {
    final row = rows[y].replaceAll(' ', '.');
    for (var x = 0; x < row.length; x++) {
      final ch = row[x];
      if (ch == '.') continue;
      final color = swap[ch] ?? _palette[ch];
      if (color == null) continue;
      paint.color = ui.Color(color);
      canvas.drawRect(ui.Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1), paint);
    }
  }
  return rec.endRecording().toImageSync(w, h);
}

const _customer = [
  '................',
  '......kkkk......',
  '.....khhhhk.....',
  '....khhhhhhk....',
  '....khsssshk....',
  '....ksksskSk....',
  '....kssssssk....',
  '.....kSsssk.....',
  '....kAAAAAAk....',
  '...kAAAAAAAAk...',
  '...kAkAAAAkAk...',
  '...ksk BBBkskk..',
  '....kkBBBBkk....',
  '.....kBkkBk.....',
  '.....kNk.kNk....',
  '.....kk...kk....',
];

const _customerB = [
  '................',
  '......kkkk......',
  '.....khhhhk.....',
  '....khhhhhhk....',
  '....khsssshk....',
  '....ksksskSk....',
  '....kssssssk....',
  '.....kSsssk.....',
  '....kAAAAAAk....',
  '...kAAAAAAAAk...',
  '...kAkAAAAkAk...',
  '...ksk BBBksk...',
  '....kkBBBBkk....',
  '.....kBkkBk.....',
  '......kNkNk.....',
  '......kk.kk.....',
];

const _student = [
  '................',
  '......kkkk......',
  '.....khhhhk.....',
  '....khhhhhhk....',
  '....khhsshhk....',
  '....ksksskSk....',
  '....kssssssk....',
  '.....kSsssk.....',
  '....kAAwwAAk....',
  '...koAAArAAAk...',
  '...koAAArAAAk...',
  '...kskAAAAksk...',
  '....kkBBBBkk....',
  '.....kBkkBk.....',
  '.....kNk.kNk....',
  '.....kk...kk....',
];

const _worker = [
  '................',
  '......kkkk......',
  '.....khhhhk.....',
  '....khhhhhhk....',
  '....khhsssSk....',
  '....ksksskSk....',
  '....kssssssk....',
  '.....kSsssk.....',
  '....kAwrrwAk....',
  '...kAAwrrwAAk...',
  '...kAkAwwAkAk...',
  '...kskAAAAkskkk.',
  '....kkBBBBkkNNk.',
  '.....kBkkBk.kkk.',
  '.....kNk.kNk....',
  '.....kk...kk....',
];

const _grandma = [
  '......kkk.......',
  '.....kmmmk......',
  '.....kkkkkk.....',
  '....kmmmmmmk....',
  '....kmsssmmk....',
  '....ksksskSk....',
  '....kssssssk....',
  '.....kSsSsk.....',
  '....kAAAAAAk....',
  '...kAAAAAAAAk...',
  '...kAkAAAAkAkk..',
  '...kskBBBBksNk..',
  '....kBBBBBBkNk..',
  '....kBBBBBBkNk..',
  '.....kNk.kNkNk..',
  '.....kk...kkkk..',
];

/// 걷기 두 번째 장면: 아래 두 줄(발)만 바꾼다.
List<String> _stepFrame(List<String> rows, List<String> feet) => [
  ...rows.sublist(0, rows.length - feet.length),
  ...feet,
];

const _teller = [
  '.......kk.......',
  '......kyyk......',
  '.....kPPPPk.....',
  '....kPPPPPPk....',
  '...kkkkkkkkkk...',
  '....khsssshk....',
  '....ksksskSk....',
  '....kssssssk....',
  '.....kSsssk.....',
  '....kTTTTTTk....',
  '...kTTTyTTTTk...',
  '...kTTTTTTTTk...',
  '...ksTTTTTTsk...',
  '...kTTTTTTTTk...',
  '...kTTTTTTTTk...',
  '....kkkkkkkk....',
];

const _table = [
  '..........kkkk..................',
  '.........kccwck.................',
  '........kcccccCk................',
  '........kcCcccCk................',
  '.........kCCCCk.................',
  'kkkkkkkkkkNNNNkkkkkkkkkkkkkkkkkk',
  'kpppppppppppppppppppppppppppppyk',
  'kpPpPpPpPpPpPpPpPpPpPpPpPpPpPyyk',
  'kPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPk',
  'knnnnnnnnnnnnnnnnnnnnnnnnnnnnnnk',
  'kNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNk',
  'kkNkkkkkkkkkkkkkkkkkkkkkkkkkkNkk',
  '..Nk........................kN..',
  '..Nk........................kN..',
  '..Nk........................kN..',
  '..kk........................kk..',
];

const _stool = ['..kkkkkkkk..', '.knnnnnnnnk.', '.kNNNNNNNNk.', '..kNk..kNk..', '..kNk..kNk..', '..kk....kk..'];

const _plant = [
  '....kk..kk....',
  '...kgGk kgGk..',
  '..kgggkkgggk..',
  '...kgGgggGk...',
  '..kggkgGkggk..',
  '...kkgGgGkk...',
  '.....kGGk.....',
  '....kooook....',
  '....knnnnk....',
  '.....kNNk.....',
  '.....kkkk.....',
];

const _lamp = ['...kk...', '..kyyk..', '.kyyyyk.', '.kyowyk.', '..kyyk..', '...kk...', '...kk...', '..kNNk..'];

// 고민 아이콘 8x8
const _iconLove = ['.kk..kk.', 'krrkkrrk', 'krwrrrrk', 'krrrrrrk', '.krrrrk.', '..krrk..', '...kk...', '........'];
const _iconMoney = ['..kkkk..', '.kyyyyk.', 'kyykkyyk', 'kykyyyyk', 'kyykkyyk', 'kyyyykyk', '.kykkyk.', '..kkkk..'];
const _iconWork = ['..kkkk..', '..k..k..', 'kkkkkkkk', 'knnnnnnk', 'knnyynnk', 'kNNNNNNk', 'kNNNNNNk', 'kkkkkkkk'];
const _iconHealth = ['..kkkk..', '..kgGk..', 'kkkgGkkk', 'kggggggk', 'kGGggGGk', 'kkkgGkkk', '..kgGk..', '..kkkk..'];
const _iconAll = ['...kk...', '..kyyk..', 'kkkyykkk', 'kyyyyyyk', '.kyyyyk.', '.kykkyk.', 'kyk..kyk', 'kk....kk'];
const _iconAngry = ['k.k..k.k', '.k....k.', 'k.k..k.k', '........', '.krrrrk.', 'krrkkrrk', 'krk..krk', '.k....k.'];
const _iconHappy = ['........', '.kk..kk.', 'kyyk kyy', '........', 'k......k', '.k....k.', '..kkkk..', '........'];

class Sprites {
  Sprites._();
  static late Sprite table;
  static late Sprite stool;
  static late Sprite plant;
  static late Sprite lamp;
  static late Map<int, Sprite> worryIcons; // Worry.index -> icon
  static late Sprite iconAll;
  static late Sprite iconAngry;
  static late Sprite iconHappy;
  static late List<List<Sprite>> customers; // 옷색 변형 × 2프레임 (일반 손님)
  static late Map<CustomerType, List<List<Sprite>>> byType; // 종류 → 옷색 변형 × 2프레임
  static late Map<int, Sprite> tellers; // 전문분야 index(4=만능) -> sprite

  static const _outfits = [
    [0xFFE0475B, 0xFF4C8DE0],
    [0xFF5BB46A, 0xFF3B2A1E],
    [0xFFFFD45E, 0xFF7A4FC4],
    [0xFF4C8DE0, 0xFF1B1226],
    [0xFFE8913A, 0xFF367A47],
    [0xFFF4EBD9, 0xFF8A5A3A],
  ];
  static const _studentOutfits = [
    [0xFF2E3F7A, 0xFF5A5A70],
    [0xFF7A2E3F, 0xFF3B2A1E],
  ];
  static const _workerOutfits = [
    [0xFF5A5F73, 0xFF3A3F50],
    [0xFF2B3550, 0xFF1B1226],
  ];
  static const _grandmaOutfits = [
    [0xFF9C5BB0, 0xFF8A5A3A],
    [0xFF5BB46A, 0xFF5E3B25],
  ];
  static const _robe = [0xFFE0475B, 0xFFFFB13B, 0xFF4C8DE0, 0xFF5BB46A, 0xFF7A4FC4];

  static void load() {
    table = Sprite(_bake(_table));
    stool = Sprite(_bake(_stool));
    plant = Sprite(_bake(_plant));
    lamp = Sprite(_bake(_lamp));
    worryIcons = {
      0: Sprite(_bake(_iconLove)),
      1: Sprite(_bake(_iconMoney)),
      2: Sprite(_bake(_iconWork)),
      3: Sprite(_bake(_iconHealth)),
    };
    iconAll = Sprite(_bake(_iconAll));
    iconAngry = Sprite(_bake(_iconAngry));
    iconHappy = Sprite(_bake(_iconHappy.map((r) => r.replaceAll(' ', '.')).toList()));
    customers = [
      for (final o in _outfits)
        [
          Sprite(_bake(_fix(_customer), swap: {'A': o[0], 'B': o[1]})),
          Sprite(_bake(_fix(_customerB), swap: {'A': o[0], 'B': o[1]})),
        ],
    ];
    List<List<Sprite>> make(List<String> a, List<String> b, List<List<int>> outfits) => [
      for (final o in outfits)
        [
          Sprite(_bake(_fix(a), swap: {'A': o[0], 'B': o[1]})),
          Sprite(_bake(_fix(b), swap: {'A': o[0], 'B': o[1]})),
        ],
    ];
    byType = {
      CustomerType.regular: customers,
      CustomerType.student: make(
        _student,
        _stepFrame(_student, ['......kNkNk.....', '......kk.kk.....']),
        _studentOutfits,
      ),
      CustomerType.worker: make(_worker, _stepFrame(_worker, ['......kNkNk.....', '......kk.kk.....']), _workerOutfits),
      CustomerType.grandma: make(
        _grandma,
        _stepFrame(_grandma, ['......kNkNkNk...', '......kk.kkkk...']),
        _grandmaOutfits,
      ),
    };
    tellers = {
      for (var i = 0; i < _robe.length; i++) i: Sprite(_bake(_teller, swap: {'T': _robe[i]})),
    };
  }

  static List<String> _fix(List<String> rows) =>
      rows.map((r) => r.replaceAll(' ', 'k').padRight(16, '.').substring(0, 16)).toList();
}
