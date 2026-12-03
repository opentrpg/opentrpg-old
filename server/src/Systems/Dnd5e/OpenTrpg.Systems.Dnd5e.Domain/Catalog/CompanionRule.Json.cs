using System.Globalization;
using System.Text.Json;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed partial record CompanionRule
{
    public string ToJson() => JsonSerializer.Serialize(
        new
        {
            beastFilter = new { maxChallengeRating = MaxChallengeRating, sizes = Sizes },
            hitPoints = HitPointsText,
            proficiencyBonusFromCharacter = ProficiencyBonusFromCharacter,
            attackBonusFromCharacter = AttackBonusFromCharacter,
            creatureIndexes = CreatureIndexes.Count > 0 ? CreatureIndexes : null,
            maxCount = MaxCountIsProficiencyBonus ? (object)ProficiencyBonusCount : MaxCount != 1 ? MaxCount : null,
            crBudgetByLevel = ChallengeBudgetByLevel.Count > 0
                ? ChallengeBudgetByLevel.OrderBy(b => b.Key).ToDictionary(b => b.Key.ToString(CultureInfo.InvariantCulture), b => b.Value)
                : null,
            scale = ChallengeBudgetScale,
            bonuses = Bonuses.IsEmpty ? null : Bonuses,
            featuresByLevel = FeaturesByLevel.Count > 0
                ? FeaturesByLevel.OrderBy(f => f.Key).ToDictionary(f => f.Key.ToString(CultureInfo.InvariantCulture), f => f.Value)
                : null,
        },
        JsonOptions);

    public static CompanionRule? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            using var document = JsonDocument.Parse(json);
            var root = document.RootElement;
            if (root.ValueKind != JsonValueKind.Object
                || !root.TryGetProperty("beastFilter", out var filter) || filter.ValueKind != JsonValueKind.Object
                || !filter.TryGetProperty("maxChallengeRating", out var cr) || cr.ValueKind != JsonValueKind.Number)
            {
                return null;
            }

            var sizes = filter.TryGetProperty("sizes", out var list) && list.ValueKind == JsonValueKind.Array
                ? list.EnumerateArray().Where(e => e.ValueKind == JsonValueKind.String).Select(e => e.GetString()!).ToList()
                : [];
            var hitPoints = root.TryGetProperty("hitPoints", out var hp) && hp.ValueKind == JsonValueKind.String ? hp.GetString() : BeastHitPoints;
            IReadOnlyList<CompanionHitPointsTerm>? terms = null;
            if (!TryParseHitPoints(hitPoints, out var perLevel))
            {
                perLevel = null;
                terms = ParseHitPointsFormula(hitPoints);
            }

            var maxCount = root.TryGetProperty("maxCount", out var count) ? count : default;
            return new CompanionRule(
                cr.GetDouble(),
                sizes,
                perLevel,
                Flag(root, "proficiencyBonusFromCharacter"),
                Flag(root, "attackBonusFromCharacter"))
            {
                CreatureIndexes = root.TryGetProperty("creatureIndexes", out var creatures) && creatures.ValueKind == JsonValueKind.Array
                    ? creatures.EnumerateArray().Where(e => e.ValueKind == JsonValueKind.String).Select(e => e.GetString()!).ToList()
                    : [],
                MaxCount = maxCount.ValueKind == JsonValueKind.Number && maxCount.TryGetInt32(out var fixedCount) ? Math.Clamp(fixedCount, 1, MaxCountLimit) : 1,
                MaxCountIsProficiencyBonus = maxCount.ValueKind == JsonValueKind.String && maxCount.GetString() == ProficiencyBonusCount,
                ChallengeBudgetByLevel = root.TryGetProperty("crBudgetByLevel", out var budget) && budget.ValueKind == JsonValueKind.Object
                    ? budget.EnumerateObject()
                        .Where(p => int.TryParse(p.Name, NumberStyles.None, CultureInfo.InvariantCulture, out _) && p.Value.ValueKind == JsonValueKind.Number)
                        .ToDictionary(p => int.Parse(p.Name, CultureInfo.InvariantCulture), p => p.Value.GetDouble())
                    : new Dictionary<int, double>(),
                ChallengeBudgetScale = root.TryGetProperty("scale", out var scale) && scale.ValueKind == JsonValueKind.String ? scale.GetString() : null,
                HitPointsTerms = terms,
                Bonuses = root.TryGetProperty("bonuses", out var bonuses) && bonuses.ValueKind == JsonValueKind.Object
                    ? new CompanionBonuses(Text(bonuses, "armorClass"), Text(bonuses, "savingThrows"), Text(bonuses, "attack"), Text(bonuses, "damage"))
                    : CompanionBonuses.None,
                FeaturesByLevel = root.TryGetProperty("featuresByLevel", out var features) && features.ValueKind == JsonValueKind.Object
                    ? features.EnumerateObject()
                        .Where(p => int.TryParse(p.Name, NumberStyles.None, CultureInfo.InvariantCulture, out _) && p.Value.ValueKind == JsonValueKind.String)
                        .ToDictionary(p => int.Parse(p.Name, CultureInfo.InvariantCulture), p => p.Value.GetString()!)
                    : new Dictionary<int, string>(),
            };
        }
        catch (JsonException)
        {
            return null;
        }
    }

    private static string? Text(JsonElement root, string name) =>
        root.TryGetProperty(name, out var value) ? value.ValueKind switch
        {
            JsonValueKind.String => value.GetString(),
            JsonValueKind.Number => value.GetRawText(),
            _ => null,
        } : null;

    private static bool Flag(JsonElement root, string name) =>
        root.TryGetProperty(name, out var value) && value.ValueKind == JsonValueKind.True;

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingNull,
    };
}
