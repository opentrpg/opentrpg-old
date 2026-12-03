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
        return Parts(formula, classLevel) is { } parts ? Math.Max(1, parts.Base + parts.Abilities.Sum(abilityModifier)) : null;
    }

    public static PreparedParts? Parts(string? formula, int classLevel)
    {
        if (Problem(formula) is not null)
        {
            return null;
        }

        var total = 0;
        var abilities = new List<string>();
        foreach (var term in Terms(formula!))
        {
            if (term.StartsWith("mod:", StringComparison.Ordinal))
            {
                abilities.Add(term[4..]);
                continue;
            }

            total += term switch
            {
                "classLevel" => classLevel,
                "halfClassLevel" => classLevel / 2,
                "thirdClassLevel" => classLevel / 3,
                _ => int.Parse(term, NumberStyles.None, CultureInfo.InvariantCulture),
            };
        }

        return new PreparedParts(total, abilities);
    }

    private static IEnumerable<string> Terms(string formula) =>
        formula.Split('+', StringSplitOptions.TrimEntries);

    private static bool IsTerm(string term) =>
        term is "classLevel" or "halfClassLevel" or "thirdClassLevel"
        || (term.StartsWith("mod:", StringComparison.Ordinal) && Abilities.IsValid(term[4..]))
        || (term.Length is >= 1 and <= 2 && int.TryParse(term, NumberStyles.None, CultureInfo.InvariantCulture, out _));
}

public sealed record PreparedParts(int Base, IReadOnlyList<string> Abilities);
