class CatalogProvenance {
  const CatalogProvenance({this.book, this.edition, this.page});

  static CatalogProvenance? fromJson(Object? json) {
    if (json is! Map) return null;
    String? text(Object? value) => value is String && value.trim().isNotEmpty ? value.trim() : null;
    final provenance = CatalogProvenance(
      book: text(json['book']),
      edition: text(json['edition']),
      page: text(json['page']),
    );
    return provenance.isEmpty ? null : provenance;
  }

  final String? book;
  final String? edition;
  final String? page;

  bool get isEmpty => book == null && edition == null && page == null;

  String label(String Function(String page) pageLabel) =>
      [?book, ?edition, if (page case final page?) pageLabel(page)].join(' · ');
}
