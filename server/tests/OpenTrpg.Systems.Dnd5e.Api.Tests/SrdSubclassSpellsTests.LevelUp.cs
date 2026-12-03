using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public sealed partial class SrdSubclassSpellsTests
{
    private const string Land = "circle-of-the-land-arctic";

    private static async Task LevelUpAsync(CampaignScenario s, Guid id, string subclass)
    {
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { id } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up";
        var plan = (await s.Player.Client.GetFromJsonAsync<LevelUpPlanDto>(url))!;
        var answers = new List<object>();
        foreach (var choice in plan.Choices.Where(c => c.Required > 0 && (c.SubclassIndex is null || c.SubclassIndex == subclass)))
        {
            if (choice.Kind == "AsiOrFeat")
            {
                answers.Add(new { key = choice.Key, selected = new { asi = new Dictionary<string, int> { ["con"] = 2 } } });
                continue;
            }

            var picks = choice.Kind == "Subclass" ? [subclass]
                : choice.Options.Any(o => o.Index == Land) ? [Land]
                : choice.Options.Where(o => o.Eligible).Take(choice.Required).Select(o => o.Index).ToList();
            answers.Add(new { key = choice.Key, selected = picks });
        }

        var applied = await s.Player.Client.PostAsJsonAsync(url, new { hitPointsRolled = 5, choices = answers });
        Assert.True(applied.StatusCode == HttpStatusCode.OK, await applied.Content.ReadAsStringAsync());
    }
}
