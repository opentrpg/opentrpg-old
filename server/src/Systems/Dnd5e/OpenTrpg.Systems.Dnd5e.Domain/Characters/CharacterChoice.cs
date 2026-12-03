using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed class CharacterChoice
{
    public const string HitPointsKey = "hit-points";

    public const string GrantedKey = "granted";

    public const string GrantedKind = "Granted";

    public static string GrantedName => Strings.SheetGrantedOption;

    private CharacterChoice()
    {
    }

    public Guid Id { get; init; } = Guid.NewGuid();

    public Guid CharacterId { get; private set; }

    public int Level { get; private set; }

    public string? ClassIndex { get; private set; }

    public bool IsOrigin => ClassIndex is null;

    public string Key { get; private set; } = string.Empty;

    public string SelectedJson { get; private set; } = "{}";

    public DateTimeOffset CreatedAt { get; private set; }

    public ChoiceSelection Selection => ChoiceSelection.Parse(SelectedJson);

    internal static CharacterChoice Create(Guid characterId, int level, string? classIndex, string key, ChoiceSelection selection, DateTimeOffset now) => new()
    {
        CharacterId = characterId,
        Level = level,
        ClassIndex = classIndex,
        Key = key,
        SelectedJson = selection.ToJson(),
        CreatedAt = now,
    };
}

public sealed record ChoiceItem(string Index, string Name);

public sealed record ChoiceSelection
{
    public const string HitPointsKind = "HitPoints";

    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    public string Kind { get; init; } = string.Empty;

    public string Name { get; init; } = string.Empty;

    public string? SetId { get; init; }

    public IReadOnlyList<ChoiceItem> Selected { get; init; } = [];

    public IReadOnlyList<ChoiceItem> Replaced { get; init; } = [];

    public IReadOnlyDictionary<string, int>? Asi { get; init; }

    public ChoiceItem? Feat { get; init; }

    public string? Ability { get; init; }

    public IReadOnlyList<string>? RemovedSavingThrows { get; init; }

    public int? Roll { get; init; }

    public string ToJson() => JsonSerializer.Serialize(this, Options);

    public static ChoiceSelection Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return new ChoiceSelection();
        }

        try
        {
            return JsonSerializer.Deserialize<ChoiceSelection>(json, Options) ?? new ChoiceSelection();
        }
        catch (JsonException)
        {
            return new ChoiceSelection();
        }
    }
}
