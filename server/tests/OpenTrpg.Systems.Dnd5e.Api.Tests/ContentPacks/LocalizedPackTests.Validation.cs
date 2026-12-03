using System.Net;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class LocalizedPackTests
{
    public static TheoryData<string, string, string, string> Invalid => new()
    {
        { "classes", "name", new string('a', 201), "classes[0].localized.es.name: Cannot exceed 200" },
        { "races", "name", "First line\nSecond line", "races[0].localized.es.name:" },
        { "feats", "trigger", new string('a', 161), "feats[0].localized.es.trigger: Cannot exceed 160" },
        { "spells", "description", "[\"" + new string('a', 10_001) + "\"]", "spells[0].localized.es.description[0]: Cannot exceed 10000" },
        { "rules", "tags", "[\"luz\"]", "rules[0].localized.es.tags: Must have 2 entries" },
        { "conditions", "hitDie", "10", "conditions[0].localized.es.hitDie" },
    };

    [Theory]
    [MemberData(nameof(Invalid))]
    public async Task A_translation_follows_the_rules_of_its_field_in_each_language(string section, string field, string value, string error)
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = LocalizedPack.Build();
        var texts = pack[section]![0]!["localized"]!["es"]!.AsObject();
        texts[field] = value.StartsWith('[') || field == "hitDie" ? JsonNode.Parse(value) : JsonValue.Create(value);

        Assert.Contains(await ImportErrorsAsync(admin, pack), e => e.StartsWith(error, StringComparison.Ordinal));
    }

    [Fact]
    public async Task Language_codes_the_pack_language_and_the_language_count_are_checked()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = LocalizedPack.Build();
        var condition = pack["conditions"]![0]!;
        condition["localized"]!["español"] = new JsonObject { ["name"] = "Deslumbrado" };
        condition["localized"]!["en"] = new JsonObject { ["name"] = "Dazzled" };
        pack["language"] = "english";
        var errors = await ImportErrorsAsync(admin, pack);
        Assert.Contains(errors, e => e.StartsWith("language:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("conditions[0].localized.español:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("conditions[0].localized.en: The pack is written in this language", StringComparison.Ordinal));

        pack = LocalizedPack.Build();
        var many = new JsonObject();
        foreach (var code in new[] { "es", "fr", "de", "it", "pt", "ca", "gl", "eu", "nl", "pl", "sv" })
        {
            many[code] = new JsonObject { ["name"] = $"Nombre {code}" };
        }

        pack["conditions"]![0]!["localized"] = many;
        Assert.Contains(await ImportErrorsAsync(admin, pack), e => e.StartsWith("conditions[0].localized: At most 10", StringComparison.Ordinal));
    }

    [Fact]
    public async Task An_extension_cannot_translate_the_element_it_extends()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = LocalizedPack.Build();
        pack["classes"]!.AsArray().Add(new JsonObject
        {
            ["extends"] = "fighter",
            ["localized"] = new JsonObject { ["es"] = new JsonObject { ["name"] = "Luchador" } },
        });

        Assert.Contains(await ImportErrorsAsync(admin, pack), e => e.StartsWith("classes[1].localized:", StringComparison.Ordinal));
    }

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonNode pack)
    {
        var json = pack.ToJsonString().Replace("\"lumen-", "\"lumen-errores-", StringComparison.Ordinal)
            .Replace("\"id\":\"lumen\"", "\"id\":\"lumen-errores\"", StringComparison.Ordinal);
        var response = await admin.PostAsync($"{PacksUrl}?dryRun=true", new StringContent(json, System.Text.Encoding.UTF8, "application/json"));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }
}
