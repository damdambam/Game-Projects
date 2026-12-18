// 캐릭터 꾸미기 선택지를 모두 모아 둔 데이터 파일.
//
// 새 선택지를 넣고 싶으면 이 파일의 목록에 PartOption 하나만 더하면 된다.
// 화면(pages/character_create_page.dart)은 고칠 필요가 없다.
//
// 그림은 16×24 칸짜리 도트 캔버스 위에 겹쳐 그리는 '층(layer)'이다.
// 문자 하나가 한 칸이고 '.' 은 투명, 나머지 문자는 색이다.
// 공통 색은 kCharacterPalette, 선택지마다 다른 색은 PartOption.colors 에 둔다.

/// 캐릭터 도트 캔버스 크기.
const int kCharW = 16;
const int kCharH = 24;

/// 성별. 머리 모양과 하의 선택지가 성별에 따라 달라진다.
enum Gender {
  female('여자'),
  male('남자');

  const Gender(this.label);
  final String label;
}

/// 꾸밀 수 있는 부위. 순서 = 화면에서 고르는 순서.
/// [drawOrder] 가 작을수록 먼저(뒤에) 그린다.
enum PartType {
  face('얼굴형', 3),
  eyes('눈', 4),
  nose('코', 5),
  lips('입술', 6),
  hair('머리', 7),
  top('상의', 2),
  bottom('하의', 1),
  shoes('신발', 0),
  accessory('액세서리', 8);

  const PartType(this.label, this.drawOrder);
  final String label;
  final int drawOrder;
}

/// 16×24 캔버스 위 (x, y) 에서 시작하는 도트 그림 한 장.
class PixelLayer {
  const PixelLayer(this.x, this.y, this.rows);
  final int x;
  final int y;
  final List<String> rows;
}

/// 선택지 하나: 이름 + 그림 층들 + 그 선택지만 쓰는 색.
class PartOption {
  const PartOption({required this.id, required this.label, required this.layers, this.colors = const {}});

  /// 저장할 때 쓰는 이름표. 순서를 바꿔도 저장본이 안 꼬이게 번호 대신 id 로 저장한다.
  final String id;
  final String label;
  final List<PixelLayer> layers;
  final Map<String, int> colors;
}

/// 모든 선택지에 공통으로 쓰는 색.
const Map<String, int> kCharacterPalette = {
  'k': 0xFF1B1226, // 외곽선
  's': 0xFFF0C8A0, // 피부
  'S': 0xFFC98F6B, // 피부 그림자(코)
  'h': 0xFF3B2A1E, // 머리카락
  'w': 0xFFF4EBD9, // 흰색
  'r': 0xFFE0475B, // 빨강(입술)
  'y': 0xFFFFD45E, // 금색
};

// 얼굴은 x=4..11, y=3..11 (8×9 칸). 눈 y=7, 코 y=8, 입 y=9.
const _faceOptions = [
  PartOption(
    id: 'round',
    label: '둥근 얼굴',
    layers: [
      PixelLayer(4, 3, [
        '..kkkk..',
        '.kssssk.',
        'kssssssk',
        'kssssssk',
        'kssssssk',
        'kssssssk',
        'kssssssk',
        '.kssssk.',
        '..kkkk..',
      ]),
    ],
  ),
  PartOption(
    id: 'oval',
    label: '갸름한 얼굴',
    layers: [
      PixelLayer(4, 3, [
        '..kkkk..',
        '.kssssk.',
        'kssssssk',
        'kssssssk',
        'kssssssk',
        'kssssssk',
        '.kssssk.',
        '.kssssk.',
        '..kssk..',
        '...kk...',
      ]),
    ],
  ),
  PartOption(
    id: 'square',
    label: '각진 얼굴',
    layers: [
      PixelLayer(4, 3, [
        '.kkkkkk.',
        'kssssssk',
        'kssssssk',
        'kssssssk',
        'kssssssk',
        'kssssssk',
        'kssssssk',
        'kssssssk',
        '.kkkkkk.',
      ]),
    ],
  ),
];

const _eyeOptions = [
  PartOption(id: 'dot', label: '콕 점눈', layers: [PixelLayer(4, 7, ['..k..k..'])]),
  PartOption(
    id: 'sparkle',
    label: '반짝 큰눈',
    layers: [
      PixelLayer(4, 6, ['.kw..kw.', '.kk..kk.']),
    ],
  ),
  PartOption(
    id: 'smile',
    label: '웃는 눈',
    layers: [
      PixelLayer(4, 6, ['.k....k.', 'k.k..k.k']),
    ],
  ),
];

