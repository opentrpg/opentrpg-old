using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks.ResourcesPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ResourcesPackTests
{
    [Fact]
    public async Task Spell_tags_filter_the_compendium_and_the_spell_choices_and_expand_lists()
    {
        var s = await ScenarioAsync();
        var page = await GetAsync<PagedResult<SpellSummaryDto>>(s.Player.Client, $"{CatalogUrl}/spells?tag={I("luz")}&pageSize=100&campaignId={s.CampaignId}");
        Assert.Equal(["light", "magic-missile", I("destello")], page.Items.Select(i => i.Index).Order(StringComparer.Ordinal).ToArray());
        Assert.All(page.Items, i => Assert.Contains(I("luz"), i.Tags));
        Assert.Contains(page.Items.Single(i => i.Index == I("destello")).ExpandedBy, e => e.SubclassIndex == I("lumen"));

        var detail = await GetAsync<SpellDetailDto>(s.Player.Client, $"{CatalogUrl}/spells/light");
        Assert.Equal([I("luz")], detail.Tags);
        var tags = await GetAsync<List<ReferenceEntryDto>>(s.Player.Client, $"{CatalogUrl}/reference/spellTags");
        Assert.Contains(tags, t => t.Index == I("luz") && t.Name == "Luz");

        var hero = await DraftAsync(s, "fighter", 3, FighterScores, I("senda"));
        var plan = await GrantAndPlanAsync(s, hero.Id);
        var choice = plan.Choices.Single(c => c.Key == "chispazo");
        Assert.Equal(["magic-missile", I("destello")], choice.Options.Select(o => o.Index).Order(StringComparer.Ordinal).ToArray());

        var wizard = await DraftAsync(s, "wizard", 3, new { str = 8, dex = 14, con = 12, @int = 16, wis = 12, cha = 10 }, I("lumen"));
        var wizardPlan = await GrantAndPlanAsync(s, wizard.Id, "wizard");
        Assert.Contains(wizardPlan.Choices.Where(c => c.Kind == "SpellbookSpells").SelectMany(c => c.Options), o => o.Index == I("destello"));
    }

    [Fact]
    public async Task The_spellcasting_ability_can_be_overridden_and_is_marked()
    {
        var s = await ScenarioAsync();
        var wizard = await DraftAsync(s, "wizard", 3, new { str = 8, dex = 14, con = 12, @int = 16, wis = 12, cha = 10 });
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(wizard.Id)}/sheet";

        var response = await s.Dm.Client.PatchAsJsonAsync(url, new { overrides = new[] { new { field = "spellcastingAbility.wizard", value = 5, note = "Regla de mesa" } } });
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        var overridden = await s.Player.GetCharacterAsync(wizard.Id);
        var casting = overridden.Sheet.Spellcasting.Single(c => c.ClassIndex == "wizard");
        Assert.Equal(("wis", true, 8 + 2 + 1), (casting.Ability, casting.AbilityOverridden, casting.SaveDc));

        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PatchAsJsonAsync(url, new { overrides = new[] { new { field = "spellcastingAbility.wizard", value = 7 } } })).StatusCode);
    }

    [Fact]
    public async Task Invalid_resources_tags_and_grants_are_reported_with_their_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportAsync(admin);
        var pack = new JsonObject
        {
            ["formatVersion"] = 1,
            ["id"] = "recursos-malos",
            ["name"] = "Recursos malos",
            ["version"] = "1.0.0",
            ["feats"] = new JsonArray(
            new JsonObject
            {
                ["index"] = "recursos-malos-dote",
                ["name"] = "Dote",
                ["resource"] = new JsonObject
                {
                    ["key"] = "recursos-malos-r",
                    ["name"] = "R",
                    ["max"] = new JsonObject { ["byLevel"] = new JsonObject { ["1"] = 1 }, ["min"] = 1 },
                    ["rechargeRoll"] = new JsonObject { ["dice"] = "d7", ["min"] = 1 },
                },
                ["modifiers"] = new JsonArray(new JsonObject { ["kind"] = "ResourceMaxBonus", ["value"] = 1 }),
                ["grants"] = new JsonObject { ["removeSkills"] = new JsonArray("juggling"), ["conditionImmunities"] = new JsonArray(Numb) },
            },
            BadRecharge(1, "Manual", null),
            BadRecharge(2, "LongRest", "Texto"),
            BadRecharge(3, "shortRest", null, new JsonObject { ["5"] = "Custom" }),
            BadTiming(4, "outOfTurn", new JsonArray("OwnAction", "OwnAction")),
            BadTiming(5, "Any", new JsonArray("OwnAction", "AllyAction", "OwnAction")),
            BadTiming(6, "Reaction", new JsonArray("allyAction"))),
            ["spells"] = new JsonArray(new JsonObject
            {
                ["index"] = "recursos-malos-conjuro",
                ["name"] = "Conjuro",
                ["level"] = 1,
                ["school"] = "evocation",
                ["castingTime"] = "1 action",
                ["range"] = "Self",
                ["components"] = new JsonArray("V"),
                ["duration"] = "Instantaneous",
                ["tags"] = new JsonArray("recursos-malos-sin-etiqueta"),
            }),
            ["reference"] = new JsonObject
            {
                ["spellTags"] = new JsonArray(new JsonObject { ["index"] = "recursos-malos-t", ["name"] = "T", ["spells"] = new JsonArray("no-existe") }),
                ["languages"] = new JsonArray(new JsonObject { ["index"] = "recursos-malos-l", ["name"] = "L", ["spells"] = new JsonArray("light") }),
            },
        };

        var errors = await ImportErrorsAsync(admin, pack);
        var all = string.Join("\n", errors);
        foreach (var path in new[]
                 {
                     "feats[0].resource.max.min",
                     "feats[0].resource.rechargeRoll.dice",
                     "feats[0].modifiers[0]",
                     "feats[0].grants.removeSkills[0]",
                     "feats[0].grants.conditionImmunities[0]",
                     "feats[1].resource.recharge",
                     "feats[2].resource.rechargeText",
                     "feats[3].resource.recharge",
                     "feats[3].resource.rechargeText",
                     "feats[4].resource.timing",
                     "feats[4].resource.allows[1]",
                     "feats[5].resource.allows",
                     "feats[6].resource.allows[0]",
                     "spells[0].tags[0]",
                     "reference.spellTags[0].spells[0]",
                     "reference.languages[0].spells",
                 })
        {
            Assert.True(errors.Any(e => e.StartsWith($"{path}:", StringComparison.Ordinal)), $"{path}\n{all}");
        }
    }

    private static JsonObject BadRecharge(int n, string recharge, string? text, JsonObject? byLevel = null) => new()
    {
        ["index"] = $"recursos-malos-dote-{n}",
        ["name"] = $"Dote {n}",
        ["resource"] = new JsonObject
        {
            ["key"] = $"recursos-malos-r{n}",
            ["name"] = $"R{n}",
            ["max"] = 1,
            ["recharge"] = recharge,
            ["rechargeText"] = text,
            ["rechargeByLevel"] = byLevel,
        },
    };

    private static JsonObject BadTiming(int n, string timing, JsonArray allows)
    {
        var feat = BadRecharge(n, "LongRest", null);
        feat["resource"]!["timing"] = timing;
        feat["resource"]!["allows"] = allows;
        return feat;
    }
}
