using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateCorePackTests
{
    private static JsonObject ReadPack(string path) =>
        JsonNode.Parse(File.ReadAllText(path), documentOptions: new JsonDocumentOptions { CommentHandling = JsonCommentHandling.Skip, AllowTrailingCommas = true })!.AsObject();

    private static IEnumerable<JsonObject> Objects(JsonNode? node) => node is JsonArray array ? array.OfType<JsonObject>() : [];

    private static string? Str(JsonNode? node, string key) =>
        node is JsonObject obj && obj[key] is JsonValue value && value.TryGetValue<string>(out var text) ? text : null;

    private static int Int(JsonNode? node, string key, int fallback = 0) =>
        node is JsonObject obj && obj[key] is JsonValue value && value.TryGetValue<int>(out var number) ? number : fallback;

    private static bool Flag(JsonNode? node, string key) =>
        node is JsonObject obj && obj[key] is JsonValue value && value.TryGetValue<bool>(out var flag) && flag;

    private static List<string> Strings(JsonNode? node) =>
        node is JsonArray array ? array.OfType<JsonValue>().Select(v => v.TryGetValue<string>(out var s) ? s : null).OfType<string>().ToList() : [];

    private static string Index(JsonNode? entry) =>
        entry is JsonValue value && value.TryGetValue<string>(out var text) ? text : Str(entry, "index") ?? string.Empty;

    private IEnumerable<JsonObject> Races => Objects(_pack["races"]);

    private IEnumerable<JsonObject> OptionSets => Objects(_pack["optionSets"]);

    private IEnumerable<(string ClassIndex, JsonObject Subclass)> PackSubclasses() =>
        Objects(_pack["classes"]).SelectMany(c => Objects(c["subclasses"]).Select(s => (Str(c, "extends") ?? Str(c, "index") ?? string.Empty, s)));

    private IEnumerable<(string ClassIndex, JsonObject Subclass)> SrdSubclasses() =>
        PackSubclasses().Where(x => SrdSubclassLevels.ContainsKey(x.ClassIndex));

    private IEnumerable<JsonObject> ClassChoices(string classIndex, int level) =>
        Objects(_pack["classes"]).Where(c => (Str(c, "extends") ?? Str(c, "index")) == classIndex)
            .SelectMany(c => Objects(c["levelChoices"])).Where(c => Int(c, "level") == level);

    private IEnumerable<JsonObject> Feats() =>
        Objects(_pack["feats"]).Concat(SetOptions("feats"));

    private IEnumerable<JsonObject> SetOptions(string? setId) =>
        OptionSets.Where(s => Str(s, "setId") == setId).SelectMany(s => Objects(s["options"]));

    private JsonObject? PackOption(string index) =>
        OptionSets.SelectMany(s => Objects(s["options"])).FirstOrDefault(o => Str(o, "index") == index);

    private static IEnumerable<(int Level, JsonObject Feature)> Features(JsonObject subclass) =>
        Objects(subclass["levels"]).SelectMany(l => Objects(l["features"]).Select(f => (Int(l, "level"), f)))
            .Concat(Objects(subclass["features"]).Select(f => (Int(f, "level"), f)));

    private static IEnumerable<(int Level, string Index)> GrantedSpells(JsonObject subclass) =>
        Objects(subclass["levels"]).SelectMany(l => (l["grants"]?["spells"] as JsonArray ?? []).Concat(l["grants"]?["cantrips"] as JsonArray ?? [])
            .Select(spell => (Int(l, "level"), Index(spell))));

    private static int? TableAt(JsonNode? table, int level)
    {
        if (table is not JsonObject entries)
        {
            return null;
        }

        var reached = entries.Where(e => int.TryParse(e.Key, out var key) && key <= level).OrderBy(e => int.Parse(e.Key)).LastOrDefault();
        return reached.Value is JsonValue value && value.TryGetValue<int>(out var number) ? number : null;
    }

    private static (bool Present, int? Max) ResourceAt(JsonNode? max, int level) => max switch
    {
        JsonValue value when value.TryGetValue<int>(out var number) => (true, number),
        JsonObject table when table["byLevel"] is { } byLevel => TableAt(byLevel, level) is { } entry
            ? (true, table["formula"] is null ? entry : null)
            : (false, null),
        _ => (true, null),
    };
}
