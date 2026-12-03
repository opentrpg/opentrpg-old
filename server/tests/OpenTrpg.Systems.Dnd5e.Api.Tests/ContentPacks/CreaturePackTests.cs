using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class CreaturePackTests(CreaturePackApiFactory factory) : IClassFixture<CreaturePackApiFactory>
{
    [Fact]
    public async Task Companion_only_creatures_are_listed_only_when_asked_and_found_by_index()
    {
        var s = await ScenarioAsync();

        var listed = await GetAsync<List<CreatureSummaryDto>>(s.Player.Client, $"{CreaturesUrl}?q=g");
        var companions = await GetAsync<List<CreatureSummaryDto>>(s.Player.Client, $"{CreaturesUrl}?companionOnly=true");
        var gearling = await GetAsync<CreatureDto>(s.Player.Client, $"{CreaturesUrl}/{Gearling}");

        Assert.DoesNotContain(listed, c => c.Index == Gearling);
        Assert.Equal([Gearling], companions.Select(c => c.Index));
        Assert.Equal(("Gearling", true, Id), (gearling.Name, gearling.CompanionOnly, gearling.Source));
    }

    [Fact]
    public async Task A_creature_the_base_catalog_has_resolves_to_it_and_one_it_lacks_stays_as_is()
    {
        var s = await ScenarioAsync();

        var all = await GetAsync<List<CreatureSummaryDto>>(s.Player.Client, CreaturesUrl);
        var homunculus = await GetAsync<CreatureDto>(s.Player.Client, $"{CreaturesUrl}/{Homunculus}");
        var cinderwing = await GetAsync<CreatureDto>(s.Player.Client, $"{CreaturesUrl}/{Cinderwing}");

        Assert.DoesNotContain(all, c => c.Index == Homunculus);
        Assert.Contains(all, c => c.Index == "homunculus");
        Assert.Contains(all, c => c.Index == Cinderwing);
        Assert.Contains(all, c => c.Index == Mossback);
        Assert.Equal((Homunculus, "homunculus", "Homunculus", "srd", 0.0), (homunculus.Index, homunculus.SameAs, homunculus.Name, homunculus.Source, homunculus.ChallengeRating));
        Assert.Equal((Cinderwing, null, "Cinderwing", Id), (cinderwing.Index, cinderwing.SameAs, cinderwing.Name, cinderwing.Source));
    }

    [Fact]
    public async Task The_closed_list_offers_companion_only_and_resolved_creatures_and_encounters_refuse_companion_only_ones()
    {
        var s = await ScenarioAsync();
        var hero = await FamiliarWizardAsync(s);

        Assert.Equal(
            [(Gearling, "Gearling"), (Homunculus, "Homunculus"), (Cinderwing, "Cinderwing")],
            hero.CompanionFeature!.Creatures.Options.Select(c => (c.Index, c.Name)));
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/companions";
        foreach (var index in new[] { Gearling, Homunculus })
        {
            var added = await s.Dm.Client.PostAsJsonAsync(url, new { beastIndex = index, name = index });
            Assert.True(added.StatusCode == HttpStatusCode.OK, await added.Content.ReadAsStringAsync());
        }

        var detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal([(Gearling, "Gearling"), (Homunculus, "Homunculus")], detail.Companions.Select(c => (c.BeastIndex, c.BeastName)));

        var encounter = $"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/encounter/combatants";
        var refused = await s.Dm.Client.PostAsJsonAsync(encounter, new { creatureIndex = Gearling });
        Assert.Equal(HttpStatusCode.BadRequest, refused.StatusCode);
        Assert.Contains("creatureIndex", await refused.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsJsonAsync(encounter, new { creatureIndex = Homunculus })).StatusCode);
    }

    [Theory]
    [InlineData("menagerie-wrong-homunculus", "creatures[0].sameAs")]
    [InlineData("Homunculus", "creatures[0].sameAs")]
    public async Task Same_as_names_a_base_index_without_the_pack_prefix(string sameAs, string path)
    {
        var admin = await factory.CreateAdminClientAsync();
        var creature = With(Creature("menagerie-wrong-imp", "Sample Imp", "fiend", 1), "sameAs", sameAs);
        var pack = new JsonObject { ["formatVersion"] = 1, ["id"] = "menagerie-wrong", ["name"] = "Wrong", ["version"] = "1.0.0", ["creatures"] = new JsonArray(creature) };

        var response = await admin.PostAsync(PacksUrl, Json(pack));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Contains(path, await response.Content.ReadAsStringAsync());
    }
}
