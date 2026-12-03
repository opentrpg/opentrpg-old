const catalogLinkScheme = 'catalog';

final _listItem = RegExp(r'^\s*([-*]|\d{1,3}\.)\s+\S');
final _heading = RegExp(r'^( {0,3})(#{1,6}(\s|$))', multiLine: true);
final _catalogLink = RegExp(r'\[\[([a-z]+):([a-z0-9-]+)(?:\|([^\[\]\n|]+))?\]\]');
final _labelMarkup = RegExp(r'[\\*_`]');
final _blankLine = RegExp(r'\n[ \t]*\n');

bool _isTableRow(String line) => line.startsWith('|');

bool _isListItem(String line) => _listItem.hasMatch(line);

String _lastLine(String entry) => entry.substring(entry.lastIndexOf('\n') + 1);

bool _sameBlock(String previous, String next) {
  final last = _lastLine(previous);
  return (_isTableRow(last) && _isTableRow(next)) || (_isListItem(last) && _isListItem(next));
}

String joinRichText(List<String> entries) {
  final out = StringBuffer();
  for (var i = 0; i < entries.length; i++) {
    if (i > 0) out.write(_sameBlock(entries[i - 1], entries[i]) ? '\n' : '\n\n');
    out.write(entries[i]);
  }
  return out.toString();
}

String richTextToMarkdown(String text) {
  final linked = text
      .replaceAll('\r', '')
      .replaceAllMapped(_catalogLink, (m) {
        final label = (m.group(3) ?? m.group(2)!).trim().replaceAllMapped(
          _labelMarkup,
          (c) => '\\${c.group(0)}',
        );
        return '[$label]($catalogLinkScheme:${m.group(1)}/${m.group(2)})';
      })
      .replaceAll('<', r'\<')
      .replaceAllMapped(_heading, (m) => '${m.group(1)}\\${m.group(2)}');
  return linked.split(_blankLine).map(_withLineBreaks).join('\n\n');
}

String _withLineBreaks(String block) {
  final lines = block.split('\n');
  if (_isTableRow(lines.first.trimLeft()) || _isListItem(lines.first)) return block;
  bool plain(String line) => !_isTableRow(line.trimLeft()) && !_isListItem(line);
  return [
    for (var i = 0; i < lines.length; i++)
      i < lines.length - 1 && plain(lines[i]) && plain(lines[i + 1])
          ? '${lines[i].trimRight()}  '
          : lines[i],
  ].join('\n');
}

({String type, String index})? catalogLinkOf(String? href) {
  if (href == null || !href.startsWith('$catalogLinkScheme:')) return null;
  final target = Uri.decodeComponent(href.substring(catalogLinkScheme.length + 1));
  final slash = target.indexOf('/');
  if (slash <= 0 || slash == target.length - 1) return null;
  return (type: target.substring(0, slash), index: target.substring(slash + 1));
}
