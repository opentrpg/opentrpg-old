import '../ui/combat/panel/panel_json.dart';
import '../ui/combat/panel/panel_json_reader.dart';
import '../ui/combat/panel/panel_rows.dart';

class PanelLoadError {
  const PanelLoadError({required this.classIndex, required this.message});

  final String classIndex;
  final String message;
}

typedef ParsedPanels = ({List<PanelData> panels, List<PanelLoadError> errors});

ParsedPanels parseCombatPanels(Object? raw) {
  if (raw == null) return (panels: const [], errors: const []);
  if (raw is! List) {
    try {
      parsePanels(raw);
    } on PanelParseException catch (e) {
      return (panels: const [], errors: [PanelLoadError(classIndex: '', message: e.message)]);
    }
  }
  final items = raw as List;
  final panels = <PanelData>[];
  final errors = <PanelLoadError>[];
  for (final item in items) {
    try {
      panels.add(parsePanels([item]).single);
    } on PanelParseException catch (e) {
      final index = item is Map ? item['classIndex'] : null;
      errors.add(PanelLoadError(classIndex: index is String ? index : '', message: e.message));
    }
  }
  return (panels: panels, errors: errors);
}
