using System.Globalization;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class PreparedFormula
{
    public const int MaxLength = 100;

    public static string? Problem(string? formula)
    {
        if (string.IsNullOrWhiteSpace(formula))
        {
            return Strings.CatalogPreparedFormulaEmpty;
        }

        if (formula.Length > MaxLength)
        {
            return string.Format(Strings.CatalogPreparedFormulaTooLong, MaxLength);
        }

        foreach (var term in Terms(formula))
        {
            if (!IsTerm(term))
            {
                return string.Format(Strings.CatalogPreparedFormulaUnknownTerm, term);
            }
        }

        return null;
    }

    public static int? Evaluate(string? formula, int classLevel, Func<string, int> abilityModifier)
    {
        ArgumentNullException.ThrowIfNull(abilityModifier);
        if (Problem(formula) is not null)
        {
            return null;
        }

        var total = 0;
        foreach (var term in Terms(formula!))
        {
            total += term switch
            {
                "classLevel" => classLevel,
                "halfClassLevel" => classLevel / 2,
                "thirdClassLevel" => classLevel / 3,
                _ when term.StartsWith("mod:", StringComparison.Ordinal) => abilityModifier(term[4..]),
                _ => int.Parse(term, NumberStyles.None, CultureInfo.InvariantCulture),
            };
        }

        return Math.Max(1, total);
    }

    private static IEnumerable<string> Terms(string formula) =>
        formula.Split('+', StringSplitOptions.TrimEntries);

    private static bool IsTerm(string term) =>
        term is "classLevel" or "halfClassLevel" or "thirdClassLevel"
        || (term.StartsWith("mod:", StringComparison.Ordinal) && Abilities.IsValid(term[4..]))
        || (term.Length is >= 1 and <= 2 && int.TryParse(term, NumberStyles.None, CultureInfo.InvariantCulture, out _));
}
