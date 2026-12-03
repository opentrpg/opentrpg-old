using System.Globalization;
using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly List<(string Path, string Index)> _companionCreatureReferences = [];

    private void CheckCompanionCreatureReferences(ContentPackRows rows)
    {
        foreach (var (path, index) in _companionCreatureReferences)
        {
            if (!rows.Creatures.Any(c => c.Index == index) && _context.Creatures?.Contains(index) != true)
            {
                AddError(path, string.Format(Strings.PackCreatureNotFound, index));
            }
        }
    }

    private string? Companion(string path, PackCompanionJson? companion)
    {
        if (companion is null)
        {
            return null;
        }

        var valid = true;
        double maxCr = CompanionRule.MaxChallengeRatingLimit;
        var sizes = new List<string>();
        var creatures = new List<string>();
        ForEachText($"{path}.creatureIndexes", companion.CreatureIndexes, (creaturePath, value) =>
        {
            if (Reference(creaturePath, value) is { } index && !creatures.Contains(index))
            {
                creatures.Add(index);
                _companionCreatureReferences.Add((creaturePath, index));
            }
        });
        if (creatures.Count > CompanionRule.MaxCreatureIndexes)
        {
            AddError($"{path}.creatureIndexes", string.Format(Strings.PackMaxCreatures, CompanionRule.MaxCreatureIndexes));
            valid = false;
        }

        if (companion.BeastFilter is not { } filter)
        {
            if (creatures.Count == 0)
            {
                AddError($"{path}.beastFilter", Strings.PackRequiredOrCreatureIndexes);
                valid = false;
            }
        }
        else
        {
            if (filter.MaxChallengeRating is not { } cr)
            {
                AddError($"{path}.beastFilter.maxChallengeRating", Strings.PackRequiredField);
                valid = false;
            }
            else if (cr is < 0 or > CompanionRule.MaxChallengeRatingLimit || double.IsNaN(cr))
            {
                AddError($"{path}.beastFilter.maxChallengeRating", string.Format(Strings.PackChallengeRatingMax, CompanionRule.MaxChallengeRatingLimit.ToString(CultureInfo.InvariantCulture)));
                valid = false;
            }
            else
            {
                maxCr = cr;
            }

            for (var i = 0; i < (filter.Sizes?.Count ?? 0); i++)
            {
                var size = filter.Sizes![i]?.Trim();
                var known = CompanionRule.AllSizes.FirstOrDefault(s => string.Equals(s, size, StringComparison.OrdinalIgnoreCase));
                if (known is null)
                {
                    AddError($"{path}.beastFilter.sizes[{i}]", string.Format(Strings.PackSizeUnknown, string.Join(", ", CompanionRule.AllSizes)));
                    valid = false;
                }
                else if (!sizes.Contains(known))
                {
                    sizes.Add(known);
                }
            }
        }

        int? perLevel = null;
        IReadOnlyList<CompanionHitPointsTerm>? terms = null;
        if (companion.HitPoints is not null && !CompanionRule.TryParseHitPoints(companion.HitPoints, out perLevel))
        {
            terms = CompanionRule.ParseHitPointsFormula(companion.HitPoints);
            if (terms is null)
            {
                AddError(
                    $"{path}.hitPoints",
                    string.Format(Strings.PackCompanionHitPointsFormula, CompanionRule.BeastHitPoints, CompanionRule.MinHitPointsMultiplier, CompanionRule.MaxHitPointsMultiplier));
                valid = false;
            }
        }

        var maxCount = 1;
        var byProficiency = false;
        if (companion.MaxCount is { } count && count.ValueKind != JsonValueKind.Null)
        {
            if (count.ValueKind == JsonValueKind.String && count.GetString() == CompanionRule.ProficiencyBonusCount)
            {
                byProficiency = true;
            }
            else if (count.ValueKind == JsonValueKind.Number && count.TryGetInt32(out var number) && number is >= 1 and <= CompanionRule.MaxCountLimit)
            {
                maxCount = number;
            }
            else
            {
                AddError($"{path}.maxCount", string.Format(Strings.PackCompanionCount, CompanionRule.MaxCountLimit, CompanionRule.ProficiencyBonusCount));
                valid = false;
            }
        }

        var budget = new Dictionary<int, double>();
        foreach (var (levelText, value) in companion.CrBudgetByLevel ?? [])
        {
            var entryPath = $"{path}.crBudgetByLevel.{levelText}";
            if (!int.TryParse(levelText, NumberStyles.None, CultureInfo.InvariantCulture, out var level) || level is < 1 or > 20)
            {
                AddError(entryPath, Strings.PackKeyMustBeLevel1To20);
                valid = false;
            }
            else if (value is not { } total || total is < 0 or > 100 || double.IsNaN(total))
            {
                AddError(entryPath, Strings.PackTotalChallengeRating);
                valid = false;
            }
            else
            {
                budget[level] = total;
            }
        }

        var bonuses = CompanionBonuses.None;
        if (companion.Bonuses is { } bonusJson)
        {
            if (CompanionBonusValues(path, bonusJson) is { } parsedBonuses)
            {
                bonuses = parsedBonuses;
            }
            else
            {
                valid = false;
            }
        }

        var features = new Dictionary<int, string>();
        foreach (var (levelText, text) in companion.FeaturesByLevel ?? [])
        {
            var entryPath = $"{path}.featuresByLevel.{levelText}";
            if (!int.TryParse(levelText, NumberStyles.None, CultureInfo.InvariantCulture, out var level) || level is < 1 or > 20)
            {
                AddError(entryPath, Strings.PackKeyMustBeLevel1To20);
                valid = false;
            }
            else if (NullableText(entryPath, text, CompanionRule.FeatureTextMaxLength) is { } feature)
            {
                features[level] = feature;
            }
        }

        if (!valid)
        {
            return null;
        }

        sizes = [.. CompanionRule.AllSizes.Where(sizes.Contains)];
        return new CompanionRule(
            maxCr,
            sizes,
            perLevel,
            companion.ProficiencyBonusFromCharacter ?? false,
            companion.AttackBonusFromCharacter ?? false)
        {
            CreatureIndexes = creatures,
            MaxCount = maxCount,
            MaxCountIsProficiencyBonus = byProficiency,
            ChallengeBudgetByLevel = budget,
            HitPointsTerms = terms,
            Bonuses = bonuses,
            FeaturesByLevel = features,
        }.ToJson();
    }
}
