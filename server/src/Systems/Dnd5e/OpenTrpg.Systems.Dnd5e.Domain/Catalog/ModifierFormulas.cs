using System.Globalization;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class ModifierFormulas
{
    public const string WalkingSpeed = "walk";
    public const string WalkingSpeedName = "speed:walk";

    public static FormulaVocabulary Vocabulary => ResourceFormulas.Vocabulary;

    public static FormulaVocabulary SpeedVocabulary { get; } =
        ResourceFormulas.Vocabulary.WithKeyed(FormulaScope.Unscoped, FormulaVocabulary.Speed, mode => mode == WalkingSpeed);

    public static FormulaVocabulary For(ItemModifierKind kind) => kind == ItemModifierKind.Speed ? SpeedVocabulary : Vocabulary;

    public static Formula? Parse(string? text, ItemModifierKind kind) =>
        text is null ? null : Formula.Parse(text, For(kind)).Formula is { } formula && !ResourceFormulas.HasDice(formula) ? formula : null;

    public static IReadOnlyList<BreakdownPart>? Parts(string text, ItemModifierKind kind, string origin, IFormulaVariables variables)
    {
        ArgumentNullException.ThrowIfNull(variables);
        if (Parse(text, kind) is not { } formula)
        {
            return null;
        }

        var value = formula.Evaluate(variables);
        return [.. formula.Terms.Select((term, i) =>
        {
            var number = int.Parse(value.Terms[i].Value, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture);
            return term.Node is FormulaNumber
                ? new BreakdownPart(Characters.BreakdownSources.Feature, origin, number)
                : new BreakdownPart(Characters.BreakdownSources.Feature, $"{origin}: {ResourceFormulas.TermLabel(term, origin).Label}", number);
        })];
    }
}
