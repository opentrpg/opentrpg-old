import 'package:opentrpg_core/core/ui/source_chip.dart';

import '../../catalog/data/beast_models.dart';

export '../../catalog/ui/beast_labels.dart' show creatureMatches, creaturesMatching;

String creatureSourceLabel(BeastSummary b, Map<String, String> names, String builtIn) =>
    sourceLabel(b.source, names) ?? builtIn;
