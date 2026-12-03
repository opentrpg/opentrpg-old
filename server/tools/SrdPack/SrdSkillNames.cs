using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static class SrdSkillNames
{
    private static readonly Dictionary<string, string> Spanish = new(StringComparer.Ordinal)
    {
        ["acrobatics"] = "Acrobacias",
        ["animal-handling"] = "Trato con animales",
        ["arcana"] = "Arcanos",
        ["athletics"] = "Atletismo",
        ["deception"] = "Engaño",
        ["history"] = "Historia",
        ["insight"] = "Perspicacia",
        ["intimidation"] = "Intimidación",
        ["investigation"] = "Investigación",
        ["medicine"] = "Medicina",
        ["nature"] = "Naturaleza",
        ["perception"] = "Percepción",
        ["performance"] = "Interpretación",
        ["persuasion"] = "Persuasión",
        ["religion"] = "Religión",
        ["sleight-of-hand"] = "Juego de manos",
        ["stealth"] = "Sigilo",
        ["survival"] = "Supervivencia",
    };

    public static JsonObject Localized(string index) =>
        Spanish.TryGetValue(index, out var name)
            ? new JsonObject { ["es"] = new JsonObject { ["name"] = name } }
            : throw new InvalidOperationException($"Skill '{index}' has no Spanish name.");
}
