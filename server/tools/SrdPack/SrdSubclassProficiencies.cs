namespace OpenTrpg.Tools.SrdPack;

internal static class SrdSubclassProficiencies
{
    private static readonly Dictionary<string, string[]> Armor = new(StringComparer.Ordinal)
    {
        ["life"] = ["heavy-armor"],
    };

    public static IReadOnlyList<string> ArmorOf(string subclass) => Armor.GetValueOrDefault(subclass) ?? [];
}
