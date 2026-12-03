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
    private static async Task<CharacterDetailDto> DraftAsync(CampaignScenario s, string name, string classIndex, int level, string? subclass)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, name);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex, subclassIndex = subclass, level } },
            baseAbilities = new { str = 12, dex = 14, con = 13, @int = 15, wis = 10, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(character.Id)).StatusCode);
        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static async Task ImportPackAsync(HttpClient admin)
    {
        var pack = await File.ReadAllTextAsync(Path.Combine(AppContext.BaseDirectory, "Fixtures", "content-pack-full-example.json"));
        var response = await admin.PostAsync("/api/v1/admin/content-packs", new StringContent(pack, Encoding.UTF8, "application/json"));
        Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
    }

    private static async Task<Dictionary<string, IReadOnlyList<object>>> LoadAsync(ApiFactory factory, Guid campaignId)
    {
        var rows = new Dictionary<string, IReadOnlyList<object>>();
        await factory.WithDbAsync(async db =>
        {
            foreach (var table in AllTables)
            {
                rows[table.Name] = await table.LoadAsync(db, campaignId);
            }
        });
        return rows;
    }

    private static async Task<Guid> CharacterIdAsync(ApiFactory factory, Guid campaignId, string name)
    {
        var id = Guid.Empty;
        await factory.WithDbAsync(async db => id = await db.Characters.Where(c => c.CampaignId == campaignId && c.Name == name).Select(c => c.Id).SingleAsync());
        return id;
    }

    private static async Task<int> CountCampaignsAsync(ApiFactory factory)
    {
        var count = 0;
        await factory.WithDbAsync(async db => count = await db.Campaigns.CountAsync());
        return count;
    }

    private static async Task<T> GetAsync<T>(HttpClient client, string? url)
    {
        var response = await client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, $"{url}: {(int)response.StatusCode} {await response.Content.ReadAsStringAsync()}");
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }
}
