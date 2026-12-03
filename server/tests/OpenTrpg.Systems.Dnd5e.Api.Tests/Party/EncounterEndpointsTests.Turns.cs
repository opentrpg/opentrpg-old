using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Content;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Party;

public partial class EncounterEndpointsTests
{
    [Fact]
    public async Task Turns_follow_the_initiative_and_a_new_round_starts_after_the_last()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        await AddAsync(s.Dm, s.CampaignId, new { creatureIndex = "wolf", name = "Lento", initiative = 5 });
        var added = await AddAsync(s.Dm, s.CampaignId, new { creatureIndex = "wolf", name = "Rápido", initiative = 18 });
        Assert.Equal(["Rápido", "Lento"], added.Combatants.Select(c => c.Name));

        var first = await TurnAsync(s.Dm, s.CampaignId, "next");
        var second = await TurnAsync(s.Dm, s.CampaignId, "next");
        var third = await TurnAsync(s.Dm, s.CampaignId, "next");
        var back = await TurnAsync(s.Dm, s.CampaignId, "previous");

        Assert.Equal((1, "Rápido"), (first.Round, NameOfActive(first)));
        Assert.Equal((1, "Lento"), (second.Round, NameOfActive(second)));
        Assert.Equal((2, "Rápido"), (third.Round, NameOfActive(third)));
        Assert.Equal((1, "Lento"), (back.Round, NameOfActive(back)));
    }

    [Fact]
    public async Task Creature_hit_points_follow_the_5e_rules()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var wolf = Assert.Single((await AddAsync(s.Dm, s.CampaignId, new { creatureIndex = "wolf" })).Combatants);

        await HitPointsAsync(s.Dm, s.CampaignId, new { combatantId = wolf.Id, grantTemporaryHitPoints = 5 });
        var lower = await HitPointsAsync(s.Dm, s.CampaignId, new { combatantId = wolf.Id, grantTemporaryHitPoints = 3 });
        Assert.Equal(5, Single(lower).TemporaryHitPoints);

        var hit = await HitPointsAsync(s.Dm, s.CampaignId, new { combatantId = wolf.Id, hitPointsDelta = -7 });
        Assert.Equal((0, 9), (Single(hit).TemporaryHitPoints, Single(hit).HitPointsCurrent));

        var healed = await HitPointsAsync(s.Dm, s.CampaignId, new { combatantId = wolf.Id, hitPointsDelta = 50 });
        Assert.Equal((0, 11), (Single(healed).TemporaryHitPoints, Single(healed).HitPointsCurrent));

        var dead = await HitPointsAsync(s.Dm, s.CampaignId, new { combatantId = wolf.Id, hitPointsDelta = -99 });
        Assert.Equal((0, true), (Single(dead).HitPointsCurrent, Single(dead).IsDown));

        var undone = await HitPointsAsync(s.Dm, s.CampaignId, new { combatantId = wolf.Id, setHitPointsCurrent = 9, setTemporaryHitPoints = 2 });
        Assert.Equal((2, 9, false), (Single(undone).TemporaryHitPoints, Single(undone).HitPointsCurrent, Single(undone).IsDown));
    }

    [Fact]
    public async Task Damage_to_several_combatants_reaches_creatures_and_character_sheets()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Héroe");
        await AddAsync(s.Dm, s.CampaignId, new { characterId = hero.Id });
        var encounter = await AddAsync(s.Dm, s.CampaignId, new { creatureIndex = "wolf" });
        var ids = encounter.Combatants.Select(c => c.Id).ToList();

        await HitPointsAsync(s.Dm, s.CampaignId, ids.Select(id => new { combatantId = id, grantTemporaryHitPoints = 4 }).ToArray());
        await HitPointsAsync(s.Dm, s.CampaignId, ids.Select(id => new { combatantId = id, grantTemporaryHitPoints = 2 }).ToArray());
        var hit = await HitPointsAsync(s.Dm, s.CampaignId, ids.Select(id => new { combatantId = id, hitPointsDelta = -6 }).ToArray());

        var sheet = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal((0, sheet.Sheet.HitPointsMax - 2), (sheet.TemporaryHitPoints, sheet.HitPointsCurrent));
        var wolf = hit.Combatants.Single(c => c.Kind == "Creature");
        Assert.Equal((0, 9), (wolf.TemporaryHitPoints, wolf.HitPointsCurrent));
        Assert.Single(hit.Damage);
    }

    [Fact]
    public async Task Attitude_and_initiative_can_change_and_removing_or_ending_the_fight_works()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var wolf = Assert.Single((await AddAsync(s.Dm, s.CampaignId, new { creatureIndex = "wolf" })).Combatants);

        var changed = await PatchAsync(s.Dm, s.CampaignId, wolf.Id, new { attitude = "Ally", initiative = 12, name = "Lobo amigo" });
        Assert.Equal(("Ally", 12, "Lobo amigo"), (Single(changed).Attitude, Single(changed).Initiative, Single(changed).Name));
        var cleared = await PatchAsync(s.Dm, s.CampaignId, wolf.Id, new { initiative = (int?)null });
        Assert.Null(Single(cleared).Initiative);
        var invalid = await s.Dm.Client.PatchAsJsonAsync($"{Url(s.CampaignId)}/combatants/{wolf.Id}", new { attitude = "friend" });
        Assert.Equal(HttpStatusCode.BadRequest, invalid.StatusCode);

        await AddAsync(s.Dm, s.CampaignId, new { creatureIndex = "wolf" });
        var removed = await s.Dm.Client.DeleteAsync($"{Url(s.CampaignId)}/combatants/{wolf.Id}");
        Assert.Equal(HttpStatusCode.OK, removed.StatusCode);
        Assert.Single((await GetAsync(s.Dm, s.CampaignId)).Combatants);

        var ended = await s.Dm.Client.DeleteAsync(Url(s.CampaignId));
        Assert.Equal(HttpStatusCode.OK, ended.StatusCode);
        Assert.Empty((await GetAsync(s.Dm, s.CampaignId)).Combatants);
    }

    [Fact]
    public async Task The_party_joins_at_once_and_ending_the_fight_leaves_it_ready_for_the_next()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Héroe");
        var other = await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Escudera");

        var joined = await AddAsync(s.Dm, s.CampaignId, new { party = true });
        var again = await AddAsync(s.Dm, s.CampaignId, new { party = true });
        var mixed = await s.Dm.Client.PostAsJsonAsync($"{Url(s.CampaignId)}/combatants", new { party = true, characterId = hero.Id });

        Assert.Equal(["Escudera", "Héroe"], joined.Combatants.Select(c => c.Name).Order());
        Assert.All(joined.Combatants, c => Assert.Equal(("Character", "Ally", (int?)null), (c.Kind, c.Attitude, c.Initiative)));
        Assert.Equal(2, again.Combatants.Count);
        Assert.Equal(HttpStatusCode.BadRequest, mixed.StatusCode);

        await AddAsync(s.Dm, s.CampaignId, new { creatureIndex = "wolf", initiative = 20, attitude = "Ally" });
        await PatchAsync(s.Dm, s.CampaignId, joined.Combatants[0].Id, new { initiative = 12 });
        await TurnAsync(s.Dm, s.CampaignId, "next");
        await TurnAsync(s.Dm, s.CampaignId, "next");
        await TurnAsync(s.Dm, s.CampaignId, "next");
        await TurnAsync(s.Dm, s.CampaignId, "next");

        var ended = await Read(await s.Dm.Client.PostAsync($"{Url(s.CampaignId)}/end", null));

        Assert.Equal((1, (Guid?)null), (ended.Round, ended.ActiveCombatantId));
        Assert.Equal(new[] { hero.Id, other.Id }.Order(), ended.Combatants.Select(c => c.CharacterId!.Value).Order());
        Assert.All(ended.Combatants, c => Assert.Null(c.Initiative));
        Assert.DoesNotContain(ended.Combatants, c => c.Kind == "Creature");
    }

    [Fact]
    public async Task A_creature_takes_a_portrait_uploaded_by_the_dm_to_the_campaign()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var wolf = Assert.Single((await AddAsync(s.Dm, s.CampaignId, new { creatureIndex = "wolf" })).Combatants);
        var forbidden = await s.Player.Client.UploadAsync(ContentTestHelpers.Png(), "Portrait", campaignId: s.CampaignId);
        var upload = await s.Dm.Client.UploadAsync(ContentTestHelpers.Png(), "Portrait", campaignId: s.CampaignId);
        Assert.Equal(HttpStatusCode.Forbidden, forbidden.StatusCode);
        Assert.Equal(HttpStatusCode.Created, upload.StatusCode);
        var fileId = (await upload.Content.ReadFromJsonAsync<UploadedFile>())!.Id;

        var withPicture = await PatchAsync(s.Dm, s.CampaignId, wolf.Id, new { portraitFileId = fileId });
        var without = await PatchAsync(s.Dm, s.CampaignId, wolf.Id, new { portraitFileId = (Guid?)null });

        Assert.Equal($"/api/v1/files/{fileId}", Single(withPicture).PortraitUrl);
        Assert.Null(Single(without).PortraitUrl);
    }
}
