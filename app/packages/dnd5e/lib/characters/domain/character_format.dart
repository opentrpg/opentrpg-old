import 'package:opentrpg_core/core/ui/text_fold.dart';

export 'format/ability_format.dart';
export 'format/alignment_format.dart';
export 'format/override_format.dart';
export 'format/score_format.dart';
export 'format/skill_format.dart';
export 'format/term_format.dart';

export 'package:opentrpg_core/core/ui/text_fold.dart' show foldText;

String catalogKeyOf(String text) =>
    foldText(text)
        .replaceAll(RegExp(r"['’]"), '')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
