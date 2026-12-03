using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record ActivePick(string? ClassIndex, string Key, int Level, string Kind, string? SetId, ChoiceItem Item)
{
    public DateTimeOffset ChosenAt { get; init; }
}

public static class ActivePickList
{
    public static IReadOnlyList<ActivePick> Of(IEnumerable<CharacterChoice> choices)
    {
        ArgumentNullException.ThrowIfNull(choices);
        var result = new List<ActivePick>();
        foreach (var group in choices.Where(c => c.Key != CharacterChoice.HitPointsKey).GroupBy(c => (c.ClassIndex, c.Key)))
        {
            var active = new List<ActivePick>();
            foreach (var choice in group.OrderBy(c => c.Level).ThenBy(c => c.CreatedAt))
            {
                var selection = choice.Selection;
                foreach (var replaced in selection.Replaced)
                {
                    active.RemoveAll(p => p.Item.Index == replaced.Index);
                }

                active.AddRange(selection.Selected.Select(item =>
                    new ActivePick(choice.ClassIndex, choice.Key, choice.Level, selection.Kind, selection.SetId, item) { ChosenAt = choice.CreatedAt }));
                if (selection.Feat is { } feat)
                {
                    active.Add(new ActivePick(choice.ClassIndex, choice.Key, choice.Level, selection.Kind, selection.SetId ?? OptionSets.Feats, feat)
                    {
                        ChosenAt = choice.CreatedAt,
                    });
                }
            }

            result.AddRange(active);
        }

        return result;
    }
}
