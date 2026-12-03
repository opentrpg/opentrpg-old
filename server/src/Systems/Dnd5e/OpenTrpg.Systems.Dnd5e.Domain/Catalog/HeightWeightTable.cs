using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed partial record HeightWeightTable(int BaseHeightInches, string HeightModifier, int BaseWeightPounds, string WeightModifier)
{
    public const int MinBase = 1;
    public const int MaxBaseHeightInches = 120;
    public const int MaxBaseWeightPounds = 1000;
    public const int MaxDiceCount = 10;
    public const int MaxDieSides = 100;
    public const int MaxConstant = 100;

    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    public int HeightFor(int heightRoll) => BaseHeightInches + heightRoll;

    public int WeightFor(int heightRoll, int weightRoll) => BaseWeightPounds + (heightRoll * weightRoll);

    public string? Validate()
    {
        if (BaseHeightInches is < MinBase or > MaxBaseHeightInches)
        {
            return string.Format(Strings.CatalogHeightBaseRange, MinBase, MaxBaseHeightInches);
        }

        if (BaseWeightPounds is < MinBase or > MaxBaseWeightPounds)
        {
            return string.Format(Strings.CatalogWeightBaseRange, MinBase, MaxBaseWeightPounds);
        }

        if (!IsValidModifier(HeightModifier))
        {
            return string.Format(Strings.CatalogHeightModifierInvalid, HeightModifier);
        }

        if (!IsValidModifier(WeightModifier))
        {
            return string.Format(Strings.CatalogWeightModifierInvalid, WeightModifier);
        }

        return null;
    }

    public static bool IsValidModifier(string? modifier)
    {
        if (string.IsNullOrWhiteSpace(modifier))
        {
            return false;
        }

        var match = ModifierPattern().Match(modifier.Trim());
        if (!match.Success)
        {
            return false;
        }

        if (match.Groups["constant"].Success)
        {
            return int.TryParse(match.Groups["constant"].Value, NumberStyles.None, CultureInfo.InvariantCulture, out var constant)
                && constant is >= 1 and <= MaxConstant;
        }

        return int.TryParse(match.Groups["count"].Value, NumberStyles.None, CultureInfo.InvariantCulture, out var count)
            && int.TryParse(match.Groups["sides"].Value, NumberStyles.None, CultureInfo.InvariantCulture, out var sides)
            && count is >= 1 and <= MaxDiceCount
            && sides is >= 2 and <= MaxDieSides;
    }

    public HeightWeightTable Normalize() => this with
    {
        HeightModifier = HeightModifier.Trim().ToLowerInvariant(),
        WeightModifier = WeightModifier.Trim().ToLowerInvariant(),
    };

    public string ToJson() => JsonSerializer.Serialize(this, Options);

    public static HeightWeightTable? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            var table = JsonSerializer.Deserialize<HeightWeightTable>(json, Options);
            return table is { HeightModifier: not null, WeightModifier: not null } && table.Validate() is null ? table : null;
        }
        catch (JsonException)
        {
            return null;
        }
    }

    [GeneratedRegex(@"^(?:(?<count>\d{1,2})[dD](?<sides>\d{1,3})|(?<constant>\d{1,3}))$", RegexOptions.CultureInvariant)]
    private static partial Regex ModifierPattern();
}
