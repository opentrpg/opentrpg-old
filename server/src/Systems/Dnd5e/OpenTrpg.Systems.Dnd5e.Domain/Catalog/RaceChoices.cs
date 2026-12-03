using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record OriginOption(string Index, string Name);

public sealed record AbilityBonusChoice(int Choose, int Amount, IReadOnlyList<OriginOption> From);

public sealed record PickChoice(int Choose, IReadOnlyList<OriginOption> From);

public sealed record CantripChoice(int Choose, string SpellList, IReadOnlyList<OriginOption> From);

public sealed record FeatChoice(int Choose, string? SetId = null);

public sealed record BreathWeaponInfo(string Name, string Area, string SaveAbility, IReadOnlyDictionary<int, string> DamageAtCharacterLevel)
{
    public string? DiceAt(int characterLevel) =>
        DamageAtCharacterLevel.Where(d => d.Key <= Math.Max(1, characterLevel)).OrderByDescending(d => d.Key).Select(d => d.Value).FirstOrDefault();
}

public sealed record TraitOption(string Index, string Name, IReadOnlyList<string> Description)
{
    public string? DamageType { get; init; }

    public BreathWeaponInfo? BreathWeapon { get; init; }
}

public sealed record TraitOptionChoice(string Key, string Name, int Choose, IReadOnlyList<TraitOption> Options);

public sealed record RaceChoices
{
    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    public static RaceChoices None { get; } = new();

    public AbilityBonusChoice? AbilityBonuses { get; init; }

    public PickChoice? Skills { get; init; }

    public PickChoice? Languages { get; init; }

    public PickChoice? Tools { get; init; }

    public CantripChoice? Cantrip { get; init; }

    public FeatChoice? Feats { get; init; }

    public IReadOnlyList<TraitOptionChoice> TraitOptions { get; init; } = [];

    [JsonIgnore]
    public bool IsEmpty =>
        AbilityBonuses is null && Skills is null && Languages is null && Tools is null && Cantrip is null && Feats is null && TraitOptions.Count == 0;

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
            return parsed with { TraitOptions = parsed.TraitOptions ?? [] };
        }
        catch (JsonException)
        {
            return None;
        }
    }
}

public static class OriginChoiceKeys
{
    public const string RacePrefix = "race.";
    public const string SubracePrefix = "race.subrace.";
    public const string BackgroundPrefix = "background.";

    public const string StarterFeat = "campaign.starterFeat";

    public const string AbilityBonuses = "abilityBonuses";
    public const string Skills = "skills";
    public const string Languages = "languages";
    public const string Tools = "tools";
    public const string Cantrip = "cantrip";
    public const string Feat = "feat";
    public const string TraitPrefix = "trait.";

    public const string AbilityBonusKind = "AbilityBonus";
    public const string SkillKind = "Skill";
    public const string LanguageKind = "Language";
    public const string ToolKind = "Tool";
    public const string CantripKind = "Cantrip";
    public const string FeatKind = "Feat";
    public const string TraitOptionKind = "TraitOption";

    public const string RaceGrantPrefix = "race.grant.";
    public const string SubraceGrantPrefix = "race.subrace.grant.";

    public const string ArmorKind = "Armor";
    public const string WeaponKind = "Weapon";
    public const string SavingThrowKind = "SavingThrow";
    public const string SpellKind = "Spell";

    public static bool IsGrant(string key) =>
        key.StartsWith(RaceGrantPrefix, StringComparison.Ordinal) || key.StartsWith(SubraceGrantPrefix, StringComparison.Ordinal);

    public static bool IsOrigin(string key) =>
        key.StartsWith(RacePrefix, StringComparison.Ordinal) || key.StartsWith(BackgroundPrefix, StringComparison.Ordinal) || key == StarterFeat;

    public static bool IsBackground(string key) => key.StartsWith(BackgroundPrefix, StringComparison.Ordinal);

    public static bool IsSubrace(string key) => key.StartsWith(SubracePrefix, StringComparison.Ordinal);
}

public static class SrdLanguages
{
    public static IReadOnlyList<string> All { get; } =
    [
        "Common", "Dwarvish", "Elvish", "Giant", "Gnomish", "Goblin", "Halfling", "Orc",
        "Abyssal", "Celestial", "Draconic", "Deep Speech", "Infernal", "Primordial", "Sylvan", "Undercommon",
    ];
}
