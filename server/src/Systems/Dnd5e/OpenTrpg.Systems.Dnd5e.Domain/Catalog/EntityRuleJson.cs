using System.Text.Json;
using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class EntityRuleJson
{
    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
        Converters = { new JsonStringEnumConverter(JsonNamingPolicy.CamelCase, allowIntegerValues: false) },
    };

    public static string ToJson(EntityRule rule) => JsonSerializer.Serialize(rule, Options);

    public static EntityRule? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            var rule = JsonSerializer.Deserialize<EntityRule>(json, Options);
            return rule is { Key.Length: > 0, Name.Length: > 0 } && (rule.Kind == EntityKind.Form || rule.Seats.Count > 0) ? rule : null;
        }
        catch (JsonException)
        {
            return null;
        }
    }
}
