import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _directive = RegExp(r"^\s*(?:import|export|part)\s+'([^']+)'", multiLine: true);

String _normalize(String path) {
  final parts = <String>[];
  for (final part in path.split('/')) {
    if (part == '..') {
      if (parts.isNotEmpty && parts.last != '..') {
        parts.removeLast();
      } else {
        parts.add('..');
      }
    } else if (part != '.' && part.isNotEmpty) {
      parts.add(part);
    }
  }
  return parts.join('/');
}

List<String> _importsOf(String path, String source) {
  final dir = path.contains('/') ? path.substring(0, path.lastIndexOf('/')) : '';
  return [
    for (final match in _directive.allMatches(source))
      if (match.group(1)! case final uri when uri.startsWith('package:') || uri.startsWith('dart:'))
        uri
      else
        _normalize(dir.isEmpty ? match.group(1)! : '$dir/${match.group(1)!}'),
  ];
}

Map<String, String> _sources(String root) => {
  for (final entity in Directory(root).listSync(recursive: true))
    if (entity is File && entity.path.endsWith('.dart'))
      entity.path.replaceAll(r'\', '/').substring(root.length + 1): entity.readAsStringSync(),
};

Map<String, List<String>> _violations(String root, List<String> forbidden) => {
  for (final MapEntry(key: path, value: source) in _sources(root).entries)
    path: [
      for (final uri in _importsOf(path, source))
        if (uri.startsWith('..') || forbidden.any((p) => uri.startsWith('package:$p/'))) uri,
    ],
}..removeWhere((_, uris) => uris.isEmpty);

void main() {
  test('ningún fichero del núcleo importa un fichero 5e', () {
    expect(_violations('packages/core/lib', ['opentrpg', 'opentrpg_dnd5e']), isEmpty);
    expect(
      File('packages/core/pubspec.yaml').readAsStringSync(),
      isNot(contains('opentrpg_dnd5e')),
    );
  });

  test('los requisitos, el disparador y los usos son del núcleo y no saben de 5e', () {
    const files = ['core/requirements/requirement.dart', 'core/ui/requirement_chips.dart'];
    final sources = _sources('packages/core/lib');
    for (final file in files) {
      final source = sources[file];
      expect(source, isNotNull, reason: '$file debe existir en opentrpg_core');
      for (final uri in _importsOf(file, source!)) {
        expect(
          uri.startsWith('package:flutter/') ||
              uri.startsWith('package:material_ui/') ||
              uri.startsWith('dart:') ||
              uri.startsWith('core/') ||
              uri.startsWith('l10n/'),
          isTrue,
          reason: '$file importa $uri',
        );
      }
      for (final word in ['dnd5e', 'Dnd5e', 'D&D', 'spell', 'Spell', 'conjuro']) {
        expect(source.contains(word), isFalse, reason: '$file menciona "$word"');
      }
    }
    final dnd5e = _sources('packages/dnd5e/lib').values.join('\n');
    expect(dnd5e, contains('package:opentrpg_core/core/ui/requirement_chips.dart'));
    expect(dnd5e, isNot(contains('class RequirementChips')));
  });

  test('el módulo 5e no importa el anfitrión', () {
    expect(_violations('packages/dnd5e/lib', ['opentrpg']), isEmpty);
  });

  test('el anfitrión solo arranca la app', () {
    expect(_sources('lib').keys.toSet(), {'main.dart', 'app.dart'});
  });

  test('el test reconoce una importación prohibida', () {
    expect(_importsOf('core/x/y.dart', "import '../../../../dnd5e/lib/dnd5e_ui.dart';\n"), [
      '../../dnd5e/lib/dnd5e_ui.dart',
    ]);
    expect(_importsOf('core/x/y.dart', "import 'package:opentrpg_dnd5e/dnd5e_ui.dart';\n"), [
      'package:opentrpg_dnd5e/dnd5e_ui.dart',
    ]);
    expect(_importsOf('core/x/y.dart', "import '../z.dart';\n"), ['core/z.dart']);
  });
}
