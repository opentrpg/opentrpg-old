import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';

/// An [ArrowText] showing [text] ("Fuerza 15 (+2) → 17 (+3)"): its arrows are
/// icons, so `find.text` does not see them.
Finder findArrowText(String text) => find.byWidgetPredicate(
  (w) => w is ArrowText && w.text == text,
  description: 'ArrowText "$text"',
);
