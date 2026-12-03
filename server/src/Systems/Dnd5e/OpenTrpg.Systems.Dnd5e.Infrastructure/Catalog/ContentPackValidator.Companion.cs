using System.Globalization;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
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

        var errors = _errors.Count;
        var creatures = CompanionCreaturesOf($"{path}.creatures", companion.Creatures);
        var choice = CompanionAbilityChoiceOf($"{path}.abilityChoice", companion.AbilityChoice);
        var (statsVocabulary, ownerVocabulary) = CompanionRule.Vocabularies(choice?.Key);
        var rule = new CompanionRule
        {
            Creatures = creatures,
            AbilityChoice = choice,
            Stats = CompanionStatsOf($"{path}.stats", companion.Stats, statsVocabulary),
            Growth = CompanionGrowthOf($"{path}.growth", companion.Growth),
            Group = CompanionGroupOf($"{path}.group", companion.Group, ownerVocabulary),
        };
        rule = CompanionControlOf(path, companion, rule);
        return _errors.Count == errors ? rule.ToJson() : null;
    }

    private CompanionCreatures CompanionCreaturesOf(string path, PackCompanionCreaturesJson? creatures)
    {
        if (creatures is null || (creatures.Indexes is null) == (creatures.Filter is null))
        {
            AddError(path, Strings.PackCompanionCreaturesOneOf);
            return new CompanionCreatures();
        }

        var indexes = new List<string>();
        ForEachText($"{path}.indexes", creatures.Indexes, (creaturePath, value) =>
        {
            if (Reference(creaturePath, value) is { } index && !indexes.Contains(index))
            {
                indexes.Add(index);
                _companionCreatureReferences.Add((creaturePath, index));
            }
        });
        if (indexes.Count > CompanionRule.MaxCreatureIndexes)
        {
            AddError($"{path}.indexes", string.Format(Strings.PackMaxCreatures, CompanionRule.MaxCreatureIndexes));
        }

        return new CompanionCreatures { Indexes = indexes, Filter = creatures.Filter is { } filter ? CompanionFilterOf($"{path}.filter", filter) : null };
    }

    private CompanionCreatureFilter CompanionFilterOf(string path, PackCompanionFilterJson filter)
    {
        var types = new List<string>();
        ForEachText($"{path}.types", filter.Types, (typePath, value) =>
        {
            if (Closed(typePath, value.ToLowerInvariant(), EntityControlValues.CreatureTypes, required: true) is { } type && !types.Contains(type))
            {
                types.Add(type);
            }
        });
        var maxCr = filter.MaxChallengeRating ?? CompanionRule.MaxChallengeRatingLimit;
        if (maxCr is < 0 or > CompanionRule.MaxChallengeRatingLimit || double.IsNaN(maxCr))
        {
            AddError($"{path}.maxChallengeRating", string.Format(Strings.PackChallengeRatingMax, CompanionRule.MaxChallengeRatingLimit.ToString(CultureInfo.InvariantCulture)));
        }

        var sizes = new List<string>();
        ForEachText($"{path}.sizes", filter.Sizes, (sizePath, value) =>
        {
            if (CompanionRule.AllSizes.FirstOrDefault(s => string.Equals(s, value, StringComparison.OrdinalIgnoreCase)) is not { } size)
            {
                AddError(sizePath, string.Format(Strings.PackSizeUnknown, string.Join(", ", CompanionRule.AllSizes)));
            }
            else if (!sizes.Contains(size))
            {
                sizes.Add(size);
            }
        });
        return new CompanionCreatureFilter
        {
            Types = types.Count == 0 ? [CompanionRule.BeastType] : types,
            MaxChallengeRating = maxCr,
            Sizes = [.. CompanionRule.AllSizes.Where(sizes.Contains)],
        };
    }

    private CompanionAbilityChoice? CompanionAbilityChoiceOf(string path, PackCompanionAbilityChoiceJson? choice)
    {
        if (choice is null)
        {
            return null;
        }

        var key = ModeKey($"{path}.key", choice.Key);
        var from = new List<string>();
        ForEachText($"{path}.from", choice.From, (abilityPath, value) =>
        {
            if (Closed(abilityPath, value, Abilities.All, required: true) is { } ability && !from.Contains(ability))
            {
                from.Add(ability);
            }
        });
        if (from.Count < 2)
        {
            AddError($"{path}.from", Strings.PackCompanionAbilityChoiceFrom);
        }

        return key is null ? null : new CompanionAbilityChoice(key, from);
    }

    private string? CompanionFormula(string path, string? value, FormulaVocabulary vocabulary, bool dice = false)
    {
        if (value is null || FormulaText(path, value, vocabulary) is not { } formula)
        {
            return null;
        }

        if (!dice && formula.Terms.Any(t => t.Node is FormulaDice))
        {
            AddError(path, Strings.PackFormulaNoDice);
            return null;
        }

        return formula.Text;
    }
}
