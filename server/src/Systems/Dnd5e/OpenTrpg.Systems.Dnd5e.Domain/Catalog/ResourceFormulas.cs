using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class ResourceFormulas
{
    public const string ResourcePrefix = "resource";
    public const string CounterPrefix = "counter";

    public static FormulaVocabulary Vocabulary { get; } = FormulaVocabulary.Empty
        .WithAbilities(FormulaScope.Unscoped)
        .WithNames(
            FormulaScope.Unscoped,
            "level",
            FormulaVocabulary.ClassLevel,
            FormulaVocabulary.HalfClassLevel,
            FormulaVocabulary.HalfClassLevelUp)
        .WithKeyed(FormulaScope.Unscoped, ResourcePrefix)
        .WithKeyed(FormulaScope.Unscoped, CounterPrefix);

    public static FormulaVocabulary DiceOnly => FormulaVocabulary.Empty;

    public static Formula? Parse(string? text) => text is null ? null : Formula.Parse(text, Vocabulary).Formula;

    public static bool HasDice(Formula formula)
    {
        ArgumentNullException.ThrowIfNull(formula);
        return formula.Terms.Any(t => t.Node is FormulaDice);
    }

    public static int? Constant(Formula formula) =>
        formula is { Terms: var terms } && terms.All(t => t.Node is FormulaNumber)
            ? terms.Sum(t => ((FormulaNumber)t.Node).Value * (t.Negative ? -1 : 1))
            : null;

    internal static void AddTerms(BreakdownBuilder builder, Formula formula, IFormulaVariables variables, string constantLabel)
    {
        var value = formula.Evaluate(variables);
        for (var i = 0; i < formula.Terms.Count; i++)
        {
            var (source, label) = TermLabel(formula.Terms[i], constantLabel);
            builder.Add(source, label, int.TryParse(value.Terms[i].Value, out var number) ? number : 0);
        }
    }

    public static IReadOnlyList<DicePart> DiceParts(Formula formula, FormulaValue value, string constantLabel)
    {
        ArgumentNullException.ThrowIfNull(formula);
        ArgumentNullException.ThrowIfNull(value);
        return [.. formula.Terms.Select((t, i) => new DicePart(t.Node is FormulaDice ? constantLabel : TermLabel(t, constantLabel).Label, value.Terms[i].Value))];
    }

    internal static (string Source, string Label) TermLabel(FormulaTerm term, string constantLabel) => term.Node switch
    {
        FormulaNumber => (BreakdownSources.Feature, constantLabel),
        FormulaName name => NameLabel(name.Name, term.Source),
        FormulaBinary { Operator: '*', Left: FormulaNumber factor, Right: FormulaName name } =>
            NameLabel(name.Name, term.Source) is var (source, label) ? (source, $"{factor.Value} × {label}") : default,
        _ => (BreakdownSources.Feature, term.Source),
    };

    private static (string Source, string Label) NameLabel(string name, string text) => name switch
    {
        FormulaVocabulary.Proficiency => (BreakdownSources.Proficiency, BreakdownLabels.Proficiency),
        FormulaVocabulary.ClassLevel => (BreakdownSources.Class, BreakdownLabels.ClassLevel),
        FormulaVocabulary.HalfClassLevel => (BreakdownSources.Class, BreakdownLabels.HalfClassLevel),
        ModifierFormulas.WalkingSpeedName => (BreakdownSources.Feature, BreakdownLabels.WalkingSpeed),
        ScaleVariables.CharacterLevel => (BreakdownSources.Feature, BreakdownLabels.CharacterLevel),
        _ when name.StartsWith("mod:", StringComparison.Ordinal) && Abilities.IsValid(name[4..]) => (BreakdownSources.Ability, BreakdownLabels.Ability(name[4..])),
        _ => (BreakdownSources.Feature, text),
    };
}
