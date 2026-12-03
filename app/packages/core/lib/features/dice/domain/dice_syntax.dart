class DiceSyntax {
  const DiceSyntax.plain() : advantageSides = null, advantageError = '', advantageNote = '';

  const DiceSyntax.advantage({
    required int sides,
    required this.advantageError,
    required this.advantageNote,
  }) : advantageSides = sides;

  final int? advantageSides;
  final String advantageError;
  final String advantageNote;

  bool get hasAdvantage => advantageSides != null;
}
