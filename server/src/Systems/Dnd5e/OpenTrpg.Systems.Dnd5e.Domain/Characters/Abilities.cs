namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static class Abilities
{
    public const string Str = "str";
    public const string Dex = "dex";
    public const string Con = "con";
    public const string Int = "int";
    public const string Wis = "wis";
    public const string Cha = "cha";

    public static IReadOnlyList<string> All { get; } = [Str, Dex, Con, Int, Wis, Cha];

    public static bool IsValid(string ability) => All.Contains(ability, StringComparer.Ordinal);
}
