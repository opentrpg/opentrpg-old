using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record RaceInfo(int Speed, IReadOnlyList<AbilityBonus> AbilityBonuses)
{
    public string Name { get; init; } = string.Empty;

    public string Size { get; init; } = string.Empty;

    public RaceChoices Choices { get; init; } = RaceChoices.None;

    public IReadOnlyList<string> Resistances { get; init; } = [];

    public OptionGrants Grants { get; init; } = OptionGrants.None;

    public IReadOnlyDictionary<string, string> SpellNames { get; init; } = new Dictionary<string, string>();

    public static RaceInfo From(RaceDefinition definition, IEnumerable<RaceExtensionDefinition>? extensions = null)
    {
        ArgumentNullException.ThrowIfNull(definition);
        return new RaceInfo(definition.Speed, AbilityBonusJson.Parse(definition.AbilityBonusesJson))
        {
            Name = definition.Name,
            Size = definition.Size,
            Choices = definition.Choices,
            Resistances = definition.Resistances,
            Grants = (extensions ?? []).Aggregate(definition.Grants, (grants, extension) => grants.Merge(extension.Grants)),
        };
    }
}

public sealed record SubraceInfo(IReadOnlyList<AbilityBonus> AbilityBonuses)
{
    public string Name { get; init; } = string.Empty;

    public RaceChoices Choices { get; init; } = RaceChoices.None;

    public IReadOnlyList<string> Resistances { get; init; } = [];

    public int? Speed { get; init; }

    public OptionGrants Grants { get; init; } = OptionGrants.None;

    public IReadOnlyDictionary<string, string> SpellNames { get; init; } = new Dictionary<string, string>();

    public static SubraceInfo From(SubraceDefinition definition)
    {
        ArgumentNullException.ThrowIfNull(definition);
        return new SubraceInfo(AbilityBonusJson.Parse(definition.AbilityBonusesJson))
        {
            Name = definition.Name,
            Choices = definition.Choices,
            Resistances = definition.Resistances,
            Speed = definition.Speed,
            Grants = definition.Grants,
        };
    }
}

public sealed record SkillInfo(string Index, string Name, string Ability)
{
    public static SkillInfo From(SkillDefinition definition)
    {
        ArgumentNullException.ThrowIfNull(definition);
        return new SkillInfo(definition.Index, definition.Name, definition.AbilityIndex);
    }
}
