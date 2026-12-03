using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static class SrdRaceNames
{
    private static readonly Dictionary<string, string> Spanish = new(StringComparer.Ordinal)
    {
        ["dwarf"] = "Enano",
        ["elf"] = "Elfo",
        ["halfling"] = "Mediano",
        ["human"] = "Humano",
        ["dragonborn"] = "Dracónido",
        ["gnome"] = "Gnomo",
        ["half-elf"] = "Semielfo",
        ["half-orc"] = "Semiorco",
        ["tiefling"] = "Tiefling",
        ["hill-dwarf"] = "Enano de las colinas",
        ["high-elf"] = "Alto elfo",
        ["lightfoot-halfling"] = "Mediano piesligeros",
        ["rock-gnome"] = "Gnomo de las rocas",
    };

    public static JsonObject Localized(string index) =>
        Spanish.TryGetValue(index, out var name)
            ? new JsonObject { ["es"] = new JsonObject { ["name"] = name } }
            : throw new InvalidOperationException($"Race or subrace '{index}' has no Spanish name.");
}
