namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

public static class FormulaLimits
{
    public const int MaxLength = 200;
    public const int MaxDepth = 4;
    public const int MaxTerms = 20;
    public const int MaxNumber = 999;
    public const int MaxDiceCount = 20;
    public const int MaxEvaluatedDiceCount = 40;

    public static IReadOnlyList<int> DiceSides { get; } = [4, 6, 8, 10, 12, 20, 100];

    public static IReadOnlyList<string> Functions { get; } = ["min", "max", "ceil"];

    public static string Prefix(FormulaScope scope) => scope switch
    {
        FormulaScope.Owner => "owner:",
        FormulaScope.Self => "self:",
        FormulaScope.Pilot => "pilot:",
        _ => string.Empty,
    };

    public static FormulaScope? ScopeOf(string word) => word switch
    {
        "owner" => FormulaScope.Owner,
        "self" => FormulaScope.Self,
        "pilot" => FormulaScope.Pilot,
        _ => null,
    };
}
