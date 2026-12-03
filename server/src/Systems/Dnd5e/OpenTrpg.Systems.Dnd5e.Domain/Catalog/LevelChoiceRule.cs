using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum LevelChoiceKind
{
    Subclass,

    OptionSet,

    AsiOrFeat,

    Expertise,

    Skill,

    Language,

    Tool,

    CantripsKnown,

    SpellsKnown,

    SpellbookSpells,

    Custom,

    SavingThrow,

    Weapon,

    Resistance,
}

public sealed record OptionChoiceRule(
    int? Level,
    string Key,
    string Name,
    LevelChoiceKind Kind,
    string? SetId,
    int Choose,
    string? FromJson,
    string? FilterJson,
    string Note,
    ChoiceReplace? Replace,
    bool Cumulative,
    string? AlsoFromJson)
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        Converters = { new System.Text.Json.Serialization.JsonStringEnumConverter() },
        DefaultIgnoreCondition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingNull,
    };

    public IReadOnlyList<string> Fixed { get; init; } = [];

    public string? Label { get; init; }

    public ChoiceLink? LinkedTo { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public static string KeyFor(string optionIndex, string key) => $"{optionIndex}/{key}";

    public LevelChoiceRule ToRule(string optionIndex, string classIndex, string? subclassIndex, int level) => new()
    {
        Id = $"option/{optionIndex}/{level}/{Key}",
        ClassIndex = classIndex,
        SubclassIndex = subclassIndex,
        Level = level,
        Key = KeyFor(optionIndex, Key),
        Name = Name,
        LocalizedJson = LocalizedText.ToJson(Localized),
        Kind = Kind,
        SetId = SetId,
        Choose = Choose,
        FromJson = FromJson,
        FilterJson = FilterJson,
        ReplacePolicy = Replace?.Policy,
        ReplaceLevelsJson = Replace?.LevelsJson,
        ReplaceRest = Replace?.Rest,
        ReplaceCount = Replace?.Count,
        Cumulative = Cumulative,
        Note = Note,
        AlsoFromJson = AlsoFromJson,
        Fixed = Fixed,
        Label = Label,
        LinkedTo = LinkedTo is { FromAbilityIncrease: false } link ? link with { Choice = KeyFor(optionIndex, link.Choice) } : LinkedTo,
    };

    public static string Serialize(IEnumerable<OptionChoiceRule> rules) => JsonSerializer.Serialize(rules.ToList(), JsonOptions);

    public static IReadOnlyList<OptionChoiceRule> ParseList(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return [];
        }

        try
        {
            return JsonSerializer.Deserialize<List<OptionChoiceRule>>(json, JsonOptions)?
                .Where(r => r is not null && !string.IsNullOrEmpty(r.Key))
                .Select(r => r with { Note = r.Note ?? string.Empty, Fixed = r.Fixed ?? [] })
                .ToList() ?? [];
        }
        catch (JsonException)
        {
            return [];
        }
    }
}

public sealed class LevelChoiceRule
{
    public const int KeyMaxLength = 100;
    public const int NoteMaxLength = 2000;

    public required string Id { get; init; }

    public required string ClassIndex { get; init; }

    public string? SubclassIndex { get; init; }

    public int Level { get; init; }

    public required string Key { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public LevelChoiceKind Kind { get; init; }

    public string? SetId { get; init; }

    public int Choose { get; init; }

    public string? FromJson { get; init; }

    public string? FilterJson { get; init; }

    public string? ReplacePolicy { get; init; }

    public string? ReplaceLevelsJson { get; init; }

    public string? ReplaceRest { get; init; }

    public int? ReplaceCount { get; init; }

    public bool Cumulative { get; init; }

    public string Note { get; init; } = string.Empty;

    public string? After { get; init; }

    public string? AlsoFromJson { get; init; }

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public IReadOnlyList<string> Fixed { get; init; } = [];

    public string? Label { get; init; }

    public ChoiceLink? LinkedTo { get; init; }

    public IReadOnlyList<string>? From => LevelChoiceJson.ParseStringList(FromJson);

    public IReadOnlyList<string> AlsoFrom => LevelChoiceJson.ParseStringList(AlsoFromJson) ?? [];

    public ChoiceFilter Filter => LevelChoiceJson.ParseFilter(FilterJson);

    public ChoiceReplace? Replace => ChoiceReplace.From(ReplacePolicy, ReplaceLevelsJson, ReplaceRest, ReplaceCount);

    public static string IdFor(string classIndex, string? subclassIndex, int level, string key) =>
        $"{classIndex}/{subclassIndex ?? "-"}/{level}/{key}";
}
