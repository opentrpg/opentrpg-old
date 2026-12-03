using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Lore;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed partial class LoreEndpointsTests(ContentApiFactory factory) : IClassFixture<ContentApiFactory>
{
    [Fact]
    public async Task Slug_comes_from_the_title_and_gets_a_numeric_suffix_when_taken()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var first = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "La Ciudad de Phandalin");
        var second = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "la ciudad de phandalin!");
        var third = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "  La   Ciudad de Phandalin ");
        var accents = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Árbol del Ñandú");
        var symbols = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "???");

        Assert.Equal("la-ciudad-de-phandalin", first.Slug);
        Assert.Equal("la-ciudad-de-phandalin-2", second.Slug);
        Assert.Equal("la-ciudad-de-phandalin-3", third.Slug);
        Assert.Equal("arbol-del-nandu", accents.Slug);
        Assert.Equal("entrada", symbols.Slug);

        var other = await factory.CreateCampaignScenarioAsync();
        Assert.Equal("la-ciudad-de-phandalin", (await other.Dm.CreateLoreAsync(other.CampaignId, "La Ciudad de Phandalin")).Slug);
    }

    [Fact]
    public async Task Create_returns_the_entry_and_validates_the_body()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var url = $"{scenario.Url}/lore";

        var created = await scenario.Dm.Client.PostAsJsonAsync(url, new { title = "Mundo", category = "World", contentMarkdown = "# Hola", visibility = "DmOnly" });

        Assert.Equal(HttpStatusCode.Created, created.StatusCode);
        var entry = (await created.Content.ReadFromJsonAsync<LoreEntryDto>())!;
        Assert.Equal("World", entry.Category);
        Assert.Equal("DmOnly", entry.Visibility);
        Assert.Equal("# Hola", entry.ContentMarkdown);
        Assert.Equal(scenario.Dm.Id, entry.CreatedByUserId);
        Assert.Empty(entry.Attachments);
        Assert.Equal($"/api/v1/lore/{entry.Id}", created.Headers.Location?.OriginalString);

        foreach (var body in new object[]
                 {
                     new { title = "", category = "World", contentMarkdown = "", visibility = "Players" },
                     new { title = "T", category = "Dragon", contentMarkdown = "", visibility = "Players" },
                     new { title = "T", category = "World", contentMarkdown = "", visibility = "Everyone" },
                     new { title = new string('x', 201), category = "World", contentMarkdown = "", visibility = "Players" },
                     new { title = "T", category = "World", contentMarkdown = "", visibility = "Players", parentId = Guid.NewGuid() },
                     new { title = "T", category = "World", contentMarkdown = "", visibility = "Players", coverFileId = Guid.NewGuid() },
                 })
        {
            Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsJsonAsync(url, body)).StatusCode);
        }
    }

    [Fact]
    public async Task Players_only_see_player_entries_and_get_404_for_dm_only_ones()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var open = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Abierta");
        var secret = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Secreta", visibility: "DmOnly");

        var playerList = await scenario.Player.Client.GetFromJsonAsync<List<LoreSummaryDto>>($"{scenario.Url}/lore");
        var dmList = await scenario.Dm.Client.GetFromJsonAsync<List<LoreSummaryDto>>($"{scenario.Url}/lore");

        Assert.Equal([open.Id], playerList!.Select(e => e.Id));
        Assert.Equal(2, dmList!.Count);
        Assert.Equal(HttpStatusCode.OK, (await scenario.Player.Client.GetAsync($"/api/v1/lore/{open.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Player.Client.GetAsync($"/api/v1/lore/{secret.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await scenario.Dm.Client.GetAsync($"/api/v1/lore/{secret.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Player.Client.PatchAsJsonAsync($"/api/v1/lore/{secret.Id}", new { title = "x" })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Player.Client.DeleteAsync($"/api/v1/lore/{secret.Id}")).StatusCode);
    }

    [Fact]
    public async Task Search_does_not_leak_dm_only_content_to_players()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Pública", content: "nada especial");
        await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Oculta", visibility: "DmOnly", content: "el dragón duerme");

        var player = await scenario.Player.Client.GetFromJsonAsync<List<LoreSummaryDto>>($"{scenario.Url}/lore?search=DRAGÓN");
        var dm = await scenario.Dm.Client.GetFromJsonAsync<List<LoreSummaryDto>>($"{scenario.Url}/lore?search=DRAGÓN");

        Assert.Empty(player!);
        Assert.Equal(["Oculta"], dm!.Select(e => e.Title));
    }

    [Fact]
    public async Task Only_dms_manage_lore_and_outsiders_do_not_see_the_campaign()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var entry = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Entrada");
        var body = new { title = "Otra", category = "Note", contentMarkdown = "", visibility = "Players" };

        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.PostAsJsonAsync($"{scenario.Url}/lore", body)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.PatchAsJsonAsync($"/api/v1/lore/{entry.Id}", new { title = "x" })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.DeleteAsync($"/api/v1/lore/{entry.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.GetAsync($"{scenario.Url}/lore")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.GetAsync($"/api/v1/lore/{entry.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.PostAsJsonAsync($"{scenario.Url}/lore", body)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await scenario.Owner.Client.PatchAsJsonAsync($"/api/v1/lore/{entry.Id}", new { sortOrder = 3 })).StatusCode);
    }

    [Fact]
    public async Task Filters_by_category_search_and_parent()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var region = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Costa de las Brumas", category: "Region");
        var town = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Neverwinter", category: "Place", parentId: region.Id);
        await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Gundren", category: "Npc", parentId: town.Id, content: "Busca la mina");

        async Task<string[]> TitlesAsync(string query) =>
            (await scenario.Player.Client.GetFromJsonAsync<List<LoreSummaryDto>>($"{scenario.Url}/lore{query}"))!.Select(e => e.Title).ToArray();

        Assert.Equal(3, (await TitlesAsync(string.Empty)).Length);
        Assert.Equal(["Neverwinter"], await TitlesAsync("?category=Place"));
        Assert.Equal(["Gundren"], await TitlesAsync("?search=mina"));
        Assert.Equal(["Neverwinter"], await TitlesAsync($"?parentId={region.Id}"));
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Player.Client.GetAsync($"{scenario.Url}/lore?category=Dragon")).StatusCode);
    }
}
