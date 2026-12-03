using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

public static class ItemTexts
{
    public static JsonObject Resolve(JsonObject system, ItemTemplate template, ContentTexts? texts)
    {
        ArgumentNullException.ThrowIfNull(system);
        ArgumentNullException.ThrowIfNull(template);
        var t = (texts ?? ContentTexts.Originals).For(template.Source, template.LocalizedJson);
        if (system["effects"] is JsonArray effects && effects.All(e => e is JsonValue))
        {
            system["effects"] = new JsonArray([.. t.Labels("effects", [.. effects.Select(e => e!.GetValue<string>())]).Select(e => (JsonNode)JsonValue.Create(e))]);
        }

        foreach (var field in new[] { ItemModeSet.SwitchTextKey, "special" })
        {
            if (system[field] is JsonValue value && value.TryGetValue<string>(out var text))
            {
                system[field] = t.Text(field, text);
            }
        }

        foreach (var mode in (system[ItemModeSet.ModesKey] as JsonArray ?? []).OfType<JsonObject>())
        {
            if (mode["name"] is JsonValue name && name.TryGetValue<string>(out var original))
            {
                var resolved = Mode(texts, template.Source, mode["localized"] as JsonObject, original);
                mode["name"] = resolved.Name;
                mode["originalName"] = resolved.OriginalName;
            }

            mode.Remove("localized");
        }

        return system;
    }

    public static ResolvedName Mode(ContentTexts? texts, string? source, JsonObject? localized, string name) =>
        (texts ?? ContentTexts.Originals).Name(source, localized, name);
}
