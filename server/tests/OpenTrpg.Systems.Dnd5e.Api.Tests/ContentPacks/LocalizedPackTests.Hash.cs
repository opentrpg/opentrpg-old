using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class LocalizedPackTests
{
    [Fact]
    public void A_translation_does_not_change_the_element_hash()
    {
        var plain = LocalizedPack.Build();
        RemoveLocalized(plain);
        var before = PackElements.Of(Parse(plain));
        var after = PackElements.Of(Parse(LocalizedPack.Build()));

        Assert.Equal(before["classes"]["lumen-warden"].Hash, after["classes"]["lumen-warden"].Hash);
        Assert.Equal(before["subclasses"]["lumen-dawn"].Hash, after["subclasses"]["lumen-dawn"].Hash);
        Assert.Equal(before["creatures"]["lumen-moth"].Hash, after["creatures"]["lumen-moth"].Hash);
        Assert.Equal(before["optionalRules"]["lumen-inspiration"].Hash, after["optionalRules"]["lumen-inspiration"].Hash);
    }

    [Fact]
    public async Task Reimporting_with_a_new_translation_reports_no_changed_element()
    {
        var admin = await ImportedAsync();
        var pack = LocalizedPack.Build();
        pack["conditions"]![0]!["localized"]!["fr"] = new JsonObject { ["name"] = "Ébloui" };
        pack["version"] = "1.0.1";

        var response = await admin.PostAsync($"{PacksUrl}?dryRun=true", Json(pack));
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        var report = (await response.Content.ReadFromJsonAsync<ContentPackReportDto>())!;
        Assert.Empty(report.Changed);
        Assert.Empty(report.Added);
    }

    [Fact]
    public void The_walker_lists_every_text_in_every_language()
    {
        var texts = new PackTextWalker().Walk(Parse(LocalizedPack.Build()), string.Empty, "en").ToList();

        Assert.Contains(texts, t => t is { Path: "name", Language: "en", Value: "Lumen Sample" });
        Assert.Contains(texts, t => t is { Path: "localized.es.name", Language: "es", Value: "Muestra Lumen" });
        Assert.Contains(texts, t => t is { Path: "classes[0].localized.es.description[0]", Kind: TextFieldKind.Paragraphs });
        Assert.Contains(texts, t => t is { Path: "feats[0].trigger", Language: "en", MaxLength: 160 });
        Assert.Contains(texts, t => t is { Path: "rules[0].localized.es.tags[1]", Kind: TextFieldKind.Labels, Value: "aceite" });
        Assert.Contains(texts, t => t is { Path: "optionalRules[0].parameters[0].localized.es.name", Value: "Máximo" });
        Assert.Contains(texts, t => t is { Path: "races[0].localized.pt-BR.name", Language: "pt-BR" });
    }

    private static PackJson Parse(JsonNode pack) =>
        System.Text.Json.JsonSerializer.Deserialize<PackJson>(pack.ToJsonString(), Dnd5eCatalogSystem.JsonOptions)!;

    private static void RemoveLocalized(JsonNode? node)
    {
        if (node is JsonObject obj)
        {
            obj.Remove("localized");
            foreach (var (_, value) in obj.ToList())
            {
                RemoveLocalized(value);
            }
        }
        else if (node is JsonArray array)
        {
            foreach (var item in array)
            {
                RemoveLocalized(item);
            }
        }
    }
}
