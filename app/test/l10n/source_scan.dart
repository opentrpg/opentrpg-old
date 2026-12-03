import 'dart:io';

const coreRoots = ['packages/core/lib', 'lib', '../desktop/lib'];
const searchRoots = [...coreRoots, 'packages/dnd5e/lib'];

Iterable<File> dartSources(List<String> roots) sync* {
  for (final root in roots) {
    final files = Directory(root).listSync(recursive: true).whereType<File>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      final path = file.path;
      if (!path.endsWith('.dart') || path.endsWith('.g.dart')) continue;
      if (RegExp(r'/l10n/[^/]*_localizations[^/]*\.dart$').hasMatch(path)) continue;
      yield file;
    }
  }
}

final _literal = RegExp(
  r"'(?:[^'\\]|\\.)*'"
  '|'
  r'"(?:[^"\\]|\\.)*"',
);
final _interpolation = RegExp(r'\$\{[^}]*\}|\$\w+');
final _spanish = RegExp('[áéíóúñüÁÉÍÓÚÑÜ¿¡]');
final _uiContext = RegExp(
  r'Text\(|TextSpan\(|labelText:|hintText:|helperText:|errorText:|tooltip:|title:|subtitle:'
  r'|label:|message:|semanticLabel:|semanticsLabel:|content:',
);
final _words = RegExp(r'[A-Za-z]{2,}\s+[A-Za-z]{2,}|(^|[^A-Za-z])[A-Z][a-z]+');

List<String> looseStrings(String source) {
  final found = <String>[];
  for (final line in source.split('\n')) {
    final trimmed = line.trimLeft();
    if (trimmed.startsWith('import ') || trimmed.startsWith('export ')) continue;
    if (trimmed.startsWith('part ')) continue;
    for (final match in _literal.allMatches(line)) {
      final raw = match.group(0)!;
      final text = raw.substring(1, raw.length - 1).replaceAll(_interpolation, ' ');
      final uiText = _uiContext.hasMatch(line) && _words.hasMatch(text.trim());
      if (_spanish.hasMatch(text) || uiText) found.add(raw);
    }
  }
  return found;
}
