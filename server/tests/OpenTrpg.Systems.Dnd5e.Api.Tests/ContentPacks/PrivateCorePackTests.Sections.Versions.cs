using System.Net;
using System.Net.Http.Json;
using System.Text;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateCorePackTests
{
    private async Task ClericAsync(CampaignScenario s)
    {
        var cleric = await s.Player.CreateCharacterAsync(s.CampaignId, "Clériga");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(cleric.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "cleric", subclassIndex = $"{PackId}-light-domain", level = 2 } },
            baseAbilities = new { str = 10, dex = 12, con = 14, @int = 10, wis = 16, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(cleric.Id)).StatusCode);
        await GrantAsync(s, cleric.Id);
        var clericPlan = await PlanAsync(s.Player, cleric.Id);
        Assert.DoesNotContain(clericPlan.Choices, c => c.Key == "recurso-destello-protector");
        var level3Cleric = await ApplyAsync(s.Player, cleric.Id, new { hitPointsRolled = 5, choices = Array.Empty<object>() });
        var flare = Assert.Single(level3Cleric.Resources, r => r.Key == $"{PackId}-warding-flare");
        Assert.Equal((3, "LongRest", true), (flare.Max, flare.Recharge, flare.IsAuto));
        Assert.Contains(level3Cleric.Spells, sp => sp is { SpellIndex: "burning-hands", AlwaysPrepared: true });
        Assert.Contains(level3Cleric.Spells, sp => sp is { SpellIndex: "flaming-sphere", AlwaysPrepared: true });
        Assert.DoesNotContain(level3Cleric.Spells, sp => sp.SpellIndex == "daylight");
        Assert.Contains(level3Cleric.Spells, sp => sp is { SpellIndex: "light", AlwaysPrepared: true });
        var wardingFlare = Assert.Single(level3Cleric.Resources, r => r.Key == $"{PackId}-warding-flare");
        Assert.Equal(3, wardingFlare.Max);
    }

    private async Task KnightAsync(CampaignScenario s)
    {
        var knight = await s.Player.CreateCharacterAsync(s.CampaignId, "Caballera");
        var knightPatch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(knight.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", subclassIndex = $"{PackId}-eldritch-knight", level = 3 } },
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 14, wis = 10, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.Equal(HttpStatusCode.OK, knightPatch.StatusCode);
        var knightSheet = (await knightPatch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        var knightCasting = Assert.Single(knightSheet.Sheet.Spellcasting);
        Assert.Equal(("fighter", "int", 12, 3, 2), (knightCasting.ClassIndex, knightCasting.Ability, knightCasting.SaveDc, knightCasting.SpellsKnownMax, knightCasting.CantripsKnownMax));
        Assert.Equal(2, knightSheet.SpellSlots.Single(sl => sl.Level == 1).Max);

        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(knight.Id)).StatusCode);
        await GrantAsync(s, knight.Id);
        var knightPlan = await PlanAsync(s.Player, knight.Id);
        var level4Spells = Assert.Single(knightPlan.Choices, c => c.Key == "conjuros");
        Assert.Equal(1, level4Spells.Choose);
        Assert.True(level4Spells.Options.Single(o => o.Index == "shield").Eligible);
        var charm = level4Spells.Options.Single(o => o.Index == "charm-person");
        Assert.False(charm.Eligible);
        Assert.Equal("Only abjuration or evocation except at levels 3, 8, 14 and 20", charm.Reason);
    }

    private async Task ArchfeyAsync(HttpClient admin)
    {
        var faerieFire = await GetAsync<SpellDetailDto>(admin, "/api/v1/systems/dnd5e/catalog/spells/faerie-fire");
        Assert.Contains(faerieFire.ExpandedBy, e => e.SubclassIndex == $"{PackId}-the-archfey" && e.ClassIndex == "warlock");
        var phantasmal = await GetAsync<SpellDetailDto>(admin, $"/api/v1/systems/dnd5e/catalog/spells/{PackId}-phantasmal-force");
        Assert.Equal(2, phantasmal.ExpandedBy.Count);
    }

    private async Task MonkAndSageAsync(CampaignScenario s)
    {
        var monk = await s.Player.CreateCharacterAsync(s.CampaignId, "Monja");
        var monkPatch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(monk.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "monk", subclassIndex = $"{PackId}-way-of-the-four-elements", level = 2 } },
            baseAbilities = new { str = 10, dex = 16, con = 14, @int = 10, wis = 14, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.Equal(HttpStatusCode.OK, monkPatch.StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(monk.Id)).StatusCode);
        await GrantAsync(s, monk.Id);
        var disciplines = Assert.Single((await PlanAsync(s.Player, monk.Id)).Choices, c => c.Key == "disciplinas");
        var thunders = disciplines.Options.Single(o => o.Index == $"{PackId}-ed-fist-of-four-thunders");
        Assert.Equal(("ki", 2), (thunders.Cost!.Resource, thunders.Cost.Amount));

        var sage2 = await s.Player.CreateCharacterAsync(s.CampaignId, "Sabia");
        var sagePatch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(sage2.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "cleric", level = 1 } },
            baseAbilities = new { str = 10, dex = 12, con = 14, @int = 14, wis = 16, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.Equal(HttpStatusCode.OK, sagePatch.StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(sage2.Id)).StatusCode);
        await GrantAsync(s, sage2.Id);
        var sagePlan = await PlanAsync(s.Player, sage2.Id);
        var knowledgeExpertise = Assert.Single(sagePlan.Choices, c => c.Key == "pericia-del-conocimiento");
        Assert.Equal($"{PackId}-knowledge-domain", knowledgeExpertise.SubclassIndex);
    }

    private async Task RangerAsync(CampaignScenario s)
    {
        var ranger = await s.Player.CreateCharacterAsync(s.CampaignId, "Montaraz");
        var rangerPatch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(ranger.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "ranger", subclassIndex = $"{PackId}-beast-master", level = 3 } },
            baseAbilities = new { str = 12, dex = 16, con = 14, @int = 10, wis = 14, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.Equal(HttpStatusCode.OK, rangerPatch.StatusCode);
        var rangerSheet = (await rangerPatch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.True(rangerSheet.CompanionPending);
        Assert.Equal(0.25, (double)rangerSheet.CompanionFeature!.Creatures.Filter!.MaxChallengeRating, 3);
        var choose = await s.Player.Client.PutAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(ranger.Id)}/companion", new { beastIndex = "wolf", name = "Sombra" });
        Assert.Equal(HttpStatusCode.OK, choose.StatusCode);
        var withCompanion = (await choose.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal(("wolf", 12), (withCompanion.Companion!.BeastIndex, withCompanion.Companion!.HitPointsMax));
    }

    private async Task TrinketsAsync(HttpClient admin, ContentPackImportResultDto result)
    {
        Assert.Equal(100, result.Counts["trinkets"]);
        var trinkets = await GetAsync<List<TrinketDto>>(admin, "/api/v1/systems/dnd5e/catalog/trinkets");
        Assert.Equal(100, trinkets.Count);
        Assert.Equal(1, trinkets[0].Roll);
    }
}
