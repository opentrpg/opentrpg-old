import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/systems/unsupported_system_ui.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

Future<String> _label(WidgetTester tester, GameSystemUi system, String apiValue) async {
  late String label;
  await tester.pumpWidget(
    Builder(
      builder: (context) {
        label = system.requestTypeLabel(context, ChangeRequestType.fromApi(apiValue));
        return const SizedBox.shrink();
      },
    ),
  );
  return label;
}

void main() {
  test('an unknown change request type keeps its wire value', () {
    final type = ChangeRequestType.fromApi('StressRelief');
    expect(type.apiValue, 'StressRelief');
    expect(type, isNot(ChangeRequestType.other));
    expect(type.isCore, isFalse);
    expect(type.coreLabel, isNull);
    expect(ChangeRequestType.fromApi('editsheet'), ChangeRequestType.editSheet);
  });

  testWidgets('core shows its own other label for a type no system labels', (tester) async {
    const system = UnsupportedSystemUi('stress');
    expect(await _label(tester, system, 'StressRelief'), 'Other');
    expect(await _label(tester, system, 'EditSheet'), 'Sheet edit');
    expect(await _label(tester, system, 'ItemEnhancement'), 'Other');
  });

  testWidgets('D&D 5e labels its own change request types', (tester) async {
    const system = Dnd5eUi();
    expect(await _label(tester, system, 'ItemEnhancement'), 'Item enhancement');
    expect(await _label(tester, system, 'RetrainChoice'), 'Enhancement or feat change');
    expect(await _label(tester, system, 'Companion'), 'Animal companion');
    expect(await _label(tester, system, 'StressRelief'), 'Other');
    expect(await _label(tester, system, 'AddItem'), 'Add item');
  });
}
