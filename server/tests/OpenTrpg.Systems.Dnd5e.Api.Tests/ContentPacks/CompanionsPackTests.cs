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
    public async Task A_character_keeps_several_companions_of_its_list_within_the_count_and_the_challenge_budget()
    {
        var s = await ScenarioAsync();
        var hero = await WizardAsync(s, 2);
        var feature = hero.CompanionFeature!;
        Assert.Equal((2, 0.5, "1/2"), (feature.MaxCount, feature.ChallengeBudget, feature.ChallengeBudgetText));
        Assert.Equal([Puppet, Shade], feature.CreatureIndexes);
        Assert.Equal([("construct", "1/4"), ("undead", "1/2")], feature.Creatures.Select(c => (c.Type, c.ChallengeRatingText)));
        Assert.Equal(("1", "proficiencyBonus", "proficiencyBonus", "2"), (feature.Bonuses!.ArmorClass, feature.Bonuses.SavingThrows, feature.Bonuses.Attack, feature.Bonuses.Damage));
        Assert.Equal(2, Assert.Single(feature.Features).Level);
        Assert.True(hero.CompanionPending);

        Assert.Equal(HttpStatusCode.BadRequest, (await AddAsync(s.Player.Client, hero.Id, "wolf", "Lobo")).StatusCode);

        var first = await AddOkAsync(s.Player.Client, hero.Id, Puppet, "Uno");
        var puppet = Assert.Single(first.Companions);
        Assert.Equal(("construct", 15, 13), (puppet.Type, puppet.HitPointsMax, puppet.ArmorClass));
        Assert.Equal([10, 2, 3], puppet.Breakdowns["hitPointsMax"].Parts.Select(p => p.Value));
        Assert.Equal(6, puppet.SavingThrows.Count);
        Assert.Equal((4, -3), (puppet.SavingThrows["str"], puppet.SavingThrows["cha"]));
        var hit = Assert.Single(puppet.Attacks);
        Assert.Equal((5, "1d6+3"), (hit.AttackBonus, hit.Damage[0].Dice));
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
        Assert.Equal((1.0, 2), (sixth.CompanionFeature!.ChallengeBudget, sixth.CompanionFeature!.Features.Count));
        var added = await AddOkAsync(s.Player.Client, hero.Id, Shade, "Sombra");
        Assert.Equal([Puppet, Shade], added.Companions.Select(c => c.BeastIndex));
        Assert.Equal(12 + 6 + 3, added.Companions[1].HitPointsMax);
        Assert.Equal(6, added.Companions[0].Attacks[0].AttackBonus);
    }

    [Theory]
    [InlineData("{\"creatureIndexes\":[\"sequito-ejemplo-nadie\"]}", "companion.creatureIndexes[0]")]
    [InlineData("{\"creatureIndexes\":[\"sequito-ejemplo-titere\"],\"maxCount\":0}", "companion.maxCount")]
    [InlineData("{\"creatureIndexes\":[\"sequito-ejemplo-titere\"],\"maxCount\":\"todos\"}", "companion.maxCount")]
    [InlineData("{\"creatureIndexes\":[\"sequito-ejemplo-titere\"],\"crBudgetByLevel\":{\"0\":1}}", "companion.crBudgetByLevel.0")]
    [InlineData("{\"creatureIndexes\":[\"sequito-ejemplo-titere\"],\"crBudgetByLevel\":{\"3\":-1}}", "companion.crBudgetByLevel.3")]
    [InlineData("{\"creatureIndexes\":[\"sequito-ejemplo-titere\"],\"bonuses\":{\"attack\":\"mucho\"}}", "companion.bonuses.attack")]
    [InlineData("{\"creatureIndexes\":[\"sequito-ejemplo-titere\"],\"featuresByLevel\":{\"21\":\"x\"}}", "companion.featuresByLevel.21")]
    [InlineData("{\"creatureIndexes\":[\"sequito-ejemplo-titere\"],\"hitPoints\":\"beast+mod:suerte\"}", "companion.hitPoints")]
    [InlineData("{\"creatureIndexes\":[\"sequito-ejemplo-titere\"],\"hitPoints\":\"beast+beast\"}", "companion.hitPoints")]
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
        var pack = JsonNode.Parse(Pack(JsonNode.Parse("{\"creatureIndexes\":[\"sequito-malo-titere\"]}")!).ToJsonString().Replace(Id, "sequito-malo", StringComparison.Ordinal))!;
        pack["creatures"]![0]!["speed"] = JsonNode.Parse("{\"fly\":{\"tags\":[\"hover\"]},\"swim\":{\"value\":30,\"tags\":[\"a\",\"b\",\"c\",\"d\",\"e\",\"f\"]},\"climb\":{\"value\":20,\"tags\":[\"Solo agua\"]}}");

        var body = await (await admin.PostAsync(PacksUrl, Json(pack))).Content.ReadAsStringAsync();

        foreach (var path in new[] { "creatures[0].speed.fly.value", "creatures[0].speed.swim.tags", "creatures[0].speed.climb.tags[0]" })
        {
            Assert.True(body.Contains($"{path}:", StringComparison.Ordinal), $"{path}\n{body}");
        }
    }
}
