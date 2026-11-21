import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

/// Loads the bundled faces of the wordmark instead of the square test font.
Future<void> _loadFonts() async {
  for (final (family, file) in [
    ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext.ttf'),
    ('Cinzel', 'Cinzel.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('"rol de mesa" es un ruby centrado sobre TRPG y no más ancho (x$scale)', (
      tester,
    ) async {
      await tester.runAsync(_loadFonts);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(body: Center(child: BrandLockup(size: 34, showMark: false))),
        ),
      );
      expect(tester.takeException(), isNull);
      final ruby = find.byKey(const Key('brand-ruby'));
      final text = tester.widget<Text>(ruby);
      // Lower case and untracked: a gloss, not an eyebrow in tracked capitals.
      expect(text.data, 'rol de mesa');
      expect(text.style?.letterSpacing ?? 0, 0);
      expect(find.text('ROL DE MESA'), findsNothing);

      final rubyRect = tester.getRect(ruby);
      final trpg = tester.getRect(find.byKey(const Key('brand-trpg')));
      expect(rubyRect.width, lessThanOrEqualTo(trpg.width + 0.5));
      expect(rubyRect.center.dx, closeTo(trpg.center.dx, 0.5));
      expect(rubyRect.bottom, lessThanOrEqualTo(trpg.top));
    });
  }
}
