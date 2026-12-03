import '../../../models.dart';
import 'panel_rows.dart';

abstract interface class ClassActionRunner {
  Future<List<PanelEffectResult>?> runClassAction(
    String classIndex,
    PanelRow row,
    Map<String, Object?> params,
  );
}
