using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class ClassColorPackTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string ClassesUrl = "/api/v1/systems/dnd5e/catalog/classes";

    [Fact]
    public async Task A_class_carries_its_color_and_a_class_without_one_has_none()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Pack("colores-prueba", ("faro", "#7aaeef"), ("sombra", null));

        var response = await admin.PostAsync(PacksUrl, Json(pack));

        Assert.True(response.IsSuccessStatusCode, await response.Content.ReadAsStringAsync());
        var summaries = await GetAsync<List<ClassSummaryDto>>(admin, ClassesUrl);
        Assert.Equal("#7AAEEF", Assert.Single(summaries, c => c.Index == "colores-prueba-faro").Color);
        Assert.Null(Assert.Single(summaries, c => c.Index == "colores-prueba-sombra").Color);
        var detail = await GetAsync<ClassDetailDto>(admin, $"{ClassesUrl}/colores-prueba-faro");
        Assert.Equal("#7AAEEF", detail.Color);
    }

    [Fact]
    public async Task The_srd_classes_declare_their_colors()
    {
        var admin = await factory.CreateAdminClientAsync();

        var summaries = await GetAsync<List<ClassSummaryDto>>(admin, ClassesUrl);

        var srd = summaries.Where(c => c.Source == "srd").ToList();
        Assert.Equal(12, srd.Count);
        Assert.All(srd, c => Assert.Matches("^#[0-9A-F]{6}$", c.Color));
        Assert.Equal("#DB8E7A", Assert.Single(srd, c => c.Index == "barbarian").Color);
        Assert.Equal("#A4A4A4", Assert.Single(srd, c => c.Index == "rogue").Color);
    }

    [Fact]
    public async Task A_malformed_color_or_one_on_an_extension_is_reported_with_its_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Pack("colores-malos", ("faro", "blue"), ("sombra", "#12345"));
        pack["classes"]!.AsArray().Add(new JsonObject { ["extends"] = "fighter", ["color"] = "#000000" });

        var response = await admin.PostAsync(PacksUrl, Json(pack));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        var errors = document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
        Assert.Contains(errors, e => e.StartsWith("classes[0].color: Use a color written as #RRGGBB", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[1].color:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[2].color:", StringComparison.Ordinal));
    }

    private static JsonObject Pack(string id, params (string Name, string? Color)[] classes)
    {
        var list = new JsonArray();
        foreach (var (name, color) in classes)
        {
            var definition = CreationPack.Class(name, name, 8);
            definition["index"] = $"{id}-{name}";
            if (color is not null)
            {
                definition["color"] = color;
            }

            list.Add(definition);
        }

        return new JsonObject
        {
            ["formatVersion"] = 1,
            ["system"] = "dnd5e",
            ["id"] = id,
            ["name"] = id,
            ["version"] = "1.0.0",
            ["classes"] = list,
        };
    }

    private static StringContent Json(JsonObject pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<T> GetAsync<T>(HttpClient client, string url)
    {
        var response = await client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<T>(JsonSerializerOptions.Web))!;
    }
}
