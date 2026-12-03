using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class CompanionControlPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class CompanionControlPackTests(CompanionControlPackApiFactory factory) : IClassFixture<CompanionControlPackApiFactory>
{
    [Fact]
    public async Task Thralls_share_counters_per_round_that_only_a_new_round_of_the_fight_recovers()
    {
        var s = await ScenarioAsync();
        var hero = await OwnerAsync(s, "wizard", "sequito");
        var feature = hero.CompanionFeature!;
        Assert.Equal(("beforeOrAfterOwner", "none", false), (feature.Turn, feature.Command!.Cost, feature.Command.OncePerTurn));
        Assert.Equal([("reaccion", "Reacción del séquito", 1, 0), ("adicional", "Acción adicional del séquito", 1, 0)], feature.SharedPerRound.Select(c => (c.Key, c.Label, c.Count, c.Used)));
        Assert.Null(feature.SpellChannel);
        var reaction = hero.Resources.Single(r => r.Id == feature.SharedPerRound[0].ResourceId);
        Assert.Equal(($"companion.{Id}-sequito-vinculo.reaccion", "RoundStart", true, 1), (reaction.Key, reaction.Recharge, reaction.IsAuto, reaction.Max));
        Assert.Equal(HttpStatusCode.OK, (await AddAsync(s, hero.Id, "skeleton", "Uno")).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await AddAsync(s, hero.Id, "zombie", "Dos")).StatusCode);

        var url = ItemTestHelpers.Dnd5eCharacterUrl(hero.Id);
        var spent = await OkAsync(s.Player.Client.PostAsJsonAsync($"{url}/resources/{reaction.Id}/spend", new { amount = 1 }));
        Assert.Equal([1, 0], spent.CompanionFeature!.SharedPerRound.Select(c => c.Used));
        Assert.Equal(2, spent.Companions.Count);
        var exhausted = await s.Player.Client.PostAsJsonAsync($"{url}/resources/{reaction.Id}/spend", new { amount = 1 });
        Assert.Equal(HttpStatusCode.BadRequest, exhausted.StatusCode);

        var encounter = $"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/encounter";
        await PostOkAsync(s, $"{encounter}/combatants", new { characterId = hero.Id, initiative = 5 });
        await PostOkAsync(s, $"{encounter}/combatants", new { creatureIndex = "wolf", initiative = 18 });
        var used = new List<int>();
        foreach (var direction in new[] { "next", "next", "previous", "next", "next" })
        {
            await PostOkAsync(s, $"{encounter}/turn", new { direction });
            used.Add((await s.Player.GetCharacterAsync(hero.Id)).CompanionFeature!.SharedPerRound[0].Used);
        }

        Assert.Equal([1, 1, 1, 1, 0], used);
    }

    [Fact]
    public async Task Thralls_defend_the_owner_without_orders_while_the_owner_is_at_zero_hit_points_or_incapacitated()
    {
        var s = await ScenarioAsync();
        var hero = await OwnerAsync(s, "wizard", "sequito");
        Assert.Equal(["ownerIncapacitated"], hero.CompanionFeature!.WithoutOrders!.When);
        Assert.False(hero.CompanionFeature.WithoutOrders.Active);
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/combat";

        await OkAsync(s.Player.Client.PatchAsJsonAsync(url, new { hitPointsCurrent = 0 }));
        Assert.True((await s.Player.GetCharacterAsync(hero.Id)).CompanionFeature!.WithoutOrders!.Active);
        await OkAsync(s.Player.Client.PatchAsJsonAsync(url, new { hitPointsCurrent = 5, conditions = new[] { new { index = "poisoned" } } }));
        Assert.False((await s.Player.GetCharacterAsync(hero.Id)).CompanionFeature!.WithoutOrders!.Active);
        await OkAsync(s.Player.Client.PatchAsJsonAsync(url, new { conditions = new[] { new { index = "stunned" } } }));
        var stunned = (await s.Player.GetCharacterAsync(hero.Id)).CompanionFeature!.WithoutOrders!;
        Assert.Equal((true, "Texto de ejemplo: defienden tu cuerpo sin atacar."), (stunned.Active, stunned.Text));
    }

    [Fact]
    public async Task A_familiar_attacks_with_its_reaction_once_per_turn_and_channels_spells_that_are_not_touch()
    {
        var s = await ScenarioAsync();
        var hero = await OwnerAsync(s, "warlock", "familiar");
        var feature = hero.CompanionFeature!;
        Assert.Equal(("beforeOrAfterOwner", "ownerActionForReactionAttack", true), (feature.Turn, feature.Command!.Cost, feature.Command.OncePerTurn));
        Assert.Equal((true, "Texto de ejemplo: lanzas a través del familiar."), (feature.SpellChannel!.ExcludeTouch, feature.SpellChannel.Text));
        Assert.Empty(feature.SharedPerRound);
        Assert.Null(feature.WithoutOrders);
        Assert.DoesNotContain(hero.Resources, r => r.Key?.StartsWith("companion.", StringComparison.Ordinal) == true);
        Assert.Equal(HttpStatusCode.OK, (await AddAsync(s, hero.Id, "cat", "Brizna")).StatusCode);
    }

    [Fact]
    public async Task A_cohort_acts_on_the_captain_turn_for_a_bonus_action_and_alone_only_while_the_captain_is_incapacitated()
    {
        var s = await ScenarioAsync();
        var hero = await OwnerAsync(s, "fighter", "mesnada");
        var feature = hero.CompanionFeature!;
        Assert.Equal(("ownerTurn", "bonusAction", false), (feature.Turn, feature.Command!.Cost, feature.Command.OncePerTurn));
        Assert.Equal(["ownerIncapacitated", "ownerAbsent"], feature.WithoutOrders!.When);
        Assert.False(feature.WithoutOrders.Active);
        Assert.Null(feature.SpellChannel);
        Assert.Equal(HttpStatusCode.OK, (await AddAsync(s, hero.Id, "guard", "Brunilda")).StatusCode);

        await OkAsync(s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/combat", new { conditions = new[] { new { index = "unconscious" } } }));
        Assert.True((await s.Player.GetCharacterAsync(hero.Id)).CompanionFeature!.WithoutOrders!.Active);
    }

    [Theory]
    [InlineData("turn", "\"siempre\"", "companion.turn")]
    [InlineData("command", "{\"cost\":\"gratis\"}", "companion.command.cost")]
    [InlineData("command", "{\"oncePerTurn\":true}", "companion.command.cost")]
    [InlineData("sharedPerRound", "[{\"key\":\"reaccion\",\"label\":\"R\",\"count\":0}]", "companion.sharedPerRound[0].count")]
    [InlineData("sharedPerRound", "[{\"key\":\"reaccion\",\"label\":\"R\"},{\"key\":\"reaccion\",\"label\":\"S\"}]", "companion.sharedPerRound[1].key")]
    [InlineData("sharedPerRound", "[{\"key\":\"Reacción\",\"label\":\"R\"}]", "companion.sharedPerRound[0].key")]
    [InlineData("sharedPerRound", "[{\"key\":\"reaccion\"}]", "companion.sharedPerRound[0].label")]
    [InlineData("withoutOrders", "{\"when\":[\"ownerAsleep\"],\"text\":\"x\"}", "companion.withoutOrders.when[0]")]
    [InlineData("withoutOrders", "{\"when\":[],\"text\":\"x\"}", "companion.withoutOrders.when")]
    [InlineData("withoutOrders", "{\"when\":[\"ownerAbsent\"]}", "companion.withoutOrders.text")]
    public async Task Invalid_turn_command_shared_counters_and_orders_are_reported_with_their_path(string field, string value, string path)
    {
        var admin = await factory.CreateAdminClientAsync();
        var thralls = Thralls();
        thralls[field] = JsonNode.Parse(value);
        var pack = JsonNode.Parse(Pack(thralls).ToJsonString().Replace(Id, "vinculo-malo", StringComparison.Ordinal))!;

        var response = await admin.PostAsync(PacksUrl, Json(pack));

        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        Assert.True(body.Contains($"features[0].{path}", StringComparison.Ordinal), body);
    }
}
