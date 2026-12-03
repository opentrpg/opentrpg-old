using System.Diagnostics;
using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using Xunit.Abstractions;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateThirdPartyPackTests
{
    private static string SkillIndex(string name)
    {
        var trimmed = name.Trim();
        if (trimmed.StartsWith("Skill:", StringComparison.OrdinalIgnoreCase))
        {
            trimmed = trimmed["Skill:".Length..].Trim();
        }

        return string.Join('-', trimmed.ToLowerInvariant().Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));
    }

    private static string OriginUrl(Guid id) => $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/origin-choices";

    private static async Task<CharacterDetailDto> DetailAsync(SignedInUser actor, Guid id) => await actor.GetCharacterAsync(id);

    private static async Task GrantAsync(CampaignScenario s, Guid characterId)
    {
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { characterId } });
        Assert.True(granted.StatusCode == HttpStatusCode.OK, $"Grant level: {(int)granted.StatusCode} {await granted.Content.ReadAsStringAsync()}");
    }

    private static async Task<LevelUpPlanDto> PlanAsync(SignedInUser actor, Guid id, string? classIndex)
    {
        var query = classIndex is null ? string.Empty : $"?classIndex={classIndex}";
        return await GetAsync<LevelUpPlanDto>(actor.Client, $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up{query}");
    }

    private static async Task<T> GetAsync<T>(HttpClient client, string url)
    {
        var response = await client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, $"{url}: {(int)response.StatusCode} {await response.Content.ReadAsStringAsync()}");
        return (await response.Content.ReadFromJsonAsync<T>(JsonSerializerOptions.Web))!;
    }

    private static string? FindPack()
    {
        for (var directory = new DirectoryInfo(AppContext.BaseDirectory); directory is not null; directory = directory.Parent)
        {
            var candidate = Path.Combine(directory.FullName, "content-packs", $"{PackFile}.json");
            if (File.Exists(candidate))
            {
                return candidate;
            }
        }

        return null;
    }
}
