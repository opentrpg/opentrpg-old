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
            LevelChoiceKind.Resistance => DamageTypes.Label(index),
            _ => index,
        };

        private Dictionary<string, (string? Source, string? LocalizedJson)> ItemTexts(LevelChoiceKind kind, IEnumerable<ChoiceItem> items)
        {
            var result = new Dictionary<string, (string?, string?)>(StringComparer.Ordinal);
            foreach (var index in items.Select(i => i.Index).Distinct(StringComparer.Ordinal))
            {
                (string?, string?)? texts = _options.GetValueOrDefault(index) is { } option ? (option.Source, option.LocalizedJson)
                    : _spells.GetValueOrDefault(index) is { } spell ? (spell.Source, spell.LocalizedJson)
                    : kind == LevelChoiceKind.Skill && skills.FirstOrDefault(s => s.Index == index) is { } skill ? (Dnd5eCatalogSources.Srd, skill.LocalizedJson)
                    : kind == LevelChoiceKind.Tool && Tools.FirstOrDefault(t => t.Index == index) is { } tool ? (tool.Source, tool.LocalizedJson)
                    : kind == LevelChoiceKind.Weapon && Weapons.FirstOrDefault(w => w.Index == index) is { } weapon ? (weapon.Source, weapon.LocalizedJson)
                    : null;
                if (texts is { } found)
                {
                    result[index] = found;
                }
            }

            return result;
        }

        private static List<PlannedOption> WithoutFixed(List<PlannedOption> options, IReadOnlyList<string> fixedItems) =>
            fixedItems.Count == 0
                ? options
                : options.Select(o => fixedItems.Contains(o.Index, StringComparer.Ordinal) ? o with { Eligible = false, Reason = Strings.CharPlanFixedInChoice } : o).ToList();
    }
}
