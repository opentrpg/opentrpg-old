using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Schema;
using System.Text.Json.Serialization.Metadata;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

public static partial class StandalonePackSchema
{
    private static readonly JsonSerializerOptions Indented = new()
    {
        WriteIndented = true,
        Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping,
    };

    public static string Generate()
    {
        var options = new JsonSerializerOptions(Dnd5eCatalogSystem.JsonOptions);
        options.MakeReadOnly(populateMissingResolver: true);
        var definitions = new SortedDictionary<string, JsonNode>(StringComparer.Ordinal);
        var occurrences = new List<Occurrence>();
        var exporter = new JsonSchemaExporterOptions
        {
            TransformSchemaNode = (context, node) =>
            {
                if (context.PropertyInfo?.CustomConverter is { } converter
                    && converter.GetType().IsGenericType
                    && converter.GetType().GetGenericTypeDefinition() == typeof(SingleOrListConverter<>))
                {
                    return SingleOrList(converter.GetType().GetGenericArguments()[0]);
                }

                if (context.PropertyInfo is { Name: "when" } when && when.DeclaringType == typeof(PackTriggerJson))
                {
                    definitions.TryAdd(ConditionKey, Domain.Catalog.ConditionText.Schema());
                    return new JsonObject { ["$ref"] = $"{DefsPrefix}{ConditionKey}" };
                }

                if (context.PropertyInfo is { Name: "condition" } property
                    && (property.DeclaringType == typeof(PackChoiceModifierJson) || property.DeclaringType == typeof(PackPanelStateModifierJson)
                        || property.DeclaringType == typeof(PackNaturalWeaponJson)))
                {
                    definitions.TryAdd(ConditionKey, Domain.Catalog.ConditionText.Schema());
                    return new JsonObject { ["anyOf"] = new JsonArray(new JsonObject { ["$ref"] = $"{DefsPrefix}{ConditionKey}" }, new JsonObject { ["type"] = "null" }) };
                }

                return Shared(context.TypeInfo, node, definitions, occurrences, $"#/{string.Join('/', context.Path.ToArray())}");
            },
        };
        var body = options.GetJsonSchemaAsNode(typeof(PackJson), exporter).AsObject();
        var schema = new JsonObject
        {
            ["$schema"] = "https://json-schema.org/draft/2020-12/schema",
            ["title"] = "OpenTRPG D&D 5e content pack",
            ["type"] = "object",
            ["required"] = new JsonArray("formatVersion", "id", "name", "version"),
        };
        foreach (var (key, value) in body.ToList())
        {
            if (key != "type")
            {
                body.Remove(key);
                schema[key] = value;
            }
        }

        schema["properties"]!["formatVersion"] = new JsonObject { ["const"] = ContentPackValidator.CurrentFormatVersion };
        TranslationVariant(schema);
        foreach (var (name, node) in Canonical(occurrences))
        {
            definitions.TryAdd(name, node);
        }

        var defs = new JsonObject();
        foreach (var (name, node) in definitions)
        {
            defs[name] = node;
        }

        schema["$defs"] = defs;
        Relink(schema, occurrences.ToDictionary(o => o.Path, o => $"{DefsPrefix}{o.Key}", StringComparer.Ordinal));
        return schema.ToJsonString(Indented) + "\n";
    }

    private const string ConditionKey = "Condition";

    private static JsonNode SingleOrList(Type item) => new JsonObject
    {
        ["anyOf"] = new JsonArray(Ref(item), new JsonObject { ["type"] = "array", ["items"] = Ref(item) }, new JsonObject { ["type"] = "null" }),
    };

    private static JsonObject Ref(Type type) => new() { ["$ref"] = $"{DefsPrefix}{Key(type.Name)}" };

    private static string Key(string name) => name.EndsWith("Json", StringComparison.Ordinal) ? name[4..^4] : name[4..];

    private static JsonObject Text() => new() { ["type"] = "string" };

    private static JsonNode Speed() => new JsonObject
    {
        ["anyOf"] = new JsonArray(
            new JsonObject { ["type"] = "integer" },
            new JsonObject
            {
                ["type"] = "object",
                ["properties"] = new JsonObject
                {
                    ["value"] = new JsonObject { ["type"] = "integer" },
                    ["tags"] = new JsonObject { ["type"] = "array", ["items"] = Text() },
                },
                ["additionalProperties"] = false,
            },
            new JsonObject { ["type"] = "null" }),
    };

    private static JsonNode Reference(JsonObject fields) => new JsonObject
    {
        ["anyOf"] = new JsonArray(Text(), new JsonObject { ["type"] = "object", ["properties"] = fields, ["additionalProperties"] = false }),
    };

    private static JsonNode Shared(JsonTypeInfo type, JsonNode node, SortedDictionary<string, JsonNode> definitions, List<Occurrence> occurrences, string path)
    {
        if (type.Kind == JsonTypeInfoKind.Enumerable && node is JsonObject list && list["items"] is null
            && (type.ElementType == typeof(PackTraitJson) || type.ElementType == typeof(PackOptionRefJson)))
        {
            Shared(type.Options.GetTypeInfo(type.ElementType), JsonValue.Create(true), definitions, occurrences, path);
            list["items"] = Ref(type.ElementType);
            return list;
        }

        if (type.Kind == JsonTypeInfoKind.Dictionary && node is JsonObject map && type.ElementType == typeof(PackSpeedJson))
        {
            definitions.TryAdd(Key(nameof(PackSpeedJson)), Speed());
            map["additionalProperties"] = Ref(typeof(PackSpeedJson));
            return map;
        }

        if (type.Type == typeof(PackTraitJson))
        {
            definitions.TryAdd(Key(type.Type.Name), Reference(new JsonObject
            {
                ["index"] = Text(),
                ["name"] = Text(),
                ["localized"] = new JsonObject { ["type"] = "object", ["additionalProperties"] = Ref(typeof(PackNamedTextsJson)) },
                ["description"] = new JsonObject { ["type"] = "array", ["items"] = Text() },
                ["resource"] = Ref(typeof(PackResourceJson)),
                ["triggers"] = new JsonObject { ["type"] = "array", ["items"] = Ref(typeof(PackTriggerJson)) },
                ["counters"] = new JsonObject { ["type"] = "array", ["items"] = Ref(typeof(PackCounterJson)) },
                ["counterSources"] = new JsonObject { ["type"] = "array", ["items"] = Ref(typeof(PackCounterSourceRefJson)) },
                ["counterActions"] = new JsonObject { ["type"] = "array", ["items"] = Ref(typeof(PackCounterActionJson)) },
                ["provenance"] = Ref(typeof(PackProvenanceJson)),
            }));
            return Ref(type.Type);
        }

        if (type.Type == typeof(PackOptionRefJson))
        {
            definitions.TryAdd(Key(type.Type.Name), Reference(new JsonObject { ["index"] = Text(), ["name"] = Text() }));
            return Ref(type.Type);
        }

        var name = type.Type.Name;
        if (type.Kind != JsonTypeInfoKind.Object || type.Type == typeof(PackJson) || !name.StartsWith("Pack", StringComparison.Ordinal)
            || node is not JsonObject obj || obj.ContainsKey("$ref"))
        {
            return node;
        }

        occurrences.Add(new Occurrence(Key(name), path, node.DeepClone()));
        return Ref(type.Type);
    }
}
