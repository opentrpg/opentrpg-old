using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static class GeneratedChoiceNotes
{
    public static string Resolve(LevelChoiceRule rule)
    {
        if (rule.Note.Length > 0 || rule.SubclassIndex is not null || rule.Choose <= 0)
        {
            return rule.Note;
        }

        return (rule.Kind, rule.Key) switch
        {
            (LevelChoiceKind.Subclass, "subclass") => Strings.CharPlanNoteSubclass,
            (LevelChoiceKind.AsiOrFeat, "asi") => Strings.CharPlanNoteAsi,
            (LevelChoiceKind.CantripsKnown, "cantrips") => Strings.CharPlanNoteCantrips,
            (LevelChoiceKind.SpellsKnown, "spells-known") => Strings.CharPlanNoteSpellsKnown,
            _ => rule.Note,
        };
    }
}
