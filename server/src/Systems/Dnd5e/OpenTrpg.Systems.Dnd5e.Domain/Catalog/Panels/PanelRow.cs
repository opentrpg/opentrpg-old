using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed partial record PanelRow
{
    public const int MaxRows = 30;

    public required string Id { get; init; }

    public required string Kind { get; init; }

    public string? Feature { get; init; }

    public int? MinLevel { get; init; }

    public int? MaxLevel { get; init; }

    public string? ActionKind { get; init; }

    public string? Icon { get; init; }

    public string? Resource { get; init; }

    public string? Spend { get; init; }

    public IReadOnlyList<string>? Targets { get; init; }

    public IReadOnlyDictionary<int, string>? ByLevel { get; init; }

    public string? Scale { get; init; }

    public string? Bonus { get; init; }

    public bool Crit { get; init; }

    public string? Label { get; init; }

    public IReadOnlyDictionary<string, string>? LocalizedLabel { get; init; }

    public PanelCost? Cost { get; init; }

    public IReadOnlyList<PanelEffect>? Effects { get; init; }

    public string? Text { get; init; }

    public IReadOnlyDictionary<string, string>? LocalizedText { get; init; }

    public IReadOnlyDictionary<string, PanelValue>? Values { get; init; }

    public string? Source { get; init; }

    public string? Filter { get; init; }

    public IReadOnlyDictionary<string, string>? Labels { get; init; }

    public IReadOnlyDictionary<string, IReadOnlyDictionary<string, string>>? LocalizedLabels { get; init; }

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public static IReadOnlyList<PanelRow> ParseAll(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return [];
        }

        try
        {
            return JsonSerializer.Deserialize<List<PanelRow>>(json, JsonOptions) ?? [];
        }
        catch (JsonException)
        {
            return [];
        }
    }

    public static string Serialize(IReadOnlyList<PanelRow> rows) => JsonSerializer.Serialize(rows, JsonOptions);

    public bool AppliesAt(int classLevel) => classLevel >= (MinLevel ?? 1) && classLevel <= (MaxLevel ?? int.MaxValue);
}

public sealed record PanelCost(string Resource, int Amount);

public sealed record PanelValue(IReadOnlyDictionary<int, string>? ByLevel, string? Expr)
{
    public string? Scale { get; init; }

    public string? At(Formulas.IFormulaVariables variables) =>
        Expr ?? (ByLevel is null ? null : new ScaledTable<string>(ByLevel, Scale).At(variables, ScaleVariables.ClassLevel)?.Value);
}
