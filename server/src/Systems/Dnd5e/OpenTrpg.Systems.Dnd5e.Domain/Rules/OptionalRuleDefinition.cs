using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Domain.Rules;

public sealed class OptionalRuleDefinition
{
    public const int MaxParameters = 5;

    public required string Index { get; init; }

    public required string Kind { get; init; }

    public required string Name { get; init; }

    public string? LocalizedNamesJson { get; init; }

    public IReadOnlyList<string> Description { get; init; } = [];

    public required string ParametersJson { get; init; }

    public required string Source { get; init; }

    public IReadOnlyList<OptionalRuleParameter> Parameters => OptionalRuleParameter.ParseAll(ParametersJson);
}

public sealed record OptionalRuleParameter(string Index, int Min, int Max, int Default)
{
    public string Name { get; init; } = string.Empty;

    public IReadOnlyDictionary<string, string>? LocalizedNames { get; init; }

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public static IReadOnlyList<OptionalRuleParameter> ParseAll(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return [];
        }

        try
        {
            return JsonSerializer.Deserialize<List<OptionalRuleParameter>>(json, JsonOptions) ?? [];
        }
        catch (JsonException)
        {
            return [];
        }
    }

    public static string Serialize(IReadOnlyList<OptionalRuleParameter> parameters) => JsonSerializer.Serialize(parameters, JsonOptions);
}

public static class OptionalRuleKinds
{
    public const string InspirationStack = "inspirationStack";
    public const string DesperationPoints = "desperationPoints";
    public const string StarterFeats = "starterFeats";
    public const string MaxParameter = "max";

    public static IReadOnlyList<string> All { get; } = [InspirationStack, DesperationPoints, StarterFeats];

    public static IReadOnlyList<string> RequiredParameters(string kind) => kind switch
    {
        InspirationStack or DesperationPoints => [MaxParameter],
        _ => [],
    };
}

public sealed record EnabledOptionalRule(string Index, IReadOnlyDictionary<string, int> Values)
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public static IReadOnlyList<EnabledOptionalRule> ParseAll(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return [];
        }

        try
        {
            return JsonSerializer.Deserialize<List<EnabledOptionalRule>>(json, JsonOptions) ?? [];
        }
        catch (JsonException)
        {
            return [];
        }
    }

    public static string Serialize(IReadOnlyList<EnabledOptionalRule> rules) => JsonSerializer.Serialize(rules, JsonOptions);
}
