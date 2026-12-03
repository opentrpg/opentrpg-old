class GameMasterTerm {
  const GameMasterTerm({required this.name, required this.short});

  final String name;
  final String short;
}

class CurrencyTerm {
  const CurrencyTerm({required this.noun, required this.capitalized});

  final String noun;
  final String capitalized;
}

class AccentColorTexts {
  const AccentColorTexts({required this.title, required this.hint, required this.hintWithPalette});

  final String title;
  final String hint;
  final String Function(String palette) hintWithPalette;
}
