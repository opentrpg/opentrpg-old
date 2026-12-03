using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record ChoiceReplace(string Policy, IReadOnlyList<int>? Levels = null, string? Rest = null, int Count = ChoiceReplace.DefaultCount)
{
    public const int DefaultCount = 1;

    public const int MaxCount = 5;

    public const string EveryLevel = "everyLevel";

    public const string WhenGainingNew = "whenGainingNew";

    public const string AtLevels = "atLevels";

    public const string OnRest = "onRest";

    public const string ShortRest = "short";

    public const string LongRest = "long";

    public static readonly IReadOnlyList<string> Policies = [EveryLevel, WhenGainingNew, AtLevels, OnRest];

    public static readonly IReadOnlyList<string> Rests = [ShortRest, LongRest];

    [JsonIgnore]
    public string? LevelsJson => Levels is { Count: > 0 } levels ? JsonSerializer.Serialize(levels) : null;

    public bool AllowsAtLevelUp(int classLevel, bool gainsNew) => Policy switch
    {
        EveryLevel => true,
        WhenGainingNew => gainsNew,
        AtLevels => Levels?.Contains(classLevel) == true,
        _ => false,
    };

    public bool AllowsOnRest(string rest) => Policy == OnRest && Rest == rest;

    public static string RestOf(RestKind kind) => kind == RestKind.Short ? ShortRest : LongRest;

    public static ChoiceReplace? From(string? policy, string? levelsJson, string? rest, int? count)
    {
        if (string.IsNullOrEmpty(policy))
        {
            return null;
        }

        IReadOnlyList<int>? levels = null;
        if (!string.IsNullOrWhiteSpace(levelsJson))
        {
            try
            {
                levels = JsonSerializer.Deserialize<List<int>>(levelsJson);
            }
            catch (JsonException)
            {
                levels = null;
            }
        }

        return new ChoiceReplace(policy, levels, rest, count ?? DefaultCount);
    }
}
