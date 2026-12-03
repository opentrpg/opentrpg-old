import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';

Finder findArrowText(String text) => find.byWidgetPredicate(
  (w) => w is ArrowText && w.text == text,
  description: 'ArrowText "$text"',
);
