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
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks.CreationPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ContentPackCreationTests
{
    [Fact]
    public async Task Options_and_feats_ask_for_their_own_choices_and_options_add_choices_at_later_levels()
    {
        var s = await ScenarioAsync();
        var keeper = I("guardian");
        var choir = I("senal-coro");
        var hero = await DraftAsync(s, keeper, 1, new { str = 14, dex = 12, con = 14, @int = 10, wis = 14, cha = 8 });

        await GrantAsync(s, hero.Id);
        var plan = await PlanAsync(s.Player, hero.Id, keeper);
        var tactic = plan.Choices.Single(c => c.Key == $"{choir}/tactica");
        Assert.Equal(("senales", choir), (tactic.Requires!.ChoiceKey, tactic.Requires.Index));
        Assert.Contains(tactic.Options, o => o.Index == I("tactica-niebla"));
        var skill = plan.Choices.Single(c => c.Key == $"{choir}/habilidad");
        Assert.Equal(["arcana", "stealth"], skill.Options.Select(o => o.Index).Order(StringComparer.Ordinal).ToArray());

        var other = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/level-up", new
        {
            classIndex = keeper,
            hitPointsRolled = 6,
            choices = new object[] { new { key = "senales", selected = new[] { choir } } },
        });
        Assert.Equal(HttpStatusCode.BadRequest, other.StatusCode);

        hero = await ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = keeper,
            hitPointsRolled = 6,
            choices = new object[]
            {
                new { key = "senales", selected = new[] { choir } },
                new { key = $"{choir}/tactica", selected = new[] { I("tactica-oculta") } },
                new { key = $"{choir}/habilidad", selected = new[] { "stealth" } },
            },
        });
        Assert.Contains(hero.Proficiencies, p => p.Type == "Skill" && p.Key.EndsWith("stealth", StringComparison.Ordinal));
        Assert.Contains(hero.Choices, c => c.Key == $"{choir}/tactica" && c.Selected.Single().Index == I("tactica-oculta"));

        await GrantAsync(s, hero.Id);
        var third = await PlanAsync(s.Player, hero.Id, keeper);
        hero = await ApplyAsync(s.Player, hero.Id, new { classIndex = keeper, hitPointsRolled = 6, choices = new[] { new { key = third.Choices.Single(c => c.Kind == "Subclass").Key, selected = new[] { I("orden-llama") } } } });
        await GrantAsync(s, hero.Id);
        var fourth = await PlanAsync(s.Player, hero.Id, keeper);
        var weapon = fourth.Choices.Single(c => c.Key == $"{I("vigia-del-eco")}/arma");
        Assert.Equal("Weapon", weapon.Kind);
        var scythe = Assert.Single(weapon.Options);
        Assert.Equal((I("guadana-doble"), "Guadaña doble"), (scythe.Index, scythe.Name));
        Assert.Equal(["Weapon (exotic melee) · 1d10 slashing", "Properties: two-handed."], scythe.Description);
        Assert.True(Guid.TryParse(scythe.ItemId, out _), $"itemId: {scythe.ItemId}");
        var save = fourth.Choices.Single(c => c.Key == $"{I("vigia-del-eco")}/salvacion");
        Assert.Equal(6, save.Options.Count);
        hero = await ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = keeper,
            hitPointsRolled = 6,
            choices = new object[]
            {
                new { key = "asi", selected = new { feat = I("vigia-del-eco") } },
                new { key = $"{I("vigia-del-eco")}/salvacion", selected = new[] { "wis" } },
                new { key = $"{I("vigia-del-eco")}/arma", selected = new[] { I("guadana-doble") } },
            },
        });
        Assert.Contains(hero.Proficiencies, p => p.Type == "SavingThrow" && p.Key == "wis");
        Assert.Contains(hero.Proficiencies, p => p.Type == "Weapon" && p.Key == I("guadana-doble"));

        await GrantAsync(s, hero.Id);
        var fifth = await PlanAsync(s.Player, hero.Id, keeper);
        var voice = fifth.Choices.Single(c => c.Key == $"{choir}/coro-5");
        Assert.Null(voice.Requires);
        Assert.Equal(1, voice.Required);
    }

    [Fact]
    public async Task Option_choices_reject_levels_unknown_kinds_and_long_keys()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed(Build(), "vacio-malo-h12");
        var choir = pack["optionSets"]![0]!["options"]!.AsArray().Last()!;
        choir["choices"]![0]!["level"] = 3;
        choir["choices"]![1]!["kind"] = "Subclass";
        choir["levelChoices"]![0]!["key"] = new string('k', 90);
        pack["classes"]![0]!["levelChoices"]![0]!["kind"] = "Weapon";

        var errors = await ImportErrorsAsync(admin, pack);
        var all = string.Join("\n", errors);

        Assert.True(errors.Any(e => e.StartsWith("optionSets[0].options[9].choices[0].level:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("optionSets[0].options[9].choices[1].kind:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("optionSets[0].options[9].levelChoices[0].key:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("classes[0].levelChoices[0].kind:", StringComparison.Ordinal)), all);
    }

    [Fact]
    public async Task Heritage_feats_come_from_their_set_and_creation_only_feats_stay_out_of_improvements()
    {
        var s = await ScenarioAsync();
        var draft = await OriginDraftAsync(s, I("medio-vacio"), null, "fighter", 1);
        var choices = await GetAsync<OriginChoicesDto>(s.Player.Client, OriginUrl(draft.Id));
        var heritage = choices.Choices.Single(c => c.Key == "race.feat");
        Assert.Equal([I("herencia-ceniza"), I("herencia-niebla")], heritage.Options.Select(o => o.Index).ToList());

        var saved = await s.Player.Client.PutAsJsonAsync(OriginUrl(draft.Id), new { choices = new object[] { new { key = "race.feat", selected = new { feat = I("herencia-niebla") } } } });
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
        var hero = await s.Player.GetCharacterAsync(draft.Id);
        Assert.Contains(hero.Proficiencies, p => p is { Type: "Skill", Key: "stealth" });
        Assert.Contains(hero.Feats, f => f.Index == I("herencia-niebla"));

        var fighter = await DraftAsync(s, "fighter", 3, new { str = 15, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });
        await GrantAsync(s, fighter.Id);
        var plan = await PlanAsync(s.Player, fighter.Id, "fighter");
        var feats = plan.Choices.Single(c => c.Kind == "AsiOrFeat").Options.Select(o => o.Index).ToList();
        Assert.Contains(I("vigia-del-eco"), feats);
        Assert.DoesNotContain(I("lazo-de-sangre"), feats);
        Assert.DoesNotContain(I("chispa-temprana"), feats);
    }

    [Fact]
    public async Task A_subrace_spell_replaces_the_same_spell_of_the_race()
    {
        var s = await ScenarioAsync();
        var plain = await OriginDraftAsync(s, I("eco"), null, "fighter", 1);
        Assert.DoesNotContain(plain.Spells, sp => sp.SpellIndex == "cure-wounds");

        var early = await OriginDraftAsync(s, I("eco"), I("eco-temprano"), "fighter", 1);
        Assert.Contains(early.Spells, sp => sp is { SpellIndex: "cure-wounds", ClassIndex: "race", AlwaysPrepared: true });
    }

    [Fact]
    public async Task Heritage_sets_and_starter_feats_are_validated()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed(Build(), "vacio-malo-h13");
        pack["races"]![0]!["choices"]!["feats"]!["setId"] = "vacio-malo-h13-inexistente";
        var feats = pack["feats"]!.AsArray();
        feats[^1]!["creationOnly"] = false;

        var errors = await ImportErrorsAsync(admin, pack);

        Assert.Contains(errors, e => e.StartsWith("races[0].choices.feats.setId:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith($"feats[{feats.Count - 1}].creationOnly:", StringComparison.Ordinal));
    }
}
