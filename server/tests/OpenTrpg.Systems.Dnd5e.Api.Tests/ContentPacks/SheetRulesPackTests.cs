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
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks.SheetRulesPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class SheetRulesPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class SheetRulesPackTests(SheetRulesPackApiFactory factory) : IClassFixture<SheetRulesPackApiFactory>
{
    [Fact]
    public async Task Class_features_change_the_sheet_and_explain_every_point()
    {
        var s = await ScenarioAsync();
        var lookout = I("vigia");
        var hero = await DraftAsync(s, lookout, 1, LookoutScores);
        var sheet = hero.Sheet;

        Assert.Equal(15, sheet.ArmorClass);
        Assert.Contains(sheet.Breakdowns["armorClass"].Parts, p => p.Label == "Piel de corteza (level 1)" && p.Value == 10);
        Assert.Equal(sheet.ArmorClass, sheet.Breakdowns["armorClass"].Total);

        Assert.Contains(sheet.Breakdowns["hitPointsMax"].Parts, p => p.Label == "Aguante (level 1): character level" && p.Value == 1);
        Assert.Equal(10 + 2 + 1, sheet.HitPointsMax);

        var dc = Assert.Single(sheet.ClassSaveDcs);
        Assert.Equal((lookout, "CD de ejemplo", "wis", 13), (dc.ClassIndex, dc.Name, dc.Ability, dc.Dc));
        Assert.Equal(13, sheet.Breakdowns[dc.BreakdownKey].Total);
        s.Player.Client.DefaultRequestHeaders.AcceptLanguage.ParseAdd("es");
        Assert.Equal("CD del vigía", Assert.Single((await s.Player.GetCharacterAsync(hero.Id)).Sheet.ClassSaveDcs).Name);
        s.Player.Client.DefaultRequestHeaders.AcceptLanguage.Clear();

        Assert.Equal(15, sheet.PassiveInvestigation);
        Assert.Contains(sheet.Breakdowns["passiveInvestigation"].Parts, p => p.Label == "Ojo certero (level 1)" && p.Value == 5);

        Assert.Equal(22, sheet.AbilityMaxScores["con"]);
        Assert.Equal(20, sheet.AbilityMaxScores["str"]);
        Assert.Equal(4, sheet.DeathSaveFailuresToDie);
        Assert.True(sheet.RecoversAllHitDice);
        Assert.Equal(30, sheet.Speeds["swim"].Value);
        Assert.Equal(20, sheet.Speeds["fly"].Value);
        Assert.Equal(["hover", "only-in-water"], sheet.Speeds["fly"].Tags);
        Assert.Empty(sheet.Speeds["swim"].Tags);
        Assert.False(sheet.Speeds.ContainsKey("climb"));
        Assert.Equal(30, sheet.Breakdowns["speed.swim"].Total);

        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/combat";
        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PatchAsJsonAsync(url, new { deathSaveFailures = 4 })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PatchAsJsonAsync(url, new { deathSaveFailures = 5 })).StatusCode);
    }

    [Fact]
    public async Task Armor_wins_over_the_formula_when_it_is_higher_and_the_formula_needs_no_armor()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, I("vigia"), 1, LookoutScores);
        var armor = await s.Dm.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Splint Armor"), quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, armor.Id, new { equipped = true })).StatusCode);

        var armored = await s.Player.GetCharacterAsync(hero.Id);

        Assert.Equal(17, armored.Sheet.ArmorClass);
        Assert.DoesNotContain(armored.Sheet.Breakdowns["armorClass"].Parts, p => p.Label.StartsWith("Piel de corteza", StringComparison.Ordinal));
    }

    [Fact]
    public async Task Weapon_and_spell_attacks_crit_from_the_lowered_range()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, I("vigia"), 1, LookoutScores);
        var dagger = await s.Dm.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Dagger"), quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, dagger.Id, new { equipped = true })).StatusCode);
        var armed = await s.Player.GetCharacterAsync(hero.Id);
        var attack = armed.Combat.Attacks.Single(a => a.ItemId == dagger.Id);
        Assert.Equal((19, "Ojo certero (level 1)"), (attack.CriticalRange, attack.CriticalRangeSource));

        var sorcerer = await DraftAsync(s, "sorcerer", 1, new { str = 8, dex = 14, con = 14, @int = 10, wis = 10, cha = 16 }, I("chispa"));
        var casting = sorcerer.Sheet.Spellcasting.Single(c => c.ClassIndex == "sorcerer");

        Assert.Equal(13, casting.SaveDc);
        Assert.Equal(14, casting.CantripSaveDc);
        Assert.Equal(2 + 3 + 2, casting.AttackBonus);
        Assert.Contains(sorcerer.Sheet.Breakdowns["spellAttackBonus.sorcerer"].Parts, p => p.Label == "Chispa afilada (level 1)" && p.Value == 2);
        Assert.Contains(sorcerer.Sheet.Breakdowns["spellSaveDc.sorcerer.cantrip"].Parts, p => p.Label == "Chispa afilada (level 1)" && p.Value == 1);
        Assert.Equal(19, casting.CriticalRange);
        Assert.Equal(20, sorcerer.Combat.Attacks.First().CriticalRange);
    }

    [Fact]
    public async Task Power_attack_is_offered_with_proficient_heavy_or_ranged_weapons_only()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(
            s, "sorcerer", 1, new { str = 8, dex = 14, con = 14, @int = 10, wis = 10, cha = 16 }, I("chispa"), weapons: ["simple-weapons"]);
        async Task<Guid> EquipAsync(string name)
        {
            var item = await s.Dm.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync(name), quantity = 1 });
            Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, item.Id, new { equipped = true })).StatusCode);
            return item.Id;
        }

        var crossbow = await EquipAsync("Crossbow, light");
        var greataxe = await EquipAsync("Greataxe");
        var dagger = await EquipAsync("Dagger");
        var attacks = (await s.Player.GetCharacterAsync(hero.Id)).Combat.Attacks;

        var ranged = attacks.Single(a => a.ItemId == crossbow).PowerAttack;
        Assert.NotNull(ranged);
        Assert.Equal((5, 10, "Golpe poderoso (level 1)"), (ranged.AttackPenalty, ranged.DamageBonus, ranged.Source));
        Assert.Null(attacks.Single(a => a.ItemId == greataxe).PowerAttack);
        Assert.Null(attacks.Single(a => a.ItemId == dagger).PowerAttack);
    }

    [Fact]
    public async Task A_race_grants_defenses_size_natural_weapons_and_takes_a_saving_throw_away()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, "fighter", 5, new { str = 14, dex = 16, con = 12, @int = 10, wis = 10, cha = 10 }, race: I("escamado"));
        var sheet = hero.Sheet;

        Assert.Contains(sheet.Resistances, r => (r.DamageType, r.Label) == ("fire", "Escamado"));
        Assert.Equal(("poison", "Escamado"), (Assert.Single(sheet.Immunities).Type, sheet.Immunities[0].Label));
        Assert.Equal("charmed", Assert.Single(sheet.ConditionImmunities).Type);
        Assert.Equal("small", sheet.Size);
        Assert.Equal("str", Assert.Single(sheet.LostSavingThrows).Type);
        Assert.False(sheet.SavingThrows["str"].Proficient);
        Assert.True(sheet.SavingThrows["con"].Proficient);

        var claws = Assert.Single(hero.Combat.Attacks, a => a.Natural);
        Assert.Equal(("Garras de ejemplo", "1d6+3", "slashing"), (claws.Name, claws.Damage, claws.DamageType));
        Assert.Equal("Escamado", claws.Notes);
        Assert.Contains(claws.AttackBreakdown.Parts, p => p.Source == "proficiency");

        var mace = await s.Dm.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Maza doble de ejemplo"), quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, mace.Id, new { equipped = true })).StatusCode);
        var armed = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Contains("Disadvantage: heavy weapon and small size.", armed.Combat.Attacks.First(a => a.ItemId == mace.Id).Warnings);
    }

    [Fact]
    public async Task A_starter_feat_asks_which_saving_throw_is_lost()
    {
        var s = await ScenarioAsync();
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PutAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/rules", new { optionalRules = new[] { new { index = $"{SheetRulesPack.Id}-dotes-iniciales", enabled = true } } })).StatusCode);
        var draft = await s.Player.CreateCharacterAsync(s.CampaignId, "Renuncia");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(draft.Id)}/sheet", new
        {
            raceIndex = "human",
            classes = new[] { new { classIndex = "fighter", level = 1 } },
            baseAbilities = new { str = 14, dex = 12, con = 14, @int = 10, wis = 12, cha = 10 },
            applyRacialBonuses = false,
            proficiencies = Saves("fighter"),
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(draft.Id)}/origin-choices";

        var choices = await GetAsync<OriginChoicesDto>(s.Player.Client, url);
        var feat = choices.Choices.Single(c => c.Key == "campaign.starterFeat").Options.Single(o => o.Index == I("renuncia"));
        Assert.Equal((1, -1), (feat.RemoveSavingThrows!.Choose, feat.SkillChoicesDelta));
        Assert.Equal(["str", "con"], feat.RemoveSavingThrows.From);

        var missing = await s.Player.Client.PutAsJsonAsync(url, new { choices = new object[] { new { key = "campaign.starterFeat", selected = new { feat = I("renuncia") } } } });
        Assert.Equal(HttpStatusCode.BadRequest, missing.StatusCode);
        var wrong = await s.Player.Client.PutAsJsonAsync(url, new { choices = new object[] { new { key = "campaign.starterFeat", selected = new { feat = I("renuncia"), removedSavingThrows = new[] { "wis" } } } } });
        Assert.Equal(HttpStatusCode.BadRequest, wrong.StatusCode);

        var saved = await s.Player.Client.PutAsJsonAsync(url, new { choices = new object[] { new { key = "campaign.starterFeat", selected = new { feat = I("renuncia"), removedSavingThrows = new[] { "con" } } } } });
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
        var answered = (await saved.Content.ReadFromJsonAsync<OriginChoicesDto>())!.Choices.Single(c => c.Key == "campaign.starterFeat");
        Assert.Equal(["con"], answered.RemovedSavingThrows);

        var hero = await s.Player.GetCharacterAsync(draft.Id);
        Assert.False(hero.Sheet.SavingThrows["con"].Proficient);
        Assert.True(hero.Sheet.SavingThrows["str"].Proficient);
        Assert.Equal("Renuncia de ejemplo (starting feat)", Assert.Single(hero.Sheet.LostSavingThrows).Label);
        Assert.Contains(hero.Sheet.Resistances, r => r.DamageType == "cold");
    }
}
