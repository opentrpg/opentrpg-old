using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Content;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Party;

[Collection(CatalogCollection.Name)]
public partial class EncounterEndpointsTests(CatalogApiFactory factory)
{
    [Fact]
    public async Task Only_dms_see_and_change_the_fight()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        foreach (var actor in new[] { s.Player, s.Outsider })
        {
            var expected = actor == s.Player ? HttpStatusCode.Forbidden : HttpStatusCode.NotFound;
            Assert.Equal(expected, (await actor.Client.GetAsync(Url(s.CampaignId))).StatusCode);
            Assert.Equal(expected, (await actor.Client.PostAsJsonAsync($"{Url(s.CampaignId)}/combatants", new { creatureIndex = "wolf" })).StatusCode);
        }
    }

    [Fact]
    public async Task Without_a_fight_the_encounter_is_empty_at_round_one()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var encounter = await GetAsync(s.Dm, s.CampaignId);

        Assert.Equal(1, encounter.Round);
        Assert.Null(encounter.ActiveCombatantId);
        Assert.Empty(encounter.Combatants);
    }

    [Fact]
    public async Task Creatures_come_from_the_compendium_numbered_full_and_as_enemies()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var encounter = await AddAsync(s.Dm, s.CampaignId, new { creatureIndex = "wolf", count = 2 });

        Assert.Equal(["Wolf", "Wolf 2"], encounter.Combatants.Select(c => c.Name));
        Assert.All(encounter.Combatants, c =>
        {
            Assert.Equal(("Creature", "Enemy", 13, 11, 11, 2), (c.Kind, c.Attitude, c.ArmorClass, c.HitPointsMax, c.HitPointsCurrent, c.InitiativeBonus));
            Assert.False(c.IsDown);
            Assert.Null(c.Character);
        });
        var unknown = await s.Dm.Client.PostAsJsonAsync($"{Url(s.CampaignId)}/combatants", new { creatureIndex = "no-existe" });
        Assert.Equal(HttpStatusCode.NotFound, unknown.StatusCode);
    }

    [Fact]
    public async Task Characters_join_once_with_their_sheet_and_players_are_allies()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Héroe");

        var encounter = await AddAsync(s.Dm, s.CampaignId, new { characterId = hero.Id, initiative = 15 });
        var again = await s.Dm.Client.PostAsJsonAsync($"{Url(s.CampaignId)}/combatants", new { characterId = hero.Id });

        var combatant = Assert.Single(encounter.Combatants);
        Assert.Equal(("Character", "Ally", "Héroe", 15), (combatant.Kind, combatant.Attitude, combatant.Name, combatant.Initiative));
        Assert.Equal((hero.Sheet.HitPointsMax, hero.Sheet.ArmorClass), (combatant.HitPointsMax, combatant.ArmorClass));
        Assert.Equal(hero.Id, combatant.Character!.Id);
        Assert.Equal(HttpStatusCode.Conflict, again.StatusCode);
    }

    [Fact]
    public async Task A_quick_npc_with_only_a_race_is_activated_with_four_hit_points_and_joins_the_fight()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var created = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/characters", new { name = "Neriane", ownerUserId = (Guid?)null });
        Assert.Equal(HttpStatusCode.Created, created.StatusCode);
        var id = (await created.Content.ReadFromJsonAsync<IdOnly>())!.Id;
        var patched = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new { raceIndex = "half-elf" });
        Assert.Equal(HttpStatusCode.OK, patched.StatusCode);

        var draft = await s.Dm.Client.PostAsJsonAsync($"{Url(s.CampaignId)}/combatants", new { characterId = id });
        Assert.Equal(HttpStatusCode.NotFound, draft.StatusCode);

        var activated = await s.Dm.Client.PostAsync($"{ItemTestHelpers.CharacterUrl(id)}/activate", null);
        Assert.True(activated.StatusCode == HttpStatusCode.OK, await activated.Content.ReadAsStringAsync());

        var encounter = await AddAsync(s.Dm, s.CampaignId, new { characterId = id });
        var combatant = Assert.Single(encounter.Combatants);
        Assert.Equal(("Character", "Neutral", "Neriane"), (combatant.Kind, combatant.Attitude, combatant.Name));
        Assert.Equal((4, 4), (combatant.HitPointsMax, combatant.HitPointsCurrent));
    }

    [Fact]
    public async Task A_player_character_with_pending_choices_still_cannot_be_activated()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var created = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/characters", new { name = "Sin elegir", ownerUserId = s.Player.Id });
        var id = (await created.Content.ReadFromJsonAsync<IdOnly>())!.Id;
        await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new { raceIndex = "half-elf" });

        var activated = await s.Dm.Client.PostAsync($"{ItemTestHelpers.CharacterUrl(id)}/activate", null);

        Assert.Equal(HttpStatusCode.BadRequest, activated.StatusCode);
    }

    private sealed record IdOnly(Guid Id);

    private sealed record UploadedFile(Guid Id);

    private static string Url(Guid campaignId) => $"/api/v1/systems/dnd5e/campaigns/{campaignId}/encounter";

    private static CombatantDto Single(EncounterDto encounter) => Assert.Single(encounter.Combatants);

    private static string NameOfActive(EncounterDto encounter) =>
        encounter.Combatants.Single(c => c.Id == encounter.ActiveCombatantId).Name;

    private static async Task<EncounterDto> Read(HttpResponseMessage response)
    {
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<EncounterDto>())!;
    }

    private static async Task<EncounterDto> GetAsync(SignedInUser dm, Guid campaignId) =>
        await Read(await dm.Client.GetAsync(Url(campaignId)));

    private static async Task<EncounterDto> AddAsync(SignedInUser dm, Guid campaignId, object body) =>
        await Read(await dm.Client.PostAsJsonAsync($"{Url(campaignId)}/combatants", body));

    private static async Task<EncounterDto> PatchAsync(SignedInUser dm, Guid campaignId, Guid combatantId, object body) =>
        await Read(await dm.Client.PatchAsJsonAsync($"{Url(campaignId)}/combatants/{combatantId}", body));

    private static async Task<EncounterDto> TurnAsync(SignedInUser dm, Guid campaignId, string direction) =>
        await Read(await dm.Client.PostAsJsonAsync($"{Url(campaignId)}/turn", new { direction }));

    private static async Task<EncounterDto> HitPointsAsync(SignedInUser dm, Guid campaignId, params object[] changes) =>
        await Read(await dm.Client.PostAsJsonAsync($"{Url(campaignId)}/hit-points", changes));
}
