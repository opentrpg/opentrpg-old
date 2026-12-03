import 'package:material_ui/material_ui.dart';

typedef CatalogOption = ({String index, String name});

class EditorClassRow {
  EditorClassRow({this.classIndex, this.subclassIndex, this.level = 1});

  String? classIndex;
  String? subclassIndex;
  int level;
}

class EditorOverrideRow {
  EditorOverrideRow({this.field, int? value, String? note})
    : valueController = TextEditingController(text: value?.toString() ?? ''),
      noteController = TextEditingController(text: note ?? '');

  String? field;
  final TextEditingController valueController;
  final TextEditingController noteController;

  void dispose() {
    valueController.dispose();
    noteController.dispose();
  }
}
