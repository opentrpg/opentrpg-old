import '../../l10n/dnd5e_l10n.dart';
import 'tool_rail.dart';

typedef ToolHelpLine = ({String what, String does});

typedef ToolHelpCard = ({String purpose, List<ToolHelpLine> buttons, List<ToolHelpLine> keys});

ToolHelpCard toolHelp(Dnd5eLocalizations l, TableTool tool) {
  ToolHelpLine toggle(String key) => (what: key, does: l.toolRailHelpToggleKey);
  return switch (tool) {
    TableTool.initiative => (
      purpose: l.toolRailHelpInitiativePurpose,
      buttons: [
        (what: l.encounterNextTurn, does: l.toolRailHelpInitiativeNextDoes),
        (what: l.encounterRollButton, does: l.toolRailHelpInitiativeRollDoes),
        (what: l.encounterEnd, does: l.toolRailHelpInitiativeEndDoes),
        (what: l.toolRailHelpFilter, does: l.toolRailHelpFilterDoes),
        (what: l.toolRailHelpRow, does: l.toolRailHelpRowDoes),
        (what: l.toolRailHelpAdd, does: l.toolRailHelpAddDoes),
      ],
      keys: [
        toggle('I'),
        (what: l.toolRailHelpTurnsKey, does: l.toolRailHelpTurnsKeyDoes),
        (what: l.encounterShortcutShiftI, does: l.toolRailHelpRollKeyDoes),
        (what: 'Esc', does: l.toolRailHelpEscKeyDoes),
      ],
    ),
    TableTool.characters => (
      purpose: l.toolRailHelpCharactersPurpose,
      buttons: [
        (what: '+', does: l.toolRailHelpCharactersAddDoes),
        (what: l.toolRailHelpInCombat, does: l.toolRailHelpInCombatDoes),
      ],
      keys: [toggle('P')],
    ),
    TableTool.documents => (
      purpose: l.toolRailHelpDocumentsPurpose,
      buttons: [
        (what: l.toolRailHelpSearch, does: l.toolRailHelpSearchDoes),
        (what: l.toolRailHelpDocument, does: l.toolRailHelpDocumentDoes),
        (what: l.toolRailHelpMagnifier, does: l.toolRailHelpMagnifierDoes),
        (what: l.toolRailHelpBack, does: l.toolRailHelpBackDoes),
      ],
      keys: [toggle('D'), (what: 'Ctrl+F', does: l.toolRailHelpFindKeyDoes)],
    ),
    TableTool.npc => (
      purpose: l.toolRailHelpNpcPurpose,
      buttons: [
        (what: l.toolRailHelpAnother, does: l.toolRailHelpAnotherDoes),
        (what: l.toolRailHelpPadlock, does: l.toolRailHelpPadlockDoes),
        (what: l.toolRailHelpSave, does: l.toolRailHelpSaveDoes),
      ],
      keys: [toggle('G')],
    ),
    TableTool.images => (
      purpose: l.toolRailHelpImagesPurpose,
      buttons: [
        (what: l.toolRailHelpImagesAdd, does: l.toolRailHelpImagesAddDoes),
        (what: l.toolRailHelpImage, does: l.toolRailHelpImageDoes),
        (what: l.toolRailHelpImageOnTable, does: l.toolRailHelpImageOnTableDoes),
        (what: 'X', does: l.toolRailHelpImageRemoveDoes),
        (what: l.toolRailHelpBring, does: l.toolRailHelpBringDoes),
      ],
      keys: [toggle('M')],
    ),
    TableTool.rolls => (
      purpose: l.toolRailHelpRollsPurpose,
      buttons: [
        (what: l.toolRailHelpRollsTotal, does: l.toolRailHelpRollsTotalDoes),
        (what: l.toolRailHelpRollsDetail, does: l.toolRailHelpRollsDetailDoes),
      ],
      keys: [toggle('H')],
    ),
  };
}
