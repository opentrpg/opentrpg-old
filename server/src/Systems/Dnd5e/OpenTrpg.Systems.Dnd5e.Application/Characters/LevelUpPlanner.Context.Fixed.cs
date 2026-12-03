using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class LevelUpPlanner
{
    private sealed partial class PlanContext
    {
        private string FixedName(LevelChoiceKind kind, string index) => kind switch
        {
            LevelChoiceKind.Skill => skills.FirstOrDefault(s => s.Index == index)?.Name ?? index,
            LevelChoiceKind.Tool => Tools.FirstOrDefault(t => t.Index == index)?.Name ?? index,
            LevelChoiceKind.Weapon => Weapons.FirstOrDefault(w => w.Index == index)?.Name ?? index,
            LevelChoiceKind.SavingThrow => BreakdownLabels.Ability(index),
            LevelChoiceKind.Resistance => DamageTypes.Spanish(index),
            _ => index,
        };

        private static List<PlannedOption> WithoutFixed(List<PlannedOption> options, IReadOnlyList<string> fixedItems) =>
            fixedItems.Count == 0
                ? options
                : options.Select(o => fixedItems.Contains(o.Index, StringComparer.Ordinal) ? o with { Eligible = false, Reason = Strings.CharPlanFixedInChoice } : o).ToList();
    }
}
