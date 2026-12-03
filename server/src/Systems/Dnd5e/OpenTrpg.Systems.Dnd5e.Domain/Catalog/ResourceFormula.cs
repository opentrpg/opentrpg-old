using System.Globalization;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class ResourceFormula
{
    public const string ProficiencyBonus = "proficiencyBonus";
    public const string ClassLevel = "classLevel";
    public const string HalfClassLevel = "halfClassLevel";
    public const string ModifierPrefix = "mod:";

    public const int MaxFactor = 99;

    public const int MaxTerms = 10;

    public sealed record Term(int Factor, string? Symbol);

    public static IReadOnlyList<Term>? Parse(string? formula) => Parse(formula, IsSymbol);

    internal static IReadOnlyList<Term>? Parse(string? formula, Func<string, bool> isSymbol)
    {
        if (string.IsNullOrWhiteSpace(formula))
        {
            return null;
        }

        var parts = formula.Split('+');
        if (parts.Length > MaxTerms)
        {
            return null;
        }

        var terms = new List<Term>();
        foreach (var part in parts)
        {
            var text = part.Trim();
            if (text.Length == 0)
            {
                return null;
            }

            if (int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out var constant))
            {
                if (constant > CharacterResource.MaxUses)
                {
                    return null;
                }

                terms.Add(new Term(constant, null));
                continue;
            }

            var factor = 1;
            var star = text.IndexOf('*', StringComparison.Ordinal);
            if (star >= 0)
            {
                if (!int.TryParse(text[..star].Trim(), NumberStyles.None, CultureInfo.InvariantCulture, out factor) || factor is < 1 or > MaxFactor)
                {
                    return null;
                }

                text = text[(star + 1)..].Trim();
            }

            if (!isSymbol(text))
            {
                return null;
            }

            terms.Add(new Term(factor, text));
        }

        return terms;
    }

    public static bool IsSymbol(string text) =>
        text is ProficiencyBonus or ClassLevel or HalfClassLevel
        || (text.StartsWith(ModifierPrefix, StringComparison.Ordinal) && Abilities.IsValid(text[ModifierPrefix.Length..]));

    public static int SymbolValue(string symbol, int proficiencyBonus, int classLevel, Func<string, int> abilityModifier) => symbol switch
    {
        ProficiencyBonus => proficiencyBonus,
        ClassLevel => classLevel,
        HalfClassLevel => classLevel / 2,
        _ => abilityModifier(symbol[ModifierPrefix.Length..]),
    };

    internal static void AddTerms(
        BreakdownBuilder builder,
        IReadOnlyList<Term> terms,
        int proficiencyBonus,
        int classLevel,
        Func<string, int> abilityModifier,
        string constantLabel)
    {
        foreach (var term in terms)
        {
            if (term.Symbol is not { } symbol)
            {
                builder.Add(BreakdownSources.Feature, constantLabel, term.Factor);
                continue;
            }

            var (source, label) = symbol switch
            {
                ProficiencyBonus => (BreakdownSources.Proficiency, BreakdownLabels.Proficiency),
                ClassLevel => (BreakdownSources.Class, BreakdownLabels.ClassLevel),
                HalfClassLevel => (BreakdownSources.Class, BreakdownLabels.HalfClassLevel),
                _ => (BreakdownSources.Ability, BreakdownLabels.Ability(symbol[ModifierPrefix.Length..])),
            };
            var value = SymbolValue(symbol, proficiencyBonus, classLevel, abilityModifier);
            builder.Add(source, term.Factor == 1 ? label : $"{term.Factor} × {label}", term.Factor * value);
        }
    }
}
