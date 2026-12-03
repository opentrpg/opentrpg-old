import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_archive.dart';
import 'package:opentrpg_core/features/campaigns/ui/campaign_archive_ui.dart';

void main() {
  test('el nombre del archivo sale del de la campaña', () {
    expect(
      archiveFileName('Ecos del Árbol Ñandú', DateTime(2026, 11, 21)),
      'ecos-del-arbol-nandu-20261121.otrpg',
    );
    expect(archiveFileName('¡¡!!', DateTime(2026, 1, 2)), 'campana-20260102.otrpg');
    expect(formatArchiveSize(3 * 1024 * 1024), '3,0 MB');
  });
}
