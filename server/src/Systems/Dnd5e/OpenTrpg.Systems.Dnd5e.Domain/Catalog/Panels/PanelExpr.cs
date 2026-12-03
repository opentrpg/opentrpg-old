using System.Globalization;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record PanelExprContext(int ProficiencyBonus, int ClassLevel, int CharacterLevel, Func<string, int> Modifier);

public sealed record PanelExprValue(int Min, int Max, string Text)
{
    public bool IsFixed => Min == Max && !Text.Contains('d', StringComparison.Ordinal);
}

public static partial class PanelExpr
{
    public const int MaxTerms = 10;

    private static readonly int[] Dice = [4, 6, 8, 10, 12, 20, 100];

    public static bool IsValid(string? expr) => Terms(expr) is not null;

    public static PanelExprValue? Evaluate(string? expr, PanelExprContext context)
    {
        ArgumentNullException.ThrowIfNull(context);
        if (Terms(expr) is not { } terms)
        {
            return null;
        }

        int min = 0, max = 0, constant = 0;
        var dice = new List<string>();
        foreach (var term in terms)
        {
            if (term.Sides is { } sides)
            {
                min += term.Count;
                max += term.Count * sides;
                dice.Add($"{term.Count}d{sides}");
                continue;
            }

            var value = term.Factor * Symbol(term.Symbol, context);
            min += value;
            max += value;
            constant += value;
        }

        var text = string.Join("+", dice);
        if (constant != 0 || dice.Count == 0)
        {
            text = dice.Count == 0 ? constant.ToString(CultureInfo.InvariantCulture)
                : constant > 0 ? $"{text}+{constant.ToString(CultureInfo.InvariantCulture)}"
                : $"{text}{constant.ToString(CultureInfo.InvariantCulture)}";
        }

        return new PanelExprValue(min, max, text);
    }

    private sealed record Term(int Factor, string? Symbol, int Count, int? Sides);

    private static List<Term>? Terms(string? expr)
    {
        if (string.IsNullOrWhiteSpace(expr))
        {
            return null;
        }

        var parts = expr.Replace(" ", string.Empty, StringComparison.Ordinal).Split('+');
        if (parts.Length > MaxTerms)
        {
            return null;
        }

        var result = new List<Term>();
        foreach (var part in parts)
        {
            if (DiceTerm().Match(part) is { Success: true } dice)
            {
                var count = int.Parse(dice.Groups[1].Value, CultureInfo.InvariantCulture);
                var sides = int.Parse(dice.Groups[2].Value, CultureInfo.InvariantCulture);
                if (count is < 1 or > 20 || !Dice.Contains(sides))
                {
                    return null;
                }

                result.Add(new Term(1, null, count, sides));
            }
            else if (int.TryParse(part, NumberStyles.None, CultureInfo.InvariantCulture, out var number) && number <= 999)
            {
                result.Add(new Term(number, null, 0, null));
            }
            else if (SymbolTerm().Match(part) is { Success: true } symbol && IsSymbol(symbol.Groups[2].Value))
            {
                var factor = symbol.Groups[1].Success ? int.Parse(symbol.Groups[1].Value, CultureInfo.InvariantCulture) : 1;
                if (factor is < 1 or > 99)
                {
                    return null;
                }

                result.Add(new Term(factor, symbol.Groups[2].Value, 0, null));
            }
            else
            {
                return null;
            }
        }

        return result;
    }

    private static bool IsSymbol(string symbol) => symbol switch
    {
        "prof" or "proficiencyBonus" or "classLevel" or "halfClassLevel" or "halfClassLevelUp" or "characterLevel" => true,
        _ when symbol.StartsWith("mod:max(", StringComparison.Ordinal) && symbol.EndsWith(')') =>
            symbol["mod:max(".Length..^1].Split(',') is { Length: >= 2 } abilities && abilities.All(Abilities.IsValid),
        _ when symbol.StartsWith("mod:", StringComparison.Ordinal) => Abilities.IsValid(symbol["mod:".Length..]),
        _ => false,
    };

    private static int Symbol(string? symbol, PanelExprContext context) => symbol switch
    {
        null => 1,
        "prof" or "proficiencyBonus" => context.ProficiencyBonus,
        "classLevel" => context.ClassLevel,
        "halfClassLevel" => context.ClassLevel / 2,
        "halfClassLevelUp" => (context.ClassLevel + 1) / 2,
        "characterLevel" => context.CharacterLevel,
        _ when symbol.StartsWith("mod:max(", StringComparison.Ordinal) =>
            symbol["mod:max(".Length..^1].Split(',').Max(context.Modifier),
        _ => context.Modifier(symbol["mod:".Length..]),
    };

    [GeneratedRegex(@"^(\d{1,2})d(\d{1,3})$")]
    private static partial Regex DiceTerm();

    [GeneratedRegex(@"^(?:(\d{1,2})\*)?([a-zA-Z][a-zA-Z:(),]*)$")]
    private static partial Regex SymbolTerm();
}