const _noseOptions = [
  PartOption(id: 'dot', label: '작은 코', layers: [PixelLayer(4, 8, ['....S...'])]),
  PartOption(id: 'wide', label: '동글 코', layers: [PixelLayer(4, 8, ['...SS...'])]),
  PartOption(
    id: 'tall',
    label: '오똑한 코',
    layers: [
      PixelLayer(4, 7, ['....S...', '...SS...']),
    ],
  ),
];

const _lipOptions = [
  PartOption(
    id: 'smile',
    label: '미소',
    layers: [
      PixelLayer(4, 9, ['..r..r..', '...rr...']),
    ],
  ),
  PartOption(id: 'cherry', label: '앵두 입술', layers: [PixelLayer(4, 9, ['...rr...'])], colors: {'r': 0xFFFF6F91}),
  PartOption(
    id: 'open',
    label: '활짝',
    layers: [
      PixelLayer(4, 9, ['..kwwk..', '...kk...']),
    ],
  ),
];

// 머리는 x=3..12 (10칸). 이마를 덮고 옆으로 내려온다.
const _hairFemale = [
  PartOption(
    id: 'long',
    label: '긴 생머리',
    layers: [
      PixelLayer(3, 1, [
        '..hhhhhh..',
        '.hhhhhhhh.',
        'hhhhhhhhhh',
        'hhhhhhhhhh',
        'hh......hh',
        'hh......hh',
        'hh......hh',
        'hh......hh',
        'hh......hh',
        'hh......hh',
        'hh......hh',
        'hh......hh',
        'hh......hh',
        'hh......hh',
      ]),
    ],
  ),
  PartOption(
    id: 'bob',
    label: '단발',
    layers: [
      PixelLayer(3, 1, [
        '..hhhhhh..',
        '.hhhhhhhh.',
        'hhhhhhhhhh',
        'hhhhhhhhhh',
        'hh......hh',
        'hh......hh',
        'hh......hh',
        'hh......hh',
        'hh......hh',
        'hhh....hhh',
      ]),
    ],
  ),
  PartOption(
    id: 'bun',
    label: '똥머리',
    layers: [
      PixelLayer(3, 0, [
        '...hhhh...',
        '...hhhh...',
        '.hhhhhhhh.',
        'hhhhhhhhhh',
        'hhhhhhhhhh',
        'h........h',
        'h........h',
      ]),
    ],
    colors: {'h': 0xFF5E3B25},
  ),
];

const _hairMale = [
  PartOption(
    id: 'short',
    label: '짧은 머리',
    layers: [
      PixelLayer(3, 2, [
        '..hhhhhh..',
        '.hhhhhhhh.',
        '.hhhhhhhh.',
        '.h......h.',
      ]),
    ],
  ),
  PartOption(
    id: 'part',
    label: '가르마',
    layers: [
      PixelLayer(3, 1, [
        '..hhhhhh..',
        '.hhhhhhhh.',
        'hhhhhh.hhh',
        'hhhhhhhhhh',
        'hh......hh',
        'h........h',
      ]),
    ],
    colors: {'h': 0xFF5E3B25},
  ),
  PartOption(
    id: 'curly',
    label: '곱슬머리',
    layers: [
      PixelLayer(3, 0, [
        '..h.hh.h..',
        '.hhhhhhhh.',
        'hhhhhhhhhh',
        'hhhhhhhhhh',
        'hh.hh.hh.h',
        'h........h',
        'h........h',
      ]),
    ],
  ),
];

// 상의는 x=2..13 (12칸), 목부터 허리까지 y=12..17.
const _topShape = [
  '.....ss.....',
  '..kTTTTTTk..',
  '.kTTTTTTTTk.',
  '.kTkTTTTkTk.',
  '.ksTTTTTTsk.',
  '..kTTTTTTk..',
];
const _topOptions = [
  PartOption(
    id: 'tee',
    label: '흰 티셔츠',
    layers: [PixelLayer(2, 12, _topShape)],
    colors: {'T': 0xFFF4EBD9},
  ),
  PartOption(
    id: 'hoodie',
    label: '보라 후드티',
    layers: [
      PixelLayer(2, 12, _topShape),
      PixelLayer(2, 13, ['....w..w....', '....w..w....']),
    ],
    colors: {'T': 0xFF7A4FC4},
  ),
  PartOption(
    id: 'hanbok',
    label: '한복 저고리',
    layers: [
      PixelLayer(2, 12, _topShape),
      PixelLayer(2, 13, ['.....UU.....', '....UUUU....', '.....UU.....']),
    ],
    colors: {'T': 0xFFFFE6A8, 'U': 0xFFE0475B},
  ),
];

