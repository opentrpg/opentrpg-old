using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class CompanionsPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class CompanionsPackTests(CompanionsPackApiFactory factory) : IClassFixture<CompanionsPackApiFactory>
{
    [Fact]
    public async Task Thralls_count_up_to_the_owner_proficiency_within_the_challenge_budget_and_share_one_chosen_ability()
    {
        var s = await ScenarioAsync();
        var hero = await WizardAsync(s, 2);
        var feature = hero.CompanionFeature!;
        Assert.Equal((2, "owner:prof", 0.5, "1/2"), (feature.Group.MaxCount, feature.Group.MaxCountText, feature.Group.ChallengeBudget, feature.Group.ChallengeBudgetText));
        Assert.Equal([Puppet, Shade], feature.Creatures.Indexes);
        Assert.Equal([("construct", "1/4"), ("undead", "1/2")], feature.Creatures.Options.Select(c => (c.Type, c.ChallengeRatingText)));
        Assert.Equal("foco", feature.AbilityChoice!.Key);
        Assert.Equal(["int", "wis"], feature.AbilityChoice.From);
        Assert.Equal(2, Assert.Single(feature.Features).Level);
        Assert.True(hero.CompanionPending);

        Assert.Equal(HttpStatusCode.BadRequest, (await AddAsync(s.Player.Client, hero.Id, "wolf", "Lobo")).StatusCode);
        var noAbility = await AddAsync(s.Player.Client, hero.Id, Puppet, "Uno", ability: null);
        Assert.Equal(HttpStatusCode.BadRequest, noAbility.StatusCode);
        Assert.Contains("ability", await noAbility.Content.ReadAsStringAsync());
        var wise = Assert.Single((await AddOkAsync(s.Player.Client, hero.Id, Puppet, "Sabio", "wis")).Companions);
        Assert.Equal(("wis", 3, "1d6+2"), (wise.Ability, wise.Attacks[0].AttackBonus, wise.Attacks[0].Damage[0].Dice));
        Assert.Equal(HttpStatusCode.NoContent, (await s.Player.Client.DeleteAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/companions/{wise.Id}")).StatusCode);

        var first = await AddOkAsync(s.Player.Client, hero.Id, Puppet, "Uno");
        var puppet = Assert.Single(first.Companions);
        Assert.Equal(("construct", 15, 13), (puppet.Type, puppet.HitPointsMax, puppet.ArmorClass));
        Assert.Equal([10, 2, 3], puppet.Breakdowns["hitPointsMax"].Parts.Select(p => p.Value));
        Assert.Equal(6, puppet.SavingThrows.Count);
        Assert.Equal((4, -3), (puppet.SavingThrows["str"], puppet.SavingThrows["cha"]));
        var hit = Assert.Single(puppet.Attacks);
        Assert.Equal((5, "1d6+4"), (hit.AttackBonus, hit.Damage[0].Dice));
        Assert.Equal(["Character proficiency", "Character Intelligence"], hit.AttackBreakdown!.Parts.Select(p => p.Label));
        Assert.Equal(2, Assert.Single(puppet.Features).Level);
        Assert.Equal((30, 40, "hover"), (puppet.Speeds["walk"].Value, puppet.Speeds["fly"].Value, Assert.Single(puppet.Speeds["fly"].Tags)));
        Assert.Empty(puppet.Speeds["walk"].Tags);

        var second = await AddOkAsync(s.Player.Client, hero.Id, Puppet, "Dos");
        Assert.Equal(["Uno", "Dos"], second.Companions.Select(c => c.Name));
        Assert.False(second.CompanionPending);
        Assert.Equal(HttpStatusCode.Conflict, (await AddAsync(s.Player.Client, hero.Id, Puppet, "Tres")).StatusCode);

        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/companions/{second.Companions[1].Id}";
        var hurt = await s.Player.Client.PostAsJsonAsync($"{url}/hp", new { delta = -4 });
        Assert.True(hurt.StatusCode == HttpStatusCode.OK, await hurt.Content.ReadAsStringAsync());
        var tracked = (await hurt.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal([15, 11], tracked.Companions.Select(c => c.HitPointsCurrent));
        Assert.Equal(HttpStatusCode.NoContent, (await s.Player.Client.DeleteAsync(url)).StatusCode);

        var over = await AddAsync(s.Player.Client, hero.Id, Shade, "Sombra");
        Assert.Equal(HttpStatusCode.BadRequest, over.StatusCode);
        Assert.Contains("beastIndex", await over.Content.ReadAsStringAsync());

        var sixth = await PatchAsync(s, hero.Id, 6);
        Assert.Equal((1.0, 3, 2), (sixth.CompanionFeature!.Group.ChallengeBudget, sixth.CompanionFeature!.Group.MaxCount, sixth.CompanionFeature!.Features.Count));
        var added = await AddOkAsync(s.Player.Client, hero.Id, Shade, "Sombra");
        Assert.Equal([Puppet, Shade], added.Companions.Select(c => c.BeastIndex));
        Assert.Equal(12 + 6 + 3, added.Companions[1].HitPointsMax);
        Assert.Equal(6, added.Companions[0].Attacks[0].AttackBonus);
    }

    [Theory]
    [InlineData("{\"creatures\":{\"indexes\":[\"sequito-ejemplo-nadie\"]}}", "companion.creatures.indexes[0]")]
    [InlineData("{\"creatures\":{\"indexes\":[\"sequito-ejemplo-titere\"]},\"group\":{\"maxCount\":\"todos\"}}", "companion.group.maxCount")]
    [InlineData("{\"creatures\":{\"indexes\":[\"sequito-ejemplo-titere\"]},\"group\":{\"challengeBudget\":{\"byLevel\":{\"3\":-1}}}}", "companion.group.challengeBudget.byLevel.3")]
    [InlineData("{\"creatures\":{\"indexes\":[\"sequito-ejemplo-titere\"]},\"growth\":{\"featuresByLevel\":{\"21\":\"x\"}}}", "companion.growth.featuresByLevel.21")]
    [InlineData("{\"creatures\":{\"indexes\":[\"sequito-ejemplo-titere\"]},\"stats\":{\"hitPoints\":\"self:hp+owner:mod:suerte\"}}", "companion.stats.hitPoints")]
    public async Task Invalid_companion_extensions_are_reported_with_their_path(string companion, string path)
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = JsonNode.Parse(Pack(JsonNode.Parse(companion)!).ToJsonString().Replace(Id, "sequito-malo", StringComparison.Ordinal))!;

        var response = await admin.PostAsync(PacksUrl, Json(pack));

        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        Assert.True(body.Contains($"features[0].{path}", StringComparison.Ordinal), body);
    }

    [Fact]
    public async Task Creature_speeds_take_a_number_or_a_value_with_at_most_five_tags()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = JsonNode.Parse(Pack(JsonNode.Parse("{\"creatures\":{\"indexes\":[\"sequito-malo-titere\"]}}")!).ToJsonString().Replace(Id, "sequito-malo", StringComparison.Ordinal))!;
        pack["creatures"]![0]!["speed"] = JsonNode.Parse("{\"fly\":{\"tags\":[\"hover\"]},\"swim\":{\"value\":30,\"tags\":[\"a\",\"b\",\"c\",\"d\",\"e\",\"f\"]},\"climb\":{\"value\":20,\"tags\":[\"Solo agua\"]}}");

        var body = await (await admin.PostAsync(PacksUrl, Json(pack))).Content.ReadAsStringAsync();

        foreach (var path in new[] { "creatures[0].speed.fly.value", "creatures[0].speed.swim.tags", "creatures[0].speed.climb.tags[0]" })
        {
            Assert.True(body.Contains($"{path}:", StringComparison.Ordinal), $"{path}\n{body}");
        }
    }
}
