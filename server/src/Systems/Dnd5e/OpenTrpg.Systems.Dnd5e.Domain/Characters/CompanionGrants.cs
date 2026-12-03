using System.Globalization;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record CompanionGrant(FeatureDefinition Feature, CompanionRule Rule, int ClassLevel)
{
    public string ClassIndex => Feature.ClassIndex;

    public SheetVariables? Variables { get; init; }

    public double? ChallengeBudget => Rule.ChallengeBudgetAt((Variables ?? new SheetVariables { CharacterLevel = ClassLevel }) with { OwnerLevel = ClassLevel });
}

public static class CompanionGrants
{
    public static CompanionGrant? Find(Dnd5eCharacter character, IEnumerable<FeatureDefinition> features)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(features);
        return features
            .Select(f => (Feature: f, Rule: f.Companion, Owner: character.Classes.FirstOrDefault(c => c.ClassIndex == f.ClassIndex && (f.SubclassIndex is null || c.SubclassIndex == f.SubclassIndex))))
            .Where(f => f.Rule is not null && f.Owner is not null && f.Feature.Level <= f.Owner.Level)
            .OrderByDescending(f => f.Feature.Level)
            .ThenBy(f => f.Feature.Index, StringComparer.Ordinal)
            .Select(f => new CompanionGrant(f.Feature, f.Rule!, f.Owner!.Level) { Variables = SheetVariables.FromCharacter(character) })
            .FirstOrDefault();
    }
}
