using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record StartingEquipment(
    IReadOnlyList<StartingItem> Fixed,
    IReadOnlyList<StartingEquipmentChoice> Choices,
    StartingGold? Gold,
    int? FixedGoldCp)
{
    public const int MaxQuantity = 1000;
    public const int MaxChoose = 20;

    public static StartingEquipment Empty { get; } = new([], [], null, null);

    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    public IReadOnlyList<string> ItemIndexes() =>
        Fixed.Concat(Choices.SelectMany(c => c.Options).SelectMany(o => o.Items))
            .SelectMany(i => (i.Contents ?? []).Prepend(i))
            .Select(i => i.Item)
            .Distinct(StringComparer.Ordinal)
            .ToList();

    public IReadOnlyList<string> CategoryIndexes() =>
        Choices.SelectMany(c => c.Options).SelectMany(o => o.Categories).Select(c => c.Category).Distinct(StringComparer.Ordinal).ToList();

    public string ToJson() => JsonSerializer.Serialize(this, Options);

    public static StartingEquipment? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            var stored = JsonSerializer.Deserialize<StartingEquipment>(json, Options);
            return stored is null ? null : Normalize(stored);
        }
        catch (JsonException)
        {
            return null;
        }
        catch (NotSupportedException)
        {
            return null;
        }
    }

    private static StartingEquipment Normalize(StartingEquipment stored) => new(
        Items(stored.Fixed),
        (stored.Choices ?? [])
            .Where(c => c is not null)
            .Select(c => new StartingEquipmentChoice(
                c.Description ?? string.Empty,
                Math.Max(1, c.Choose),
                (c.Options ?? [])
                    .Where(o => o is not null)
                    .Select(o => new StartingEquipmentOption(
                        o.Label ?? string.Empty,
                        Items(o.Items),
                        (o.Categories ?? []).Where(k => !string.IsNullOrWhiteSpace(k?.Category)).Select(k => k with { Choose = Math.Max(1, k.Choose) }).ToList())
                    {
                        Localized = o.Localized,
                    })
                    .ToList())
            {
                Localized = c.Localized,
            })
            .ToList(),
        stored.Gold is { Dice.Length: > 0, Multiplier: > 0 } gold ? gold : null,
        stored.FixedGoldCp is > 0 ? stored.FixedGoldCp : null);

    private static List<StartingItem> Items(IReadOnlyList<StartingItem>? items) =>
        (items ?? [])
            .Where(i => !string.IsNullOrWhiteSpace(i?.Item))
            .Select(i => i with
            {
                Quantity = Math.Max(1, i.Quantity),
                Contents = i.Contents is { Count: > 0 } contents ? Items(contents) : null,
            })
            .ToList();
}

public sealed record StartingItem(string Item, int Quantity, string? Name = null, IReadOnlyList<StartingItem>? Contents = null)
{
    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

public sealed record StartingEquipmentChoice(string Description, int Choose, IReadOnlyList<StartingEquipmentOption> Options)
{
    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

public sealed record StartingEquipmentOption(string Label, IReadOnlyList<StartingItem> Items, IReadOnlyList<StartingCategoryPick> Categories)
{
    public const string IfProficientSuffix = "(if proficient)";

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    [JsonIgnore]
    public bool IfProficient => Items.Count > 0 && Label.TrimEnd().EndsWith(IfProficientSuffix, StringComparison.OrdinalIgnoreCase);
}

public sealed record StartingCategoryPick(
    string Category,
    int Choose,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)] bool ProficientOnly = false);

public sealed record StartingGold(string Dice, int Multiplier);

public sealed class EquipmentCategory
{
    public required string Index { get; init; }

    public required string Name { get; init; }

    public IReadOnlyList<string> ItemIndexes { get; init; } = [];

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;
}
