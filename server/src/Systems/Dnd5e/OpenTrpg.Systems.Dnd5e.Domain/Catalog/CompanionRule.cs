using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed partial record CompanionRule
{
    public const string BeastType = "beast";
    public const double MaxChallengeRatingLimit = 30;
    public const int MaxCountLimit = 20;
    public const int MaxCreatureIndexes = 50;
    public const int MaxArchetypes = 10;
    public const int FeatureTextMaxLength = 2000;
    public const string WithOwner = "withOwner";
    public const string HitPointsDefault = "self:hp";

    public static IReadOnlyList<string> AllSizes { get; } = ["Tiny", "Small", "Medium", "Large", "Huge", "Gargantuan"];

    public static IReadOnlyList<string> BudgetScales { get; } = [FormulaVocabulary.ClassLevel, "level", FormulaVocabulary.Proficiency];

    public CompanionCreatures Creatures { get; init; } = new();

    public CompanionAbilityChoice? AbilityChoice { get; init; }

    public CompanionStats Stats { get; init; } = new();

    public CompanionGrowth Growth { get; init; } = new();

    public CompanionGroup Group { get; init; } = new();

    [System.Text.Json.Serialization.JsonIgnore]
    public string? TextSource { get; init; }

    [System.Text.Json.Serialization.JsonIgnore]
    public bool ImprovesWithOwner => Growth.AbilityImprovements == WithOwner;

    [System.Text.Json.Serialization.JsonIgnore]
    public FormulaVocabulary Vocabulary => Vocabularies(AbilityChoice?.Key).Stats;

    [System.Text.Json.Serialization.JsonIgnore]
    public FormulaVocabulary OwnerVocabulary => Vocabularies(AbilityChoice?.Key).Owner;

    public static (FormulaVocabulary Stats, FormulaVocabulary Owner) Vocabularies(string? choiceKey)
    {
        IEnumerable<string> keys = choiceKey is null ? [] : [choiceKey];
        return (FormulaVocabulary.Companion.WithChoiceKeys(keys), FormulaVocabulary.Empty.WithCharacter(FormulaScope.Owner).WithChoiceKeys(keys));
    }

    public bool AllowsCreature(string index, string type, double challengeRating, string size)
    {
        if (Creatures.Indexes.Count > 0)
        {
            return Creatures.Indexes.Contains(index, StringComparer.Ordinal);
        }

        var filter = Creatures.Filter ?? new CompanionCreatureFilter();
        return filter.Types.Contains(type, StringComparer.OrdinalIgnoreCase)
            && challengeRating <= filter.MaxChallengeRating
            && (filter.Sizes.Count == 0 || filter.Sizes.Contains(size, StringComparer.OrdinalIgnoreCase));
    }

    public int MaxCountAt(IFormulaVariables owner)
    {
        ArgumentNullException.ThrowIfNull(owner);
        if (Group.MaxCount is not { } text || Formula.Parse(text, OwnerVocabulary).Formula is not { } formula)
        {
            return 1;
        }

        return Math.Clamp(formula.Evaluate(owner).Min, 1, MaxCountLimit);
    }

    public double? ChallengeBudgetAt(IFormulaVariables owner)
    {
        ArgumentNullException.ThrowIfNull(owner);
        if (Group.ChallengeBudget is not { ByLevel.Count: > 0 } budget)
        {
            return null;
        }

        var value = owner.Value(FormulaScope.Owner, budget.Scale ?? FormulaVocabulary.ClassLevel);
        return new ScaledTable<double>(budget.ByLevel).Lookup(value)?.Value ?? 0;
    }

    public CompanionArchetype? Archetype(string? key) =>
        key is null ? null : Growth.Archetypes.FirstOrDefault(a => a.Key == key);

    public IReadOnlyList<(int Level, string Text)> FeaturesAt(int classLevel, string? archetype = null) =>
    [
        .. Growth.FeaturesByLevel.Concat(Archetype(archetype)?.FeaturesByLevel ?? new Dictionary<int, string>())
            .Where(f => f.Key <= classLevel)
            .OrderBy(f => f.Key)
            .Select(f => (f.Key, f.Value)),
    ];
}
