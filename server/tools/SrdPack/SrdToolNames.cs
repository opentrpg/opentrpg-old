using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static class SrdToolNames
{
    private static readonly Dictionary<string, string> Spanish = new(StringComparer.Ordinal)
    {
        ["alchemists-supplies"] = "Suministros de alquimista",
        ["brewers-supplies"] = "Suministros de cervecero",
        ["calligraphers-supplies"] = "Suministros de calígrafo",
        ["carpenters-tools"] = "Herramientas de carpintero",
        ["cartographers-tools"] = "Herramientas de cartógrafo",
        ["cobblers-tools"] = "Herramientas de zapatero",
        ["cooks-utensils"] = "Utensilios de cocinero",
        ["glassblowers-tools"] = "Herramientas de soplador de vidrio",
        ["jewelers-tools"] = "Herramientas de joyero",
        ["leatherworkers-tools"] = "Herramientas de peletero",
        ["masons-tools"] = "Herramientas de albañil",
        ["painters-supplies"] = "Suministros de pintor",
        ["potters-tools"] = "Herramientas de alfarero",
        ["smiths-tools"] = "Herramientas de herrero",
        ["tinkers-tools"] = "Herramientas de hojalatero",
        ["weavers-tools"] = "Herramientas de tejedor",
        ["woodcarvers-tools"] = "Herramientas de tallista",
        ["dice-set"] = "Juego de dados",
        ["playing-card-set"] = "Baraja de cartas",
        ["bagpipes"] = "Gaita",
        ["drum"] = "Tambor",
        ["dulcimer"] = "Dulcémele",
        ["flute"] = "Flauta",
        ["lute"] = "Laúd",
        ["lyre"] = "Lira",
        ["horn"] = "Cuerno",
        ["pan-flute"] = "Flauta de pan",
        ["shawm"] = "Chirimía",
        ["viol"] = "Viola",
        ["navigators-tools"] = "Herramientas de navegante",
        ["thieves-tools"] = "Herramientas de ladrón",
    };

    public static JsonObject Localized(string index) =>
        Spanish.TryGetValue(index, out var name)
            ? new JsonObject { ["es"] = new JsonObject { ["name"] = name } }
            : throw new InvalidOperationException($"Tool '{index}' has no Spanish name.");
}
