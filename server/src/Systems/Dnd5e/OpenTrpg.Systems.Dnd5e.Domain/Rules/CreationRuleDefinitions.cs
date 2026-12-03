using OpenTrpg.Core.Domain.Catalog;
using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Rules;

public sealed class AbilityScoreMethodDefinition
{
    public required string Index { get; init; }

    public required string Kind { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public IReadOnlyList<string> Description { get; init; } = [];

    public required string DataJson { get; init; }

    public required string Source { get; init; }

    public string? ProvenanceJson { get; init; }

    public AbilityScoreMethodData Data => AbilityScoreMethodData.Parse(DataJson);
}

public sealed record AbilityScoreMethodData
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public int? Count { get; init; }

    public int? Sides { get; init; }

    public int? Drop { get; init; }

    public IReadOnlyList<int>? Values { get; init; }

    public int? Budget { get; init; }

    public int? Min { get; init; }

    public int? Max { get; init; }

    public IReadOnlyDictionary<int, int>? Costs { get; init; }

    public static AbilityScoreMethodData Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return new AbilityScoreMethodData();
        }

        try
        {
            return JsonSerializer.Deserialize<AbilityScoreMethodData>(json, JsonOptions) ?? new AbilityScoreMethodData();
        }
        catch (JsonException)
        {
            return new AbilityScoreMethodData();
        }
    }

    public string Serialize() => JsonSerializer.Serialize(this, JsonOptions);
}

public static class AbilityScoreMethodKinds
{
    public const string Roll = "roll";
    public const string Array = "array";
    public const string PointBuy = "pointBuy";

    public static IReadOnlyList<string> All { get; } = [Roll, Array, PointBuy];

    public static bool Accepts(string kind, AbilityScoreMethodData data, IReadOnlyList<int> scores)
    {
        ArgumentNullException.ThrowIfNull(data);
        ArgumentNullException.ThrowIfNull(scores);
        return kind switch
        {
            Roll => scores.All(s => s >= data.Count - (data.Drop ?? 0) && s <= (data.Count - (data.Drop ?? 0)) * data.Sides),
            Array => data.Values is { } values && values.Order().SequenceEqual(scores.Order()),
            PointBuy => data.Costs is { } costs
                && scores.All(s => s >= data.Min && s <= data.Max && costs.ContainsKey(s))
                && scores.Sum(s => costs[s]) <= data.Budget,
            _ => false,
        };
    }
}

public sealed class HitPointModeDefinition
{
    public required string Index { get; init; }

    public required string Kind { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public required string Source { get; init; }

    public string? ProvenanceJson { get; init; }
}

public static class HitPointModeKinds
{
    public const string Roll = "roll";
    public const string Fixed = "fixed";

    public static IReadOnlyList<string> All { get; } = [Roll, Fixed];

    public static string Of(HpMode mode) => mode == HpMode.Roll ? Roll : Fixed;
}
