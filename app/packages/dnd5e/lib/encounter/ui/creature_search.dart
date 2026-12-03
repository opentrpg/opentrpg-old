import 'package:opentrpg_core/core/ui/source_chip.dart';

import '../../catalog/data/beast_models.dart';
import '../../catalog/ui/beast_page.dart' show creatureTypeLabel;
import '../../i18n/glossary.dart';

bool creatureMatches(BeastSummary b, String search) =>
    matchesAnyName([b.name, b.originalName, b.type, creatureTypeLabel(b.type)], search);

String creatureSourceLabel(BeastSummary b, Map<String, String> names, String builtIn) =>
    sourceLabel(b.source, names) ?? builtIn;
