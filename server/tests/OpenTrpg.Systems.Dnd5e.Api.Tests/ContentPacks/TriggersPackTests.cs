using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class TriggersPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public class TriggersPackTests(TriggersPackApiFactory factory) : IClassFixture<TriggersPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string Subclass = "susurros-ejemplo-umbra";

    private const string Modifiers = """
        [{"kind":"DamageResistance","target":"necrotic"},
         {"kind":"DamageResistance","target":"cold","condition":{"shield":true}},
         {"kind":"Sense","target":"darkvision","value":{"byLevel":{"1":30,"3":60}}},
         {"kind":"AttacksPerAction","value":2,"condition":{"armor":"None"}}]
        """;

    private const string Triggers = """
        [{"when":{"targetRoll":{"roll":"Save","against":"Spell","natural":{"max":{"byLevel":{"1":1,"3":2}}}}},
          "effects":[{"kind":"AutoFail"},{"kind":"RepeatDamageDice"}]},
         {"when":{"all":[{"targetRoll":{"roll":"Attack","against":"Weapon","natural":{"max":1}}},{"shield":false}]},
          "effects":[{"kind":"ExtraDamage","dice":"1d6+mod:cha"}]},
         {"when":{"all":[{"targetRoll":{"roll":"Save","against":"Any","natural":{"max":1}}},{"shield":true}]},
          "effects":[{"kind":"AutoSucceed"}]}]
        """;

    private const string NaturalWeapons = """
        [{"name":"Zarpa de ejemplo","damage":"1d6","damageType":"slashing","condition":{"armor":"None"}},
         {"name":"Cola de ejemplo","damage":"1d8","damageType":"bludgeoning","condition":{"shield":true}}]
        """;

    private static JsonObject Pack(string modifiers, string triggers, string naturalWeapons) => JsonNode.Parse($$"""
        {"formatVersion":1,"id":"susurros-ejemplo","name":"Susurros de ejemplo","version":"1.0.0",
         "classes":[{"extends":"sorcerer","subclasses":[{"index":"{{Subclass}}","name":"Umbra de ejemplo","description":["Texto de ejemplo."],
           "levels":[{"level":1,"grants":{"naturalWeapons":{{naturalWeapons}}},
             "features":[{"index":"susurros-ejemplo-velo","name":"Velo de ejemplo","description":["Texto de ejemplo."],
               "modifiers":{{modifiers}},"triggers":{{triggers}}}]}]}]}]}
        """)!.AsObject();

    [Fact]
    public async Task Triggers_kinds_and_conditional_natural_weapons_reach_the_sheet()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync($"{PacksUrl}?confirm=true", Json(Pack(Modifiers, Triggers, NaturalWeapons)));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Umbra");

        var first = (await PatchAsync(s, hero.Id, 1)).Sheet;
        var third = await PatchAsync(s, hero.Id, 3);
        var sheet = third.Sheet;

        Assert.Contains(sheet.Resistances, r => (r.DamageType, r.Source, r.Label) == ("necrotic", "feature", "Velo de ejemplo (level 1)"));
        Assert.DoesNotContain(sheet.Resistances, r => r.DamageType == "cold");
        Assert.Equal((30, 60), (first.Senses["darkvision"].Value, sheet.Senses["darkvision"].Value));
        Assert.Equal(60, sheet.Senses["darkvision"].Breakdown.Total);
        Assert.Equal((2, "Velo de ejemplo (level 1)"), (sheet.AttacksPerAction, sheet.AttacksPerActionSource));
        Assert.Equal(2, sheet.Triggers.Count);
        var save = sheet.Triggers[0];
        Assert.Equal(("Velo de ejemplo (level 1)", 2, "Save", "Spell"), (save.Source, save.NaturalMax, save.Roll, save.Against));
        Assert.Equal("the target rolls a natural 1-2 on a saving throw against your spell", save.WhenText);
        Assert.Equal(1, Assert.Single(first.Triggers, t => t.Roll == "Save").NaturalMax);
        Assert.Equal(
            [("AutoFail", "The roll fails automatically", null), ("RepeatDamageDice", "Roll the damage dice again", null)],
            save.Effects.Select(e => (e.Kind, e.Text, e.Dice)).ToList());
        var extra = Assert.Single(sheet.Triggers[1].Effects);
        Assert.Equal(("ExtraDamage", "Extra damage: 1d6+3", "1d6+3"), (extra.Kind, extra.Text, extra.Dice));
        Assert.Contains(third.Combat.Attacks, a => a.Name == "Zarpa de ejemplo");
        Assert.DoesNotContain(third.Combat.Attacks, a => a.Name == "Cola de ejemplo");
    }

    [Theory]
    [InlineData("[{\"kind\":\"DamageResistance\",\"target\":\"sadness\"}]", "[]", "modifiers[0]")]
    [InlineData("[{\"kind\":\"DamageResistance\",\"target\":\"fire\",\"value\":1}]", "[]", "modifiers[0]")]
    [InlineData("[{\"kind\":\"Sense\",\"target\":\"smell\",\"value\":30}]", "[]", "modifiers[0]")]
    [InlineData("[{\"kind\":\"AttacksPerAction\",\"value\":11}]", "[]", "modifiers[0]")]
    [InlineData("[{\"kind\":\"AttacksPerAction\",\"value\":\"prof\"}]", "[]", "modifiers[0].value")]
    [InlineData("[{\"kind\":\"SpeedBonus\",\"value\":5,\"condition\":{\"targetRoll\":{\"roll\":\"Save\",\"against\":\"Spell\",\"natural\":{\"max\":1}}}}]", "[]", "modifiers[0].condition: Condition not allowed")]
    [InlineData("[]", "[{\"when\":{\"shield\":true},\"effects\":[{\"kind\":\"AutoFail\"}]}]", "triggers[0].when: A trigger needs")]
    [InlineData("[]", "[{\"when\":{\"targetRoll\":{\"roll\":\"Save\",\"against\":\"Spell\",\"natural\":{\"max\":20}}},\"effects\":[{\"kind\":\"AutoFail\"}]}]", "triggers[0].when.targetRoll")]
    [InlineData("[]", "[{\"when\":{\"targetRoll\":{\"roll\":\"Save\",\"against\":\"Spell\",\"natural\":{\"max\":1}}},\"effects\":[]}]", "triggers[0].effects")]
    [InlineData("[]", "[{\"when\":{\"targetRoll\":{\"roll\":\"Save\",\"against\":\"Spell\",\"natural\":{\"max\":1}}},\"effects\":[{\"kind\":\"ExtraDamage\"}]}]", "triggers[0].effects[0].dice")]
    [InlineData("[]", "[{\"when\":{\"targetRoll\":{\"roll\":\"Save\",\"against\":\"Spell\",\"natural\":{\"max\":1}}},\"effects\":[{\"kind\":\"AutoFail\",\"dice\":\"1d6\"}]}]", "triggers[0].effects[0].dice")]
    [InlineData("[]", "[{\"when\":{\"all\":[{\"targetRoll\":{\"roll\":\"Save\",\"against\":\"Spell\",\"natural\":{\"max\":1}}},{\"attackRange\":\"Melee\"}]},\"effects\":[{\"kind\":\"AutoFail\"}]}]", "triggers[0].when: Condition not allowed")]
    public async Task Invalid_kinds_and_triggers_are_reported_with_their_path(string modifiers, string triggers, string path)
    {
        var admin = await factory.CreateAdminClientAsync();

        var response = await admin.PostAsync(PacksUrl, Json(Pack(modifiers, triggers, "[]")));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Contains($"levels[0].features[0].{path}", await response.Content.ReadAsStringAsync());
    }

    [Fact]
    public async Task A_natural_weapon_condition_is_checked_on_import()
    {
        var admin = await factory.CreateAdminClientAsync();

        var response = await admin.PostAsync(PacksUrl, Json(Pack("[]", "[]", """[{"name":"Zarpa","damage":"1d6","damageType":"slashing","condition":{"attackRange":"Melee"}}]""")));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Contains("levels[0].grants.naturalWeapons[0].condition", await response.Content.ReadAsStringAsync());
    }

    private static StringContent Json(JsonObject pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<CharacterDetailDto> PatchAsync(CampaignScenario s, Guid id, int level)
    {
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new
        {
            classes = new[] { new { classIndex = "sorcerer", subclassIndex = Subclass, level } },
            baseAbilities = new { str = 8, dex = 14, con = 14, @int = 10, wis = 10, cha = 16 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
