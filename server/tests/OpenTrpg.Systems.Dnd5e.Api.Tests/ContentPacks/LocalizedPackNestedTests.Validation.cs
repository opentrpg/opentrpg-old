using System.Net;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class LocalizedPackNestedTests
{
    public static TheoryData<string, string, string, string> Invalid => new()
    {
        { "classes[0].resources[0]", "max", "3", "classes[0].resources[0].localized.es.max: Unknown property" },
        { "classes[0].resources[0]", "name", Long(101), "classes[0].resources[0].localized.es.name: Cannot exceed 100" },
        { "races[0].traits[0].counters[0]", "name", Long(101), "races[0].traits[0].counters[0].localized.es.name: Cannot exceed 100" },
        { "races[0].traits[0].counters[0].thresholds[0]", "label", Long(61), "races[0].traits[0].counters[0].thresholds[0].localized.es.label: Cannot exceed 60" },
        { "races[0].traits[0].counterActions[0]", "counter", "\"x\"", "races[0].traits[0].counterActions[0].localized.es.counter: Unknown property" },
        { "races[0].traits[0].counterActions[0]", "name", Long(101), "races[0].traits[0].counterActions[0].localized.es.name: Cannot exceed 100" },
        { "classes[0].features[0].entity", "kind", "\"vehicle\"", "classes[0].features[0].entity.localized.es.kind: Unknown property" },
        { "classes[0].features[0].entity", "name", Long(101), "classes[0].features[0].entity.localized.es.name: Cannot exceed 100" },
        { "classes[0].features[1].companion.growth.archetypes[0]", "featuresByLevel", "{\"1\":\"" + new string('a', 2001) + "\"}", "classes[0].features[1].companion.growth.archetypes[0].localized.es.featuresByLevel.1: Cannot exceed 2000" },
        { "classes[0].features[1].companion.growth.archetypes[0]", "featuresByLevel", "{\"9\":\"Nueve.\"}", "classes[0].features[1].companion.growth.archetypes[0].localized.es.featuresByLevel.9: Not a key" },
        { "classes[0].panel[0]", "labels", "{\"zz\":\"Z\"}", "classes[0].panel[0].localized.es.labels.zz: Not a key" },
        { "classes[0].panel[1]", "label", Long(101), "classes[0].panel[1].localized.es.label: Cannot exceed 100" },
        { "classes[0].panel[1]", "cost", "{}", "classes[0].panel[1].localized.es.cost: Unknown property" },
        { "creatures[0].actions[0]", "attackBonus", "3", "creatures[0].actions[0].localized.es.attackBonus: Unknown property" },
        { "creatures[0].actions[0]", "name", Long(201), "creatures[0].actions[0].localized.es.name: Cannot exceed 200" },
        { "items[0].modes[0]", "name", Long(201), "items[0].modes[0].localized.es.name: Cannot exceed 200" },
        { "items[0].modes[0]", "weapon", "{}", "items[0].modes[0].localized.es.weapon: Unknown property" },
        { "classes[0].startingEquipment.choices[0].options[0]", "items", "[]", "classes[0].startingEquipment.choices[0].options[0].localized.es.items: Unknown property" },
        { "classes[0].startingEquipment.choices[0].options[0]", "label", Long(201), "classes[0].startingEquipment.choices[0].options[0].localized.es.label: Cannot exceed 200" },
        { "backgrounds[0].personality.traits[0]", "text", Long(501), "backgrounds[0].personality.traits[0].localized.es.text: Cannot exceed 500" },
        { "backgrounds[0].optionalTables[0]", "entries", "[]", "backgrounds[0].optionalTables[0].localized.es.entries: Unknown property" },
    };

    [Theory]
    [MemberData(nameof(Invalid))]
    public async Task A_nested_translation_takes_only_its_own_text_fields_within_their_limits(string target, string field, string value, string error)
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = LocalizedNestedPack.Build();
        var texts = Node(pack, target)["localized"]!["es"]!.AsObject();
        texts[field] = JsonNode.Parse(value);

        Assert.Contains(await ImportErrorsAsync(admin, pack), e => e.StartsWith(error, StringComparison.Ordinal));
    }

    private static string Long(int length) => $"\"{new string('a', length)}\"";

    private static JsonNode Node(JsonNode root, string path)
    {
        var node = root;
        foreach (var part in path.Split('.'))
        {
            var bracket = part.IndexOf('[', StringComparison.Ordinal);
            node = bracket < 0 ? node[part]! : node[part[..bracket]]![int.Parse(part[(bracket + 1)..^1], System.Globalization.CultureInfo.InvariantCulture)]!;
        }

        return node;
    }

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonNode pack)
    {
        var json = pack.ToJsonString().Replace("\"nidus-", "\"nidus-errores-", StringComparison.Ordinal)
            .Replace("\"id\":\"nidus\"", "\"id\":\"nidus-errores\"", StringComparison.Ordinal);
        var response = await admin.PostAsync($"{PacksUrl}?dryRun=true", new StringContent(json, System.Text.Encoding.UTF8, "application/json"));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }
}
