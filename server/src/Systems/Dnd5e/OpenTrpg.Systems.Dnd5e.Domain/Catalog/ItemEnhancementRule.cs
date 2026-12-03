using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record ItemEnhancementRule(IReadOnlyList<string> OptionSets, IReadOnlyDictionary<int, int> MaxPerItemByLevel)
{
    public string? Scale { get; init; }

    public const int MaxOptionSets = 10;
    public const int MaxPerItemLimit = 20;

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public int MaxPerItemAt(Formulas.IFormulaVariables variables) =>
        new ScaledTable<int>(MaxPerItemByLevel, Scale).At(variables, ScaleVariables.ClassLevel)?.Value ?? 0;

    public string ToJson() => JsonSerializer.Serialize(
        new Stored(OptionSets.ToList(), MaxPerItemByLevel.ToDictionary(e => e.Key.ToString(CultureInfo.InvariantCulture), e => e.Value), Scale),
        JsonOptions);

    public static ItemEnhancementRule? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            var stored = JsonSerializer.Deserialize<Stored>(json, JsonOptions);
            if (stored?.OptionSets is not { Count: > 0 } sets)
            {
                return null;
            }

            var byLevel = new Dictionary<int, int>();
            foreach (var (key, value) in stored.MaxPerItemByLevel ?? [])
            {
                if (int.TryParse(key, NumberStyles.None, CultureInfo.InvariantCulture, out var level))
                {
                    byLevel[level] = value;
                }
            }

            return new ItemEnhancementRule(sets, byLevel) { Scale = stored.Scale };
        }
        catch (JsonException)
        {
            return null;
        }
    }

    private sealed record Stored(List<string>? OptionSets, Dictionary<string, int>? MaxPerItemByLevel, string? Scale = null);
}

public sealed record ItemEffects
{
    public const string Weapon = "weapon";
    public const string Armor = "armor";
    public const string Shield = "shield";
    public const int MaxBonus = 10;
    public const int MaxDamageSteps = 4;

    public static IReadOnlyList<string> Kinds { get; } = [Weapon, Armor, Shield];

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingDefault,
        Converters = { new JsonStringEnumConverter() },
    };

    public IReadOnlyList<string> AppliesTo { get; init; } = [];

    public int AttackBonus { get; init; }

    public int DamageBonus { get; init; }

    public int ArmorClassBonus { get; init; }

    public IReadOnlyList<string> AddProperties { get; init; } = [];

    public int DamageStep { get; init; }

    public string? DamageType { get; init; }

    public GrantUses? Uses { get; init; }

    public static string? KindOf(EffectiveItem item) => item.Kind switch
    {
        ItemCategory.Weapon => Weapon,
        ItemCategory.Armor => Armor,
        ItemCategory.Shield => Shield,
        _ => null,
    };

    public bool AppliesToItem(EffectiveItem item) =>
        KindOf(item) is { } kind && (AppliesTo.Count == 0 || AppliesTo.Contains(kind, StringComparer.Ordinal));

    public string ToJson() => JsonSerializer.Serialize(this, JsonOptions);

    public static ItemEffects? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            return JsonSerializer.Deserialize<ItemEffects>(json, JsonOptions);
        }
        catch (JsonException)
        {
            return null;
        }
    }
}
