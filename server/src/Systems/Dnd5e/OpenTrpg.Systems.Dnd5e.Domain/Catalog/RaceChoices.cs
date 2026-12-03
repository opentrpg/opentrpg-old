using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record OriginOption(string Index, string Name);

public sealed record AbilityBonusChoice(int Choose, int Amount, IReadOnlyList<OriginOption> From);

public sealed record CantripChoice(int Choose, string SpellList, IReadOnlyList<OriginOption> From);

public sealed record FeatChoice(int Choose, string? SetId = null);

public sealed record BreathWeaponInfo(string Name, string Area, string SaveAbility, IReadOnlyDictionary<int, string> DamageByLevel)
{
    public string? Scale { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public string? DiceAt(Formulas.IFormulaVariables variables) =>
        new ScaledTable<string>(DamageByLevel, Scale).At(variables, ScaleVariables.CharacterLevel)?.Value;
}

public sealed record TraitOption(string Index, string Name, IReadOnlyList<string> Description)
{
    public string? DamageType { get; init; }

    public BreathWeaponInfo? BreathWeapon { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

public sealed record TraitOptionChoice(string Key, string Name, int Choose, IReadOnlyList<TraitOption> Options)
{
    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

public sealed record RaceChoices
{
    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    public static RaceChoices None { get; } = new();

    public AbilityBonusChoice? AbilityBonuses { get; init; }

    public IReadOnlyList<GrantGroup> Skills { get; init; } = [];

    public IReadOnlyList<GrantGroup> Languages { get; init; } = [];

    public IReadOnlyList<GrantGroup> Tools { get; init; } = [];

    [JsonIgnore]
    public string? TextSource { get; init; }

    public CantripChoice? Cantrip { get; init; }

    public FeatChoice? Feats { get; init; }

    public IReadOnlyList<TraitOptionChoice> TraitOptions { get; init; } = [];

    [JsonIgnore]
    public bool IsEmpty =>
        AbilityBonuses is null && Skills.Count == 0 && Languages.Count == 0 && Tools.Count == 0 && Cantrip is null && Feats is null && TraitOptions.Count == 0;

    public string? ToJson() => IsEmpty ? null : JsonSerializer.Serialize(this, Options);

    public static RaceChoices Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return None;
        }

        try
        {
            var parsed = JsonSerializer.Deserialize<RaceChoices>(json, Options) ?? None;
            return parsed with
            {
                Skills = GrantGroup.Normalize(parsed.Skills),
                Languages = GrantGroup.Normalize(parsed.Languages),
                Tools = GrantGroup.Normalize(parsed.Tools),
                TraitOptions = parsed.TraitOptions ?? [],
            };
        }
        catch (JsonException)
        {
            return None;
        }
    }
}

public static class SrdLanguages
{
    public static IReadOnlyList<string> All { get; } =
    [
        "Common", "Dwarvish", "Elvish", "Giant", "Gnomish", "Goblin", "Halfling", "Orc",
        "Abyssal", "Celestial", "Draconic", "Deep Speech", "Infernal", "Primordial", "Sylvan", "Undercommon",
    ];
}
