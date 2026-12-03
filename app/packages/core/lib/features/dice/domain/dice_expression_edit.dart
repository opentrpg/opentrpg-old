String addDieToExpression(String current, int sides) {
  final text = current.trim();
  final match = RegExp(r'(\d*)d(\d+)$').firstMatch(text);
  if (text.isEmpty) return '1d$sides';
  if (match != null && match.group(2) == '$sides') {
    final count = int.tryParse(match.group(1)!.isEmpty ? '1' : match.group(1)!) ?? 1;
    return '${text.substring(0, match.start)}${count + 1}d$sides';
  }
  return '$text+1d$sides';
}
