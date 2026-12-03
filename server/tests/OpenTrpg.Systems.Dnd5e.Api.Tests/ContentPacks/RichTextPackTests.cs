using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class RichTextPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class RichTextPackTests(RichTextPackApiFactory factory) : IClassFixture<RichTextPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    public const string BasePack = """
        { "formatVersion": 1, "id": "rt-base", "name": "Rich text base", "version": "1",
          "spells": [ { "index": "rt-base-ember", "name": "Ember Mote", "level": 0, "school": "evocation", "castingTime": "1 action",
            "range": "30 feet", "duration": "Instantaneous", "classes": ["wizard"], "description": ["A tiny ember."] } ],
          "feats": [ { "index": "rt-base-steady", "name": "Steady Grip", "description": ["Your grip holds."] } ] }
        """;

    public const string OtherPack = """
        { "formatVersion": 1, "id": "rt-other", "name": "Rich text other", "version": "1",
          "spells": [ { "index": "rt-other-mist", "name": "Grey Mist", "level": 0, "school": "conjuration", "castingTime": "1 action",
            "range": "30 feet", "duration": "1 minute", "classes": ["wizard"], "description": ["A grey mist."] } ] }
        """;

    private const string MainPack = """
        { "formatVersion": 1, "id": "rt-main", "name": "Rich text main", "version": "1", "requires": ["rt-base"],
          "spells": [
            { "index": "rt-main-glow", "name": "Lantern Glow", "level": 1, "school": "evocation", "castingTime": "1 action",
              "range": "30 feet", "duration": "1 minute", "classes": ["wizard"], "description": [
                "A **soft** light with *gentle* and _quiet_ edges.\nA second line.",
                "**Glow Table**",
                "| Roll | Color |",
                "| --- | --- |",
                "| 1 | Amber |",
                "| 2 | Teal |",
                "- First step",
                "* Second step",
                "1. One\n2. Two\n   - Nested",
                "| A | B |\n|:-:|--|\n| x | [[spell:rt-base-ember]] |\n| y | [[spell:rt-base-ember|Ember]] |",
                "See [[spell:rt-main-spark]], [[condition:blinded]], [[spell:rt-base-ember]] and [[feat:rt-base-steady|Steady Hands]]."
              ] },
            { "index": "rt-main-spark", "name": "Spark Mote", "level": 0, "school": "evocation", "castingTime": "1 action",
              "range": "30 feet", "duration": "Instantaneous", "classes": ["wizard"], "description": ["Read [[feat:rt-main-keen]]."] }
          ],
          "feats": [ { "index": "rt-main-keen", "name": "Keen Lantern", "prerequisitesText": "Wisdom 13", "trigger": "When a lantern is lit",
            "description": ["You can read by [[spell:rt-main-glow]]."] } ] }
        """;

    private async Task<HttpClient> ImportedAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            var installed = (await admin.GetFromJsonAsync<List<JsonElement>>(PacksUrl))!
                .Select(p => p.GetProperty("id").GetString())
                .ToHashSet();
            foreach (var (id, pack) in new[] { ("rt-base", BasePack), ("rt-other", OtherPack), ("rt-main", MainPack), ("rt-loc", TranslatedPack) })
            {
                if (!installed.Contains(id))
                {
                    var response = await admin.PostAsync(PacksUrl, Json(pack));
                    Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
                }
            }
        }
        finally
        {
            ImportLock.Release();
        }

        return admin;
    }

    private async Task<List<string>> ErrorsAsync(string pack)
    {
        var admin = await ImportedAsync();
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static StringContent Json(string pack) => new(pack, Encoding.UTF8, "application/json");
}
