import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/ui/campaign_archive_ui.dart';

import 'helpers/campaign_archive_helpers.dart';

void main() {
  group('import preview', () {
    testWidgets('shows the counts and highlights the missing packs in gold', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: CampaignImportPreviewDialog(preview: archivePreview())),
        ),
      );

      expect(find.text('Import “La Mina Perdida”'), findsOneWidget);
      expect(find.text('Characters'), findsOneWidget);
      expect(find.text('Maps'), findsOneWidget);
      expect(find.byKey(const Key('archive-count-maps')), findsOneWidget);
      expect(find.text('2 characters will be left unassigned.'), findsOneWidget);
      expect(find.text('Missing on this server'), findsOneWidget);
      expect(find.byKey(const Key('archive-missing-packs')), findsOneWidget);
      expect(find.text('Import without those packs'), findsOneWidget);
      expect(find.textContaining('Faltan paquetes de contenido'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('without missing packs it imports right away', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CampaignImportPreviewDialog(preview: archivePreview(missing: false)),
          ),
        ),
      );

      expect(find.byKey(const Key('archive-missing-packs')), findsNothing);
      expect(find.text('Installed'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Import'), findsOneWidget);
    });
  });
}
