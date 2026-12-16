// damdap-mvc 템플릿으로 MVC 파일을 생성한다.
// 사용법: dart generate.dart <이름> [이름...] [--dry-run] [--force]
import 'dart:convert';
import 'dart:io';

/// 템플릿 종류 -> lib 아래 출력 폴더
const outputs = {
  'model': 'models',
  'service': 'services',
  'controller': 'controllers',
  'page': 'pages',
};

Never fail(String message) {
  stderr.writeln('오류: $message');
  exit(1);
}

String toSnake(String input) => input
    .trim()
    .replaceAllMapped(
      RegExp(r'([a-z0-9])([A-Z])|([A-Z])([A-Z][a-z])'),
      (m) => '${m[1] ?? m[3]}_${m[2] ?? m[4]}',
    )
    .replaceAll(RegExp(r'[\s\-_]+'), '_')
    .toLowerCase();

String toPascal(String snake) => snake
    .split('_')
    .map((word) => word[0].toUpperCase() + word.substring(1))
    .join();

void main(List<String> args) {
  stdout.encoding = utf8;
  stderr.encoding = utf8;

  final flags = args.where((a) => a.startsWith('--')).toSet();
  final unknown = flags.difference({'--dry-run', '--force'});
  if (unknown.isNotEmpty) fail('알 수 없는 옵션: ${unknown.join(', ')}');

  final names = args.where((a) => !a.startsWith('--')).map(toSnake).toSet();
  if (names.isEmpty) fail('기능 이름이 필요합니다. 예: user_profile');
  for (final name in names) {
    if (!RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)*$').hasMatch(name)) {
      fail('잘못된 이름 "$name": 영문자로 시작하고 영문, 숫자, _ 만 쓸 수 있습니다.');
    }
  }

  if (!File('pubspec.yaml').existsSync()) {
    fail('pubspec.yaml이 없습니다. Flutter 프로젝트 루트에서 실행하세요.');
  }

  final templates = File.fromUri(Platform.script).parent.parent.uri
      .resolve('Templates/');
  final files = <String, String>{};
  for (final MapEntry(key: kind, value: folder) in outputs.entries) {
    final template = File.fromUri(templates.resolve('$kind.dart.tmpl'));
    if (!template.existsSync()) fail('템플릿이 없습니다: ${template.path}');
    final source = template.readAsStringSync();
    for (final name in names) {
      final content = source
          .replaceAll('{{PascalName}}', toPascal(name))
          .replaceAll('{{snake_name}}', name);
      files['lib/$folder/${name}_$kind.dart'] =
          content.endsWith('\n') ? content : '$content\n';
    }
  }

  final existing = files.keys.where((p) => File(p).existsSync()).toList();
  if (existing.isNotEmpty && !flags.contains('--force')) {
    fail('이미 있는 파일이 있어 아무것도 생성하지 않았습니다.\n${existing.join('\n')}');
  }

  final dryRun = flags.contains('--dry-run');
  files.forEach((path, content) {
    if (!dryRun) {
      File(path)
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(content);
    }
    stdout.writeln('${dryRun ? '생성 예정' : '생성'}: $path');
  });
}
