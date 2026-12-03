using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class CompanionPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class CompanionPackTests(CompanionPackApiFactory factory) : IClassFixture<CompanionPackApiFactory>
{
    [Fact]
    public async Task A_familiar_takes_the_owner_proficiency_spell_attack_and_twice_the_class_level_in_hit_points()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Hechicera");

        var first = await PatchAsync(s, hero.Id, level: 1, subclass: null);
        Assert.Null(first.CompanionFeature);
        Assert.Equal(HttpStatusCode.Conflict, (await PutAsync(s.Player.Client, hero.Id, "wolf", "Ceniza")).StatusCode);

        var second = await PatchAsync(s, hero.Id, level: 2, subclass: Subclass);
        Assert.True(second.CompanionPending);
        var feature = second.CompanionFeature!;
        var filter = feature.Creatures.Filter!;
        Assert.Equal(("compas-ejemplo-familiar", "wizard", 2, 0.25, "1/4"), (feature.FeatureIndex, feature.ClassIndex, feature.ClassLevel, filter.MaxChallengeRating, filter.MaxChallengeRatingText));
        Assert.Equal(["beast"], filter.Types);
        Assert.Equal(["Small", "Medium"], filter.Sizes);
        Assert.Equal("owner:spellAttack", feature.Stats["attackBonus"]);
        Assert.Equal((1, null as string), (feature.Group.MaxCount, feature.Group.MaxCountText));

        var bear = await PutAsync(s.Player.Client, hero.Id, "brown-bear", "Oso");
        Assert.Equal(HttpStatusCode.BadRequest, bear.StatusCode);
        Assert.Contains("beastIndex", await bear.Content.ReadAsStringAsync());

        var chosen = await PutAsync(s.Player.Client, hero.Id, "wolf", "Ceniza");
        Assert.True(chosen.StatusCode == HttpStatusCode.OK, await chosen.Content.ReadAsStringAsync());
        var wolf = (await chosen.Content.ReadFromJsonAsync<CharacterDetailDto>())!.Companion!;
        Assert.Equal((15, 15, 15), (wolf.ArmorClass, wolf.HitPointsMax, wolf.HitPointsCurrent));
        Assert.Equal([("base", 13), ("proficiency", 2)], wolf.Breakdowns["armorClass"].Parts.Select(p => (p.Source, p.Value)));
        Assert.Equal([11, 4], wolf.Breakdowns["hitPointsMax"].Parts.Select(p => p.Value));
        Assert.Equal((4, 2), (wolf.SavingThrows["dex"], wolf.Breakdowns["save.dex"].Parts[1].Value));
        var bite = Assert.Single(wolf.Attacks, a => a.Name == "Bite");
        Assert.Equal((5, "2d4+4"), (bite.AttackBonus, bite.Damage[0].Dice));
        Assert.Equal("Character spell attack", Assert.Single(bite.AttackBreakdown!.Parts).Label);
        Assert.Equal([2, 2], bite.DamageBreakdown!.Parts.Select(p => p.Value));
        Assert.Null(wolf.HitDice);

        var sixth = await PatchAsync(s, hero.Id, level: 6, subclass: Subclass);
        Assert.Equal((23, 16, 6), (sixth.Companion!.HitPointsMax, sixth.Companion!.ArmorClass, sixth.Companion!.Attacks.Single(a => a.Name == "Bite").AttackBonus));
    }

    [Fact]
    public async Task Companion_hit_points_are_tracked_without_approval()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var hero = await ActiveWizardWithWolfAsync(s);

        var hurt = await HpAsync(s.Player.Client, hero, new { delta = -5 });
        Assert.Equal(10, hurt.Companion!.HitPointsCurrent);
        Assert.Equal(0, (await HpAsync(s.Player.Client, hero, new { delta = -50 })).Companion!.HitPointsCurrent);
        Assert.Equal(15, (await HpAsync(s.Player.Client, hero, new { delta = 40 })).Companion!.HitPointsCurrent);
        Assert.Equal(9, (await HpAsync(s.Dm.Client, hero, new { current = 9 })).Companion!.HitPointsCurrent);

        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero)}/companion/hp";
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(url, new { current = 16 })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(url, new { delta = 1, current = 1 })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(url, new { })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Outsider.Client.PostAsJsonAsync(url, new { delta = -1 })).StatusCode);

        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero)}/rest/long", null)).StatusCode);
        var rested = await s.Player.Client.GetFromJsonAsync<CharacterDetailDto>(ItemTestHelpers.CharacterUrl(hero));
        Assert.Equal(15, rested!.Companion!.HitPointsCurrent);
    }

    [Fact]
    public async Task A_player_renames_directly_but_changing_the_beast_needs_the_dm_who_applies_directly()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var hero = await ActiveWizardWithWolfAsync(s);

        var renamed = await PutAsync(s.Player.Client, hero, "wolf", "Brasa");
        Assert.Equal(HttpStatusCode.OK, renamed.StatusCode);
        Assert.Equal("Brasa", (await renamed.Content.ReadFromJsonAsync<CharacterDetailDto>())!.Companion!.Name);

        var asked = await PutAsync(s.Player.Client, hero, "panther", "Sombra");
        Assert.Equal(HttpStatusCode.Accepted, asked.StatusCode);
        var request = (await asked.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
        Assert.Equal(("Companion", "Pending"), (request.Type, request.Status));
        Assert.Equal("panther", request.Payload.GetProperty("beastIndex").GetString());
        Assert.Equal(("wolf", "Brasa"), (request.Before!.Value.GetProperty("beastIndex").GetString(), request.Before.Value.GetProperty("name").GetString()));

        var pending = await s.Player.Client.GetFromJsonAsync<CharacterDetailDto>(ItemTestHelpers.CharacterUrl(hero));
        Assert.Equal("wolf", pending!.Companion!.BeastIndex);
        Assert.Contains(pending!.PendingChangeRequests, r => r.Id == request.Id);

        var approved = await s.Dm.Client.PostAsJsonAsync($"/api/v1/change-requests/{request.Id}/approve", new { });
        Assert.True(approved.StatusCode == HttpStatusCode.OK, await approved.Content.ReadAsStringAsync());
        var panther = (await s.Player.Client.GetFromJsonAsync<CharacterDetailDto>(ItemTestHelpers.CharacterUrl(hero)))!.Companion!;
        Assert.Equal(("panther", "Sombra", 17, 17), (panther.BeastIndex, panther.Name, panther.HitPointsMax, panther.HitPointsCurrent));

        var direct = await PutAsync(s.Dm.Client, hero, "boar", "Colmillo");
        Assert.Equal(HttpStatusCode.OK, direct.StatusCode);
        Assert.Equal("boar", (await direct.Content.ReadFromJsonAsync<CharacterDetailDto>())!.Companion!.BeastIndex);
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero)}/companion";
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.DeleteAsync(url)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.DeleteAsync(url)).StatusCode);
        var removed = await s.Player.Client.GetFromJsonAsync<CharacterDetailDto>(ItemTestHelpers.CharacterUrl(hero));
        Assert.Null(removed!.Companion);
        Assert.True(removed!.CompanionPending);
    }

    [Theory]
    [InlineData("{}", "companion.creatures")]
    [InlineData("{\"creatures\":{\"indexes\":[\"wolf\"],\"filter\":{}}}", "companion.creatures")]
    [InlineData("{\"creatures\":{\"filter\":{\"maxChallengeRating\":31}}}", "companion.creatures.filter.maxChallengeRating")]
    [InlineData("{\"creatures\":{\"filter\":{\"types\":[\"dragonish\"]}}}", "companion.creatures.filter.types[0]")]
    [InlineData("{\"creatures\":{\"filter\":{\"sizes\":[\"Enorme\"]}}}", "companion.creatures.filter.sizes[0]")]
    [InlineData("{\"creatures\":{\"filter\":{}},\"stats\":{\"hitPoints\":\"4*nivel\"}}", "companion.stats.hitPoints")]
    [InlineData("{\"creatures\":{\"filter\":{}},\"stats\":{\"armorClass\":\"1d4+self:ac\"}}", "companion.stats.armorClass")]
    [InlineData("{\"creatures\":{\"filter\":{}},\"stats\":{\"saveDc\":\"8+owner:mod:$foco\"}}", "companion.stats.saveDc")]
    [InlineData("{\"creatures\":{\"filter\":{}},\"stats\":{\"speed\":{\"teleport\":\"30\"}}}", "companion.stats.speed.teleport")]
    [InlineData("{\"creatures\":{\"filter\":{}},\"abilityChoice\":{\"key\":\"foco\",\"from\":[\"int\"]}}", "companion.abilityChoice.from")]
    [InlineData("{\"creatures\":{\"filter\":{}},\"growth\":{\"abilityImprovements\":\"always\"}}", "companion.growth.abilityImprovements")]
    [InlineData("{\"creatures\":{\"filter\":{}},\"growth\":{\"archetypes\":[{\"key\":\"a\",\"name\":\"A\"},{\"key\":\"a\",\"name\":\"B\"}]}}", "companion.growth.archetypes[1].key")]
    [InlineData("{\"creatures\":{\"filter\":{}},\"group\":{\"maxCount\":\"self:hp\"}}", "companion.group.maxCount")]
    [InlineData("{\"creatures\":{\"filter\":{}},\"group\":{\"challengeBudget\":{\"byLevel\":{\"1\":1},\"scale\":\"proficiencyBonus\"}}}", "companion.group.challengeBudget.scale")]
    [InlineData("{\"creatures\":{\"filter\":{}},\"group\":{\"challengeBudget\":{\"byLevel\":{\"0\":1}}}}", "companion.group.challengeBudget.byLevel.0")]
    public async Task Invalid_companions_are_reported_with_their_path(string companion, string path)
    {
        var admin = await factory.CreateAdminClientAsync();

        var response = await admin.PostAsync(PacksUrl, Json(Pack(JsonSerializer.Deserialize<JsonElement>(companion))));

        var body = await response.Content.ReadAsStringAsync();
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.True(body.Contains($"features[0].{path}:", StringComparison.Ordinal), body);
    }
}
