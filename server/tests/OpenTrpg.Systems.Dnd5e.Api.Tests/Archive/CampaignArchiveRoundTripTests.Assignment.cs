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
    [Fact]
    public async Task The_owner_assigns_the_characters_and_their_secret_messages_follow()
    {
        var from = await SourceAsync();
        var owner = await target.CreateSignedInUserAsync("Dueña nueva");
        var player = await target.CreateSignedInUserAsync("Jugadora nueva");
        var dm = await target.CreateSignedInUserAsync("DM nuevo");
        var result = await owner.Client.ImportArchiveOkAsync(from.Archive, allowMissingPacks: true);
        await owner.AddMemberAsync(result.CampaignId, player, CampaignScenario.PlayerRole);
        await owner.AddMemberAsync(result.CampaignId, dm, CampaignScenario.DmRole);
        var fighterId = await CharacterIdAsync(target, result.CampaignId, "Guerrera");

        var roster = await GetAsync<List<CharacterSummaryDto>>(owner.Client, $"/api/v1/campaigns/{result.CampaignId}/characters");
        Assert.Equal("Player User", roster.Single(c => c.Id == fighterId).PreviousOwnerName);
        Assert.Null(roster.Single(c => c.Name == "Posadera").PreviousOwnerName);
        Assert.Empty(await GetAsync<JsonArray>(player.Client, $"/api/v1/campaigns/{result.CampaignId}/messages"));

        var url = $"{ItemTestHelpers.CharacterUrl(fighterId)}/owner";
        Assert.Equal(HttpStatusCode.Forbidden, (await player.Client.PutAsJsonAsync(url, new { ownerUserId = player.Id })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await owner.Client.PutAsJsonAsync(url, new { ownerUserId = dm.Id })).StatusCode);
        var assigned = await owner.Client.PutAsJsonAsync(url, new { ownerUserId = player.Id });
        Assert.True(assigned.StatusCode == HttpStatusCode.OK, await assigned.Content.ReadAsStringAsync());
        var detail = (await assigned.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal((player.Id, (string?)null), (detail.OwnerUserId, detail.PreviousOwnerName));
        await target.WithDbAsync(async db => Assert.False(await db.ChangeRequests.AnyAsync(r => r.CharacterId == fighterId && r.Status == ChangeRequestStatus.Pending)));

        var messages = await GetAsync<JsonArray>(player.Client, $"/api/v1/campaigns/{result.CampaignId}/messages");
        var message = Assert.Single(messages)!;
        Assert.Equal("Sabes dónde está la llave.", message["body"]!.GetValue<string>());
        Assert.Equal(owner.Id, Guid.Parse(message["senderUserId"]!.GetValue<string>()));

        var weaverId = await CharacterIdAsync(target, result.CampaignId, "Tejedora");
        Assert.Equal(HttpStatusCode.OK, (await dm.Client.PutAsJsonAsync($"{ItemTestHelpers.CharacterUrl(weaverId)}/owner", new { ownerUserId = player.Id })).StatusCode);
        roster = await GetAsync<List<CharacterSummaryDto>>(owner.Client, $"/api/v1/campaigns/{result.CampaignId}/characters");
        Assert.All(roster, c => Assert.Null(c.PreviousOwnerName));
    }

    [Fact]
    public async Task With_the_pack_installed_the_campaign_enables_it_and_nothing_is_flagged()
    {
        var from = await SourceAsync();
        var admin = await targetWithPack.CreateAdminClientAsync();
        await ImportPackAsync(admin);
        var user = await targetWithPack.CreateSignedInUserAsync();

        var preview = await user.Client.PreviewArchiveAsync(from.Archive);
        Assert.False(preview.MissingPacks);
        Assert.Equal("ok", preview.ContentPacks.Single(p => p.Id == PackId).Status);

        var result = await user.Client.ImportArchiveOkAsync(from.Archive);
        var packs = await GetAsync<JsonArray>(user.Client, $"/api/v1/campaigns/{result.CampaignId}/content-packs");
        Assert.Contains(packs, p => p!["id"]!.GetValue<string>() == PackId && p["enabled"]!.GetValue<bool>());
        var fighter = await GetAsync<CharacterDetailDto>(user.Client, ItemTestHelpers.CharacterUrl(await CharacterIdAsync(targetWithPack, result.CampaignId, "Guerrera")));
        Assert.Empty(fighter.InvalidChoices);
        var inventory = await user.GetInventoryAsync(fighter.Id);
        Assert.Contains(inventory.Items, i => i.TemplateName == PackItem && i.TemplateId is not null);

        Assert.Contains(result.Warnings, w => w.Contains("library", StringComparison.Ordinal));
        await targetWithPack.WithDbAsync(async db => Assert.False(await db.CampaignDocuments.AnyAsync(d => d.CampaignId == result.CampaignId)));
    }

    [Fact]
    public async Task A_system_without_contributor_imports_the_core_data_and_breaks_nothing()
    {
        var from = await SourceAsync();
        var user = await targetWithoutContributor.CreateSignedInUserAsync();

        var result = await user.Client.ImportArchiveOkAsync(from.Archive, allowMissingPacks: true);

        Assert.Contains(result.Warnings, w => w.Contains("game system", StringComparison.Ordinal));
        var rows = await LoadAsync(targetWithoutContributor, result.CampaignId);
        Assert.Equal(3, rows["characters"].Count);
        Assert.All(Dnd5eCampaignArchiveContributor.Tables, t => Assert.Empty(rows[t.Name]));

        var again = await user.Client.ExportArchiveAsync(result.CampaignId);
        Assert.DoesNotContain("system/dnd5e.json", ArchiveTestHelpers.ReadEntries(again).Keys);
    }

    [Fact]
    public async Task The_archive_of_the_source_carries_the_5e_part_and_names_the_packs_only()
    {
        var from = await SourceAsync();
        var entries = ArchiveTestHelpers.ReadEntries(from.Archive);

        Assert.Contains("system/dnd5e.json", entries.Keys);
        var system = ArchiveTestHelpers.ReadJsonEntry(from.Archive, "system/dnd5e.json")["tables"]!;
        Assert.Equal(3, system["sheets"]!.AsArray().Count);
        Assert.NotEmpty(system["classLevels"]!.AsArray());
        var manifest = ArchiveTestHelpers.ReadJsonEntry(from.Archive, "manifest.json");
        var pack = manifest["contentPacks"]!.AsArray().Single(p => p!["id"]!.GetValue<string>() == PackId)!;
        Assert.Equal((PackId, "3.0.0"), (pack["id"]!.GetValue<string>(), pack["version"]!.GetValue<string>()));

        var json = string.Concat(entries.Where(e => e.Key.EndsWith(".json", StringComparison.Ordinal)).Select(e => Encoding.UTF8.GetString(e.Value)));
        Assert.DoesNotContain("Texto de ejemplo.", json, StringComparison.Ordinal);
        Assert.DoesNotContain("@example.com", json, StringComparison.Ordinal);
    }
}
