import 'panel_rows.dart';

abstract interface class ClassActionRunner {
  Future<bool> runClassAction(String classIndex, PanelRow row, Map<String, Object?> params);
}
