import '../../../catalog/data/models.dart' show BackgroundTableEntry;
import '../../domain/device_l10n.dart';
import 'wizard_enums.dart';
import 'wizard_state.dart';
import 'wizard_support.dart';

extension WizardStatePersonality on WizardState {
  List<String> personalityOf(PersonalityKind kind) {
    final values = [...?personality[kind]];
    while (values.length < kind.slots) {
      values.add('');
    }
    return values.take(kind.slots).toList();
  }

  List<BackgroundTableEntry> personalityTable(PersonalityKind kind) {
    final tables = background?.personality;
    if (tables == null) return const [];
    return switch (kind) {
      PersonalityKind.traits => tables.traits,
      PersonalityKind.ideal => tables.ideals,
      PersonalityKind.bond => tables.bonds,
      PersonalityKind.flaw => tables.flaws,
    };
  }

  List<String> personalityEntries(PersonalityKind kind) => [
    for (final e in personalityTable(kind)) e.text,
  ];

  String? get personalityWarning {
    final l = deviceDnd5eL10n();
    final missing = <String>[];
    final traits = personalityOf(PersonalityKind.traits).where((t) => t.trim().isEmpty).length;
    if (traits == 2) missing.add(l.wizardControllerMissingTraits);
    if (traits == 1) missing.add(l.wizardControllerMissingOneTrait);
    if (personalityOf(PersonalityKind.ideal).first.trim().isEmpty) {
      missing.add(l.wizardControllerMissingIdeal);
    }
    if (personalityOf(PersonalityKind.bond).first.trim().isEmpty) {
      missing.add(l.wizardControllerMissingBond);
    }
    if (personalityOf(PersonalityKind.flaw).first.trim().isEmpty) {
      missing.add(l.wizardControllerMissingFlaw);
    }
    if ((background?.optionalTables.isNotEmpty ?? false) && backgroundDetail.trim().isEmpty) {
      missing.add(l.wizardControllerMissingBackgroundDetail);
    }
    if (missing.isEmpty) return null;
    final list = missing.length == 1
        ? missing.single
        : '${missing.take(missing.length - 1).join(', ')}${l.wizardControllerAnd}${missing.last}';
    return l.wizardControllerPersonalityIncomplete(list);
  }

  String? personalityText(PersonalityKind kind) {
    final text = personalityOf(kind).map((t) => t.trim()).where((t) => t.isNotEmpty).join('\n');
    return text.isEmpty ? null : text;
  }

  Set<String> get backgroundSkills => {
    for (final s in background?.skillProficiencies ?? const <String>[]) skillIndexOf(s),
  };
}
