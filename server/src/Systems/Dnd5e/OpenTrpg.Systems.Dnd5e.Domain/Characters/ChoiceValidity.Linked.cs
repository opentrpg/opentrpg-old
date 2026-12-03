using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class ChoiceValidity
{
    private static InvalidChoice? LinkedChange(ActivePick pick, OptionDefinition option, IReadOnlyList<ActivePick> picks, Func<string, OptionDefinition?> findOption)
    {
        var slash = pick.Key.IndexOf('/', StringComparison.Ordinal);
        if (slash <= 0 || findOption(pick.Key[..slash]) is not { } owner)
        {
            return null;
        }

        var key = pick.Key[(slash + 1)..];
        if (owner.Choices.Concat(owner.LevelChoices).FirstOrDefault(r => r.Key == key && r.LinkedTo is { IsWithin: true }) is not { LinkedTo: { } link })
        {
            return null;
        }

        var linkedKey = OptionChoiceRule.KeyFor(owner.Index, link.Choice);
        var parent = picks.FirstOrDefault(p => p.ClassIndex == pick.ClassIndex && p.Key == linkedKey)?.Item.Index;
        return option.Parent == parent
            ? null
            : Invalid(pick, InvalidChoiceCodes.LinkedChoiceChangedReason, InvalidChoiceCodes.LinkedChoiceChanged) with { LinkedParent = parent };
    }
}
