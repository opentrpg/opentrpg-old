using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json.Nodes;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Content;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Infrastructure.Archive;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Archive;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Archive;

public partial class CampaignArchiveRoundTripTests
{
    private sealed record SourceCampaign(Guid CampaignId, string Name, byte[] Archive, byte[] Portrait, byte[] Fog, int FighterHitPoints);

    private async Task<SourceCampaign> SourceAsync()
    {
        await SourceLock.WaitAsync();
        try
        {
            return _source ??= await BuildSourceAsync();
        }
        finally
        {
            SourceLock.Release();
        }
    }

    private async Task<SourceCampaign> BuildSourceAsync()
    {
        var admin = await source.CreateAdminClientAsync();
        await ImportPackAsync(admin);
        var s = await source.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(PackId);
        var rules = await s.Dm.Client.PutAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/rules", new { optionalRules = new[] { new { index = "ecos-ejemplo-inspiracion", enabled = true } } });
        Assert.Equal(HttpStatusCode.OK, rules.StatusCode);
        await s.Owner.InviteAsync(s.CampaignId, s.Outsider, CampaignScenario.PlayerRole);

        var fighter = await DraftAsync(s, "Guerrera", "fighter", 3, "champion");
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { fighter.Id } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
        var levelUp = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(fighter.Id)}/level-up", new
        {
            classIndex = "fighter",
            hitPointsRolled = 5,
            choices = new object[] { new { key = "asi", selected = new { feat = Feat } } },
        });
        Assert.True(levelUp.StatusCode == HttpStatusCode.OK, await levelUp.Content.ReadAsStringAsync());
        var weaver = await DraftAsync(s, "Tejedora", Weaver, 1, null);
        var npc = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/characters", new { name = "Posadera", ownerUserId = (Guid?)null });
        Assert.Equal(HttpStatusCode.Created, npc.StatusCode);

        var longsword = await s.Dm.SrdItemIdAsync("Longsword");
        var packItem = await s.Dm.SrdItemIdAsync(PackItem);
        var homebrew = await s.Dm.Client.PostAsJsonAsync(ItemTestHelpers.ItemsUrl(s.CampaignId), new { name = "Amuleto casero", category = "MagicItem" });
        Assert.Equal(HttpStatusCode.Created, homebrew.StatusCode);
        var homebrewId = (await homebrew.Content.ReadFromJsonAsync<JsonObject>())!["id"]!.GetValue<Guid>();
        await s.Dm.AddItemAsync(fighter.Id, new { templateId = longsword });
        await s.Dm.AddItemAsync(fighter.Id, new { templateId = packItem });
        await s.Dm.AddItemAsync(fighter.Id, new { templateId = homebrewId });

        var shop = (await (await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/shops", new { name = "Herrería" })).Content.ReadFromJsonAsync<JsonObject>())!;
        var shopId = shop["id"]!.GetValue<Guid>();
        var shopItem = (await (await s.Dm.Client.PostAsJsonAsync($"{ItemTestHelpers.ShopUrl(shopId)}/items", new { templateId = longsword, priceCp = 1500, stock = 3 })).Content.ReadFromJsonAsync<JsonObject>())!;
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PatchAsJsonAsync(ItemTestHelpers.ShopUrl(shopId), new { isOpen = true })).StatusCode);
        await s.Dm.GiveMoneyAsync(fighter.Id, 5000);
        var bought = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.ShopUrl(shopId)}/buy", new { characterId = fighter.Id, shopItemId = shopItem["id"]!.GetValue<Guid>() });
        Assert.True(bought.IsSuccessStatusCode, await bought.Content.ReadAsStringAsync());
        Assert.True((await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/stash/items", new { overrides = new { name = "Gema" }, quantity = 2 })).IsSuccessStatusCode);
        Assert.True((await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/stash/gold", new { deltaCp = 300 })).IsSuccessStatusCode);

        var cover = await s.Dm.UploadOkAsync(ContentTestHelpers.Png(200, 100), "LoreAttachment", s.CampaignId);
        var lore = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/lore", new { title = "El valle", category = "Place", contentMarkdown = "Texto", visibility = "Players", coverFileId = cover.Id });
        Assert.Equal(HttpStatusCode.Created, lore.StatusCode);
        var loreId = (await lore.Content.ReadFromJsonAsync<JsonObject>())!["id"]!.GetValue<Guid>();
        await s.Dm.CreateLoreAsync(s.CampaignId, "La posada", parentId: loreId);
        var pdf = await s.Dm.UploadOkAsync(ContentTestHelpers.Pdf(), "LoreAttachment", s.CampaignId);
        Assert.True((await s.Dm.Client.PostAsJsonAsync($"/api/v1/lore/{loreId}/attachments", new { fileId = pdf.Id, caption = "Mapa antiguo" })).IsSuccessStatusCode);

        var foggy = await s.Dm.CreateMapAsync(s.CampaignId, "Mapa con niebla");
        var other = await s.Dm.CreateMapAsync(s.CampaignId, "Mapa del sótano");
        var pin = await s.Dm.Client.PostAsJsonAsync($"/api/v1/maps/{foggy.Id}/pins", new { x = 0.5, y = 0.5, title = "Escalera", icon = "place", visibility = "Players", loreEntryId = loreId, linkedMapId = other.Id });
        Assert.Equal(HttpStatusCode.Created, pin.StatusCode);
        var fog = ContentTestHelpers.FogPng(64, 48);
        var fogBody = new ByteArrayContent(fog);
        fogBody.Headers.ContentType = new MediaTypeHeaderValue("image/png");
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PutAsync($"/api/v1/maps/{foggy.Id}/fog", fogBody)).StatusCode);

        var session = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/sessions", new { title = "Sesión 1", startsAt = DateTimeOffset.UtcNow.AddDays(7) });
        Assert.Equal(HttpStatusCode.Created, session.StatusCode);
        var sessionId = (await session.Content.ReadFromJsonAsync<JsonObject>())!["id"]!.GetValue<Guid>();
        Assert.True((await s.Player.Client.PutAsJsonAsync($"/api/v1/sessions/{sessionId}/rsvp", new { status = "Yes" })).IsSuccessStatusCode);
        Assert.True((await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/messages", new { characterIds = new[] { fighter.Id }, body = "Sabes dónde está la llave." })).IsSuccessStatusCode);
        var libraryFile = await admin.UploadOkAsync(ContentTestHelpers.Pdf(), "LibraryDocument", fileName: "bestiario.pdf");
        var document = (await (await admin.PostAsJsonAsync("/api/v1/library", new { title = "Bestiario de ejemplo", category = "Supplement", fileId = libraryFile.Id })).Content.ReadFromJsonAsync<JsonObject>())!;
        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.PutAsJsonAsync($"{s.Url}/library/{document["id"]!.GetValue<Guid>()}", new { note = "Para el DM" })).StatusCode);
        var portrait = ContentTestHelpers.Png(64, 64);
        var portraitFile = await s.Player.UploadOkAsync(portrait, "Portrait", s.CampaignId, fighter.Id);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.CharacterUrl(fighter.Id)}/portrait", new { fileId = portraitFile.Id })).StatusCode);

        var rest = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(fighter.Id)}/rest-requests", new { kind = "long" });
        Assert.True(rest.IsSuccessStatusCode, await rest.Content.ReadAsStringAsync());
        var restId = (await rest.Content.ReadFromJsonAsync<JsonObject>())!["id"]!.GetValue<Guid>();
        Assert.True((await s.Dm.Client.PostAsync($"/api/v1/rest-requests/{restId}/approve", null)).IsSuccessStatusCode);
        Assert.True((await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(weaver.Id)}/rest-requests", new { kind = "long" })).IsSuccessStatusCode);
        await source.WithDbAsync(async db =>
        {
            var resolved = ChangeRequest.Create(s.CampaignId, fighter.Id, s.Player.Id, ChangeRequestTypes.AdjustMoney, "{\"deltaCp\":10}", DateTimeOffset.UtcNow);
            resolved.Approve(s.Dm.Id, "Vale", DateTimeOffset.UtcNow);
            db.ChangeRequests.Add(resolved);
            db.ChangeRequests.Add(ChangeRequest.Create(s.CampaignId, weaver.Id, s.Player.Id, ChangeRequestTypes.AdjustMoney, "{\"deltaCp\":20}", DateTimeOffset.UtcNow));
            await db.SaveChangesAsync();
        });

        var hitPoints = (await s.Player.GetCharacterAsync(fighter.Id)).HitPointsCurrent;
        var archive = await s.Owner.Client.ExportArchiveAsync(s.CampaignId);
        var name = (await GetAsync<JsonObject>(s.Owner.Client, s.Url))["name"]!.GetValue<string>();
        return new SourceCampaign(s.CampaignId, name, archive, portrait, fog, hitPoints);
    }
}
