using System.Text.Json;
using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record ClassSpellcastingInfo(string Progression, string Preparation, bool Ritual, string? Focus)
{
    public const string Full = "full";
    public const string Half = "half";
    public const string Third = "third";
    public const string Pact = "pact";
    public const string Table = "table";
    public const string HitPoints = "hitPoints";
    public const string RitualsOnly = "ritualsOnly";
    public const string Prepared = "prepared";
    public const string Known = "known";

    public static readonly IReadOnlyList<string> Progressions = [Full, Half, Third, Pact, Table, HitPoints, RitualsOnly];

    [JsonPropertyName("maxSpellLevel")]
    public IReadOnlyDictionary<int, int>? MaxSpellLevels { get; init; }

    public string? UsesResource { get; init; }

    public IReadOnlyList<int>? HitPointCost { get; init; }

    [JsonPropertyName("preparedFormula")]
    public string? PreparedFormulaText { get; init; }

    public IReadOnlyList<string>? TreatAsRitual { get; init; }

    [JsonIgnore]
    public bool WithoutSlots => Progression is HitPoints or RitualsOnly;

    public int? MaxSpellLevelAt(int classLevel) =>
        MaxSpellLevels is { Count: > 0 } table ? SubclassSpellcasting.At(table, classLevel) : null;

    public int? HitPointCostOf(int spellLevel) =>
        HitPointCost is { } cost && spellLevel >= 1 && spellLevel <= cost.Count ? cost[spellLevel - 1] : null;

    public bool CastsAsRitual(string spellIndex, bool isRitual) =>
        isRitual || (TreatAsRitual?.Contains(spellIndex, StringComparer.Ordinal) ?? false);

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    public static int SpellcastingLevelOf(string progression) => progression switch
    {
        Full or Pact => 1,
        Half => 2,
        Third => 3,
        _ => 0,
    };

    public string ToJson() => JsonSerializer.Serialize(this, JsonOptions);

    public static ClassSpellcastingInfo? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            return JsonSerializer.Deserialize<ClassSpellcastingInfo>(json, JsonOptions);
        }
        catch (JsonException)
        {
            return null;
        }
    }
}

public sealed record ClassMulticlassing(
    IReadOnlyDictionary<string, int> Prerequisites,
    IReadOnlyList<string> Armor,
    IReadOnlyList<string> Weapons,
    IReadOnlyList<string> Tools,
    int Skills)
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public IReadOnlyList<IReadOnlyDictionary<string, int>> AnyOf { get; init; } = [];

    public bool SkillsFromAnySkill { get; init; }

    public IReadOnlyDictionary<int, MulticlassLevelProficiencies> ProficienciesByLevel { get; init; } =
        new Dictionary<int, MulticlassLevelProficiencies>();

    public string ToJson() => JsonSerializer.Serialize(this, JsonOptions);

    public static ClassMulticlassing? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            var parsed = JsonSerializer.Deserialize<ClassMulticlassing>(json, JsonOptions);
            return parsed is null
                ? null
                : parsed with
                {
                    Prerequisites = parsed.Prerequisites ?? new Dictionary<string, int>(),
                    Armor = parsed.Armor ?? [],
                    Weapons = parsed.Weapons ?? [],
                    Tools = parsed.Tools ?? [],
                    AnyOf = parsed.AnyOf ?? [],
                    ProficienciesByLevel = parsed.ProficienciesByLevel ?? new Dictionary<int, MulticlassLevelProficiencies>(),
                };
        }
        catch (JsonException)
        {
            return null;
        }
    }
}

public sealed record MulticlassLevelProficiencies(IReadOnlyList<string> Armor, IReadOnlyList<string> Weapons, IReadOnlyList<string> Tools);

public sealed record ClassSpellList(IReadOnlyList<string> Spells, IReadOnlyList<string> Classes)
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public string ToJson() => JsonSerializer.Serialize(this, JsonOptions);

    public bool Contains(string spellIndex, IReadOnlyList<string> spellClasses) =>
        Spells.Contains(spellIndex, StringComparer.Ordinal) || Classes.Any(c => spellClasses.Contains(c, StringComparer.Ordinal));

    public static ClassSpellList? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            var parsed = JsonSerializer.Deserialize<ClassSpellList>(json, JsonOptions);
            return parsed is null ? null : new ClassSpellList(parsed.Spells ?? [], parsed.Classes ?? []);
        }
        catch (JsonException)
        {
            return null;
        }
    }
}
