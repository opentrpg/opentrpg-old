using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class SubclassSpellcastingPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class SubclassSpellcastingPackTests(SubclassSpellcastingPackApiFactory factory) : IClassFixture<SubclassSpellcastingPackApiFactory>
{
    [Fact]
    public async Task A_fighter_with_the_subclass_casts_as_a_third_caster_from_level_3()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Centinela");

        var second = await PatchAsync(s, hero.Id, [("fighter", null, 2)]);
        Assert.Empty(second.Sheet.Spellcasting);
        Assert.All(second.SpellSlots, slot => Assert.Equal(0, slot.Max));

        var third = await PatchAsync(s, hero.Id, [("fighter", Subclass, 3)]);
        var casting = Assert.Single(third.Sheet.Spellcasting);
        Assert.Equal(("fighter", "int", 12, 4, (int?)null), (casting.ClassIndex, casting.Ability, casting.SaveDc, casting.AttackBonus, casting.PreparedMax));
        Assert.Equal((3, 2), (casting.SpellsKnownMax, casting.CantripsKnownMax));
        Assert.Contains(third.Sheet.Breakdowns["spellSaveDc.fighter"].Parts, p => p is { Source: "ability", Label: "Intelligence", Value: 2 });
        Assert.Contains(third.Sheet.Breakdowns["spellAttackBonus.fighter"].Parts, p => p is { Source: "ability", Label: "Intelligence", Value: 2 });
        Assert.Equal(2, MaxSlots(third, 1));
        Assert.Equal(0, MaxSlots(third, 2));

        var tenth = await PatchAsync(s, hero.Id, [("fighter", Subclass, 10)]);
        Assert.Equal((4, 3), (MaxSlots(tenth, 1), MaxSlots(tenth, 2)));
        Assert.Equal((5, 3), (tenth.Sheet.Spellcasting[0].SpellsKnownMax, tenth.Sheet.Spellcasting[0].CantripsKnownMax));

        var multiclass = await PatchAsync(s, hero.Id, [("fighter", Subclass, 3), ("wizard", null, 1)]);
        Assert.Equal(["fighter", "wizard"], multiclass.Sheet.Spellcasting.Select(c => c.ClassIndex));
        Assert.Equal(3, MaxSlots(multiclass, 1));

        var champion = await PatchAsync(s, hero.Id, [("fighter", "champion", 10)]);
        Assert.Empty(champion.Sheet.Spellcasting);
    }

    [Fact]
    public async Task The_planner_uses_the_known_tables_and_the_school_filter()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Aprendiz");
        await PatchAsync(s, hero.Id, [("fighter", null, 2)], player: true);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        await GrantAsync(s, hero.Id);

        var plan3 = await PlanAsync(s.Player, hero.Id);
        var cantrips = Assert.Single(plan3.Choices, c => c.SubclassIndex == Subclass && c.Kind == "CantripsKnown");
        Assert.Equal(2, cantrips.Choose);
        Assert.Contains(cantrips.Options, o => o.Index == "fire-bolt" && o.Eligible);
        var spells3 = Assert.Single(plan3.Choices, c => c.SubclassIndex == Subclass && c.Kind == "SpellsKnown");
        Assert.Equal(3, spells3.Choose);
        Assert.All(spells3.Options, o => Assert.Equal(1, o.SpellLevel));
        Assert.True(spells3.Options.Single(o => o.Index == "charm-person").Eligible);

        var veteran = await s.Player.CreateCharacterAsync(s.CampaignId, "Veterano");
        await PatchAsync(s, veteran.Id, [("fighter", Subclass, 3)], player: true);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(veteran.Id)).StatusCode);
        await GrantAsync(s, veteran.Id);
        var plan4 = await PlanAsync(s.Player, veteran.Id);
        var spells4 = Assert.Single(plan4.Choices, c => c.Kind == "SpellsKnown");
        Assert.Equal((1, 1), (spells4.Choose, spells4.Required));
        Assert.True(spells4.Options.Single(o => o.Index == "magic-missile").Eligible);
        Assert.True(spells4.Options.Single(o => o.Index == "shield").Eligible);
        var charm = spells4.Options.Single(o => o.Index == "charm-person");
        Assert.False(charm.Eligible);
        Assert.Equal(SchoolsReason, charm.Reason);
        Assert.All(spells4.Options, o => Assert.Equal(1, o.SpellLevel));

        var casting = plan4.Spellcasting!;
        Assert.Equal(("fighter", "int", 4, 1), (casting.ClassIndex, casting.Ability, casting.SpellsKnown!.Value, casting.MaxSpellLevel));
        Assert.Equal(3, casting.SpellSlots[0]);

        object Body(string spell) => new
        {
            hitPointsRolled = 6,
            choices = new object[]
            {
                new { key = "asi", selected = new { asi = new { str = 2 } } },
                new { key = "conjuros", selected = new[] { spell } },

                new { key = "trucos", selected = new[] { "fire-bolt", "light" } },
            },
        };
        var refused = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(veteran.Id)}/level-up", Body("charm-person"));
        Assert.Equal(HttpStatusCode.BadRequest, refused.StatusCode);
        Assert.DoesNotContain("Falta", await refused.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        var learned = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(veteran.Id)}/level-up", Body("magic-missile"));
        Assert.True(learned.StatusCode == HttpStatusCode.OK, await learned.Content.ReadAsStringAsync());
        var after = (await learned.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Contains(after.Spells, sp => sp.SpellIndex == "magic-missile" && sp.ClassIndex == "fighter");
        Assert.Equal(4, after.Sheet.Spellcasting.Single().SpellsKnownMax);
    }

    [Fact]
    public async Task Invalid_spellcasting_and_school_filters_are_reported()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Pack();
        pack["id"] = "runas-malas";
        var subclass = pack["classes"]![0]!["subclasses"]![0]!.AsObject();
        subclass["index"] = "runas-malas-x";
        subclass["spellcasting"] = JsonNode.Parse("""{"progression":"quarter","ability":"luck","fromLevel":0,"spellList":"nadie","spellsKnown":{"0":2,"3":-1}}""");
        subclass["levelChoices"] = JsonNode.Parse("""
            [
              {"level":3,"key":"conjuros","name":"Conjuros","kind":"SpellsKnown","filter":{"schools":["fire"],"schoolsExceptAt":[21]}},
              {"level":3,"key":"estilos","name":"Estilos","kind":"Language"}
            ]
            """);

        var errors = await ImportErrorsAsync(admin, pack);

        var prefix = "classes[0].subclasses[0]";
        foreach (var path in new[]
        {
            "spellcasting.progression", "spellcasting.ability", "spellcasting.fromLevel", "spellcasting.spellList",
            "spellcasting.spellsKnown.0", "spellcasting.spellsKnown.3",
            "levelChoices[0].choose", "levelChoices[0].filter.schools[0]", "levelChoices[0].filter.schoolsExceptAt[0]",
            "levelChoices[1].choose",
        })
        {
            Assert.Contains(errors, e => e.StartsWith($"{prefix}.{path}:", StringComparison.Ordinal));
        }

        var wizard = Pack();
        wizard["id"] = "runas-mago";
        wizard["classes"]![0]!["extends"] = "wizard";
        wizard["classes"]![0]!["subclasses"]![0]!["index"] = "runas-mago-x";
        Assert.Contains(await ImportErrorsAsync(admin, wizard), e => e.StartsWith($"{prefix}.spellcasting:", StringComparison.Ordinal));
    }
}
