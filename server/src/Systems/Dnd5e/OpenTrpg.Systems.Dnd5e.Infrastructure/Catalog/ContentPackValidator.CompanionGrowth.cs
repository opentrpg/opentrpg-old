using System.Globalization;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private CompanionStats CompanionStatsOf(string path, PackCompanionStatsJson? stats, FormulaVocabulary vocabulary)
    {
        if (stats is null)
        {
            return new CompanionStats();
        }

        var speed = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var (mode, text) in stats.Speed ?? [])
        {
            var modePath = $"{path}.speed.{mode}";
            if (!FormulaVocabulary.SpeedModes.Contains(mode))
            {
                AddError(modePath, string.Format(Strings.PackAllowedValues, string.Join(", ", FormulaVocabulary.SpeedModes)));
            }
            else if (CompanionFormula(modePath, text ?? string.Empty, vocabulary) is { } formula)
            {
                speed[mode] = formula;
            }
        }

        return new CompanionStats
        {
            HitPoints = CompanionFormula($"{path}.hitPoints", stats.HitPoints, vocabulary, dice: true),
            ArmorClass = CompanionFormula($"{path}.armorClass", stats.ArmorClass, vocabulary),
            AttackBonus = CompanionFormula($"{path}.attackBonus", stats.AttackBonus, vocabulary),
            DamageBonus = CompanionFormula($"{path}.damageBonus", stats.DamageBonus, vocabulary),
            Saves = CompanionFormula($"{path}.saves", stats.Saves, vocabulary),
            SaveDc = CompanionFormula($"{path}.saveDc", stats.SaveDc, vocabulary),
            Speed = speed,
        };
    }

    private CompanionGrowth CompanionGrowthOf(string path, PackCompanionGrowthJson? growth)
    {
        if (growth is null)
        {
            return new CompanionGrowth();
        }

        var archetypes = new List<CompanionArchetype>();
        if (growth.Archetypes?.Count > CompanionRule.MaxArchetypes)
        {
            AddError($"{path}.archetypes", string.Format(Strings.PackMaxEntries, CompanionRule.MaxArchetypes));
        }

        ForEach($"{path}.archetypes", growth.Archetypes, (archetypePath, archetype) =>
        {
            var key = ModeKey($"{archetypePath}.key", archetype.Key);
            var name = RequiredText($"{archetypePath}.name", archetype.Name, ShortTextMaxLength);
            if (key is not null && archetypes.Any(a => a.Key == key))
            {
                AddError($"{archetypePath}.key", Strings.PackCompanionArchetypeRepeated);
            }
            else if (key is not null)
            {
                archetypes.Add(new CompanionArchetype(key, name, CompanionFeatureTexts($"{archetypePath}.featuresByLevel", archetype.FeaturesByLevel))
                {
                    Localized = Nested(archetypePath, archetype, archetype.Localized),
                });
            }
        });

        return new CompanionGrowth
        {
            AbilityImprovements = Closed($"{path}.abilityImprovements", growth.AbilityImprovements, [CompanionRule.WithOwner], required: false),
            Archetypes = archetypes,
            FeaturesByLevel = CompanionFeatureTexts($"{path}.featuresByLevel", growth.FeaturesByLevel),
            Localized = Nested(path, growth, growth.Localized),
        };
    }

    private Dictionary<int, string> CompanionFeatureTexts(string path, Dictionary<string, string?>? texts)
    {
        var features = new Dictionary<int, string>();
        foreach (var (levelText, text) in texts ?? [])
        {
            var entryPath = $"{path}.{levelText}";
            if (!int.TryParse(levelText, NumberStyles.None, CultureInfo.InvariantCulture, out var level) || level is < 1 or > 20)
            {
                AddError(entryPath, Strings.PackKeyMustBeLevel1To20);
            }
            else if (NullableText(entryPath, text, CompanionRule.FeatureTextMaxLength, TextKind.Rich) is { } feature)
            {
                features[level] = feature;
            }
        }

        return features;
    }

    private CompanionGroup CompanionGroupOf(string path, PackCompanionGroupJson? group, FormulaVocabulary ownerVocabulary)
    {
        if (group is null)
        {
            return new CompanionGroup();
        }

        CompanionChallengeBudget? budget = null;
        if (group.ChallengeBudget is { } json)
        {
            var scale = Closed($"{path}.challengeBudget.scale", json.Scale, CompanionRule.BudgetScales, required: false);
            var (minKey, maxKey) = scale == FormulaVocabulary.Proficiency ? (0, ScaleVariables.MaxKey) : (1, ScaleVariables.MaxLevelKey);
            var byLevel = new Dictionary<int, double>();
            if (json.ByLevel is not { Count: > 0 })
            {
                AddError($"{path}.challengeBudget.byLevel", Strings.PackRequiredField);
            }

            foreach (var (levelText, value) in json.ByLevel ?? [])
            {
                var entryPath = $"{path}.challengeBudget.byLevel.{levelText}";
                if (!int.TryParse(levelText, NumberStyles.None, CultureInfo.InvariantCulture, out var level) || level < minKey || level > maxKey)
                {
                    AddError(entryPath, string.Format(Strings.PackKeyOutOfRange, minKey, maxKey));
                }
                else if (value is not { } total || total is < 0 or > 100 || double.IsNaN(total))
                {
                    AddError(entryPath, Strings.PackTotalChallengeRating);
                }
                else
                {
                    byLevel[level] = total;
                }
            }

            budget = new CompanionChallengeBudget(byLevel, scale);
        }

        return new CompanionGroup
        {
            MaxCount = CompanionFormula($"{path}.maxCount", group.MaxCount, ownerVocabulary),
            ChallengeBudget = budget,
        };
    }
}
