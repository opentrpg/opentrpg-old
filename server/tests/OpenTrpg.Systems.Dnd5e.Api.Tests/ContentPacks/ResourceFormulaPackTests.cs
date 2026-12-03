using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ResourceFormulaPackTests(FeatureResourcePackApiFactory factory) : IClassFixture<FeatureResourcePackApiFactory>
{
    [Fact]
    public async Task Resource_dice_maximum_spend_and_regain_are_formulas()
    {
        var s = await ImportedAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Vigía");
        var third = await LevelAsync(s, hero.Id, 3);

        var pool = Assert.Single(third.Resources, r => r.Key == Pool);
        Assert.Equal((15, "Half", 10, "Keep", (string?)null), (pool.Max, pool.Regain, pool.Spend!.Max, pool.Spend.OnMiss, pool.Dice));
        var strike = Assert.Single(third.Resources, r => r.Key == Strike);
        Assert.Equal(("2d6", "2d6"), (strike.Dice, strike.DiceBreakdown!.Text));
        var die = Assert.Single(third.Resources, r => r.Key == Die);
        Assert.Equal(("1d6", "1"), (die.Dice, die.Regain));

        var fifth = await LevelAsync(s, hero.Id, 5);
        die = Assert.Single(fifth.Resources, r => r.Key == Die);
        Assert.Equal("1d8+3", die.Dice);
        Assert.Equal([("Table by classLevel:fighter (5)", "1d8"), ("Ability", "3")], die.DiceBreakdown!.Parts.Select(p => (p.Label.Replace("Intelligence", "Ability").Replace("Strength", "Ability"), p.Text)));
        Assert.Equal(25, Assert.Single(fifth.Resources, r => r.Key == Pool).Max);
    }

    [Fact]
    public async Task Spending_is_capped_and_a_rest_regains_half_or_the_formula()
    {
        var s = await ImportedAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Vigía");
        var detail = await LevelAsync(s, hero.Id, 3);
        var pool = detail.Resources.Single(r => r.Key == Pool);
        var die = detail.Resources.Single(r => r.Key == Die);

        Assert.Equal(HttpStatusCode.BadRequest, (await SpendAsync(s, hero.Id, pool.Id, 11)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await SpendAsync(s, hero.Id, pool.Id, 10)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await SpendAsync(s, hero.Id, pool.Id, 5)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await SpendAsync(s, hero.Id, die.Id, 3)).StatusCode);

        var rest = await s.Dm.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/rest/short", new { });
        Assert.Equal(HttpStatusCode.OK, rest.StatusCode);
        var rested = (await rest.Content.ReadFromJsonAsync<CharacterDetailDto>(Options))!;
        Assert.Equal(15 - 7, rested.Resources.Single(r => r.Key == Pool).Used);
        Assert.Equal(2, rested.Resources.Single(r => r.Key == Die).Used);
    }

    [Fact]
    public async Task Scaled_tables_set_armor_class_critical_range_and_the_martial_arts_die()
    {
        var s = await ImportedAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Vigía");

        var third = await LevelAsync(s, hero.Id, 3);
        Assert.Equal(17, third.Sheet!.ArmorClass);
        var unarmed = third.Combat.Attacks.Single(a => a.ItemId is null && !a.Natural);
        Assert.Equal((19, "1d6+3"), (unarmed.CriticalRange, unarmed.Damage));

        var tenth = await LevelAsync(s, hero.Id, 10);
        Assert.Equal(19, tenth.Sheet!.ArmorClass);
        unarmed = tenth.Combat.Attacks.Single(a => a.ItemId is null && !a.Natural);
        Assert.Equal((18, "1d8+3"), (unarmed.CriticalRange, unarmed.Damage));
    }

    [Fact]
    public async Task Invalid_formulas_scales_and_tables_are_reported_with_their_path()
    {
        var body = await RejectedAsync(Pack(
        [
            Feature("formula-ejemplo-mal-1", Resource("mal-uno", "Mal", """ "max": "1d6", "dice": "d6", "regain": "Mitad", "spend": { "max": "2d4", "onMiss": "Nunca" } """)),
            Feature("formula-ejemplo-mal-2", Resource("mal-dos", "Mal", """ "max": { "byLevel": { "0": 1 }, "scale": "proficiencyBonus" }, "diceByLevel": { "1000": "1d4" }, "scale": "rank", "spend": { "max": "proficiencyBonus" } """)),
            Feature("formula-ejemplo-mal-3", null, JsonNode.Parse("""[{ "kind": "AbilityBonus", "target": "str", "value": { "byLevel": { "3": 1 } } }, { "kind": "CriticalRange", "value": { "byLevel": { "3": 1 } } }, { "kind": "SpellSaveAutoFail", "value": 6 }, { "kind": "HitPointsMaxBonus", "value": "characterLevel" }]""")!.AsArray()),
        ]));

        foreach (var path in new[]
        {
            "features[0].resource.max", "features[0].resource.dice", "features[0].resource.regain", "features[0].resource.spend.max",
            "features[0].resource.spend.onMiss", "features[1].resource.diceByLevel.1000", "features[1].resource.scale", "features[1].resource.max.scale", "features[1].resource.spend.max",
            "features[2].modifiers[0].value", "features[2].modifiers[1]", "features[2].modifiers[2]", "features[2].modifiers[3].value",
        })
        {
            Assert.Contains(path, body);
        }
    }
}