// 하의는 x=4..11 (8칸), y=18..21. 다리는 1~2칸, 5~6칸.
const _pants = PartOption(
  id: 'pants',
  label: '청바지',
  layers: [
    PixelLayer(4, 18, ['kBBBBBBk', 'kBBBBBBk', 'kBBkkBBk', 'kBBkkBBk']),
  ],
  colors: {'B': 0xFF4C8DE0},
);
const _shorts = PartOption(
  id: 'shorts',
  label: '반바지',
  layers: [
    PixelLayer(4, 18, ['kBBBBBBk', 'kBBkkBBk', '.ss..ss.', '.ss..ss.']),
  ],
  colors: {'B': 0xFF5BB46A},
);
const _bottomFemale = [
  PartOption(
    id: 'skirt',
    label: '치마',
    layers: [
      PixelLayer(4, 18, ['.kBBBBk.', 'kBBBBBBk', 'kkkkkkkk', '.ss..ss.']),
    ],
    colors: {'B': 0xFFE0475B},
  ),
  _pants,
  _shorts,
];
const _bottomMale = [
  _pants,
  _shorts,
  PartOption(
    id: 'hanbok_pants',
    label: '한복 바지',
    layers: [
      PixelLayer(4, 18, ['kBBBBBBk', 'kBBBBBBk', 'kBBkkBBk', 'kUUkkUUk']),
    ],
    colors: {'B': 0xFFB8E4F0, 'U': 0xFF4E2E8A},
  ),
];

// 신발은 x=4..11, y=22..23.
const _shoeOptions = [
  PartOption(
    id: 'sneakers',
    label: '운동화',
    layers: [
      PixelLayer(4, 22, ['.WW..WW.', 'kWWkkWWk']),
    ],
    colors: {'W': 0xFFF4EBD9},
  ),
  PartOption(
    id: 'loafers',
    label: '구두',
    layers: [
      PixelLayer(4, 22, ['.NN..NN.', 'NNNkkNNN']),
    ],
    colors: {'N': 0xFF5E3B25},
  ),
  PartOption(
    id: 'flower',
    label: '꽃신',
    layers: [
      PixelLayer(4, 22, ['.RR..RR.', 'RYRkkRYR']),
    ],
    colors: {'R': 0xFFFF6F91, 'Y': 0xFFFFD45E},
  ),
];

const _accessoryOptions = [
  PartOption(
    id: 'glasses',
    label: '동그란 안경',
    layers: [
      PixelLayer(4, 6, ['.GG..GG.', 'G..GG..G', '.GG..GG.']),
    ],
    colors: {'G': 0xFF9A8FB0},
  ),
  PartOption(
    id: 'pin',
    label: '별 머리핀',
    layers: [
      PixelLayer(10, 2, ['.y.', 'yyy', '.y.']),
    ],
  ),
  PartOption(
    id: 'necklace',
    label: '수정 목걸이',
    layers: [
      PixelLayer(5, 13, ['.y....y.', '..yyyy..', '...cc...']),
    ],
    colors: {'c': 0xFFB8E4F0},
  ),
];

/// 성별·부위별 선택지 목록. 지금은 부위마다 정확히 3개.
List<PartOption> optionsFor(PartType part, Gender gender) {
  switch (part) {
    case PartType.face:
      return _faceOptions;
    case PartType.eyes:
      return _eyeOptions;
    case PartType.nose:
      return _noseOptions;
    case PartType.lips:
      return _lipOptions;
    case PartType.hair:
      return gender == Gender.female ? _hairFemale : _hairMale;
    case PartType.top:
      return _topOptions;
    case PartType.bottom:
      return gender == Gender.female ? _bottomFemale : _bottomMale;
    case PartType.shoes:
      return _shoeOptions;
    case PartType.accessory:
      return _accessoryOptions;
  }
}

/// 이름 길이 제한(글자 수).
const int kNameMaxLength = 8;
