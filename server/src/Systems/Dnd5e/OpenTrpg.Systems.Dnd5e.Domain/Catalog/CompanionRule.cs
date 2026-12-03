using System.Globalization;
using System.Text.Json;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed partial record CompanionRule(
    double MaxChallengeRating,
    IReadOnlyList<string> Sizes,
    int? HitPointsPerClassLevel,
    bool ProficiencyBonusFromCharacter,
    bool AttackBonusFromCharacter)
{
    public const double MaxChallengeRatingLimit = 30;
    public const int MinHitPointsMultiplier = 1;
    public const int MaxHitPointsMultiplier = 20;

    public const string BeastHitPoints = "beast";

    public static IReadOnlyList<string> AllSizes { get; } = ["Tiny", "Small", "Medium", "Large", "Huge", "Gargantuan"];

    public const int MaxCountLimit = 20;
    public const int MaxCreatureIndexes = 50;
    public const int FeatureTextMaxLength = 2000;

    public const string ProficiencyBonusCount = "proficiencyBonus";

    public IReadOnlyList<string> CreatureIndexes { get; init; } = [];

    public int MaxCount { get; init; } = 1;

    public bool MaxCountIsProficiencyBonus { get; init; }

    public IReadOnlyDictionary<int, double> ChallengeBudgetByLevel { get; init; } = new Dictionary<int, double>();

    public string? ChallengeBudgetScale { get; init; }

    public IReadOnlyList<CompanionHitPointsTerm>? HitPointsTerms { get; init; }

    public CompanionBonuses Bonuses { get; init; } = CompanionBonuses.None;

    public IReadOnlyDictionary<int, string> FeaturesByLevel { get; init; } = new Dictionary<int, string>();

    public string HitPointsText => HitPointsTerms is { } terms
        ? string.Join("+", terms.Select(t => t.ToString()))
        : HitPointsPerClassLevel is { } n ? $"max(beast, {n}*classLevel)" : BeastHitPoints;

    public bool Allows(double challengeRating, string size) =>
        challengeRating <= MaxChallengeRating
        && (Sizes.Count == 0 || Sizes.Contains(size, StringComparer.OrdinalIgnoreCase));

    public bool AllowsCreature(string index, bool isBeast, double challengeRating, string size) =>
        CreatureIndexes.Count > 0
            ? CreatureIndexes.Contains(index, StringComparer.Ordinal) && Allows(challengeRating, size)
            : isBeast && Allows(challengeRating, size);

    public int MaxCountFor(int proficiencyBonus) => Math.Clamp(MaxCountIsProficiencyBonus ? proficiencyBonus : MaxCount, 1, MaxCountLimit);

    public double? ChallengeBudgetAt(Formulas.IFormulaVariables variables) =>
        ChallengeBudgetByLevel.Count == 0
            ? null
            : new ScaledTable<double>(ChallengeBudgetByLevel, ChallengeBudgetScale).At(variables, ScaleVariables.ClassLevel)?.Value ?? 0;

    public IReadOnlyList<(int Level, string Text)> FeaturesAt(int classLevel) =>
        [.. FeaturesByLevel.Where(f => f.Key <= classLevel).OrderBy(f => f.Key).Select(f => (f.Key, f.Value))];

    public static IReadOnlyList<CompanionHitPointsTerm>? ParseHitPointsFormula(string? text)
    {
        var parts = (text ?? string.Empty).Split('+', StringSplitOptions.TrimEntries);
        if (parts.Length is 0 or > 10 || parts.Any(p => p.Length == 0))
        {
            return null;
        }

        var terms = new List<CompanionHitPointsTerm>();
        foreach (var part in parts)
        {
            if (int.TryParse(part, NumberStyles.None, CultureInfo.InvariantCulture, out var constant) && constant is >= 0 and <= 999)
            {
                terms.Add(new CompanionHitPointsTerm(CompanionHitPointsTerm.Constant, constant));
                continue;
            }

            var match = HitPointsTermPattern().Match(part);
            if (!match.Success)
            {
                return null;
            }

            var factor = match.Groups[1].Success ? int.Parse(match.Groups[1].Value, NumberStyles.None, CultureInfo.InvariantCulture) : 1;
            if (factor is < 1 or > 99)
            {
                return null;
            }

            terms.Add(new CompanionHitPointsTerm(match.Groups[2].Value, factor));
        }

        return terms.Count(t => t.Symbol == CompanionHitPointsTerm.Beast) > 1 ? null : terms;
    }

    public static bool TryParseHitPoints(string? text, out int? perClassLevel)
    {
        perClassLevel = null;
        var trimmed = text?.Trim() ?? string.Empty;
        if (string.Equals(trimmed, BeastHitPoints, StringComparison.OrdinalIgnoreCase))
        {
            return true;
        }

        var match = HitPointsPattern().Match(trimmed);
        if (!match.Success
            || !int.TryParse(match.Groups[1].Value, NumberStyles.None, CultureInfo.InvariantCulture, out var n)
            || n is < MinHitPointsMultiplier or > MaxHitPointsMultiplier)
        {
            return false;
        }

        perClassLevel = n;
        return true;
    }

    [GeneratedRegex(@"^(?:(\d{1,2})\*)?(beast|characterLevel|classLevel|halfClassLevel|mod:(?:str|dex|con|int|wis|cha))$", RegexOptions.CultureInvariant)]
    private static partial Regex HitPointsTermPattern();

    [GeneratedRegex(@"^max\(\s*beast\s*,\s*(\d{1,2})\s*\*\s*classLevel\s*\)$", RegexOptions.IgnoreCase | RegexOptions.CultureInvariant)]
    private static partial Regex HitPointsPattern();
}
