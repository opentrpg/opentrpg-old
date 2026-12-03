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
    public async Task Starter_feat_is_an_optional_level_one_choice_when_the_campaign_enables_it()
    {
        var s = await ScenarioAsync();
        var rulesUrl = $"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/rules";
        var rules = await GetAsync<CampaignRulesDto>(s.Player.Client, rulesUrl);
        var starterRule = new { optionalRules = new[] { new { index = I("dotes-iniciales"), enabled = true } } };
        Assert.Contains(rules!.OptionalRules, r => r is { Kind: "starterFeats", Enabled: false });
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.PutAsJsonAsync(rulesUrl, starterRule)).StatusCode);

        var draft = await OriginDraftAsync(s, "human", null, "barbarian", 1);
        var starter = new { key = "campaign.starterFeat", selected = new { feat = I("chispa-temprana") } };
        Assert.DoesNotContain((await GetAsync<OriginChoicesDto>(s.Player.Client, OriginUrl(draft.Id))).Choices, c => c.Key == "campaign.starterFeat");
        var refused = await s.Player.Client.PutAsJsonAsync(OriginUrl(draft.Id), new { choices = new object[] { starter } });
        Assert.Equal(HttpStatusCode.BadRequest, refused.StatusCode);
        Assert.Equal("starter-feat-not-allowed", (await refused.ReadProblemAsync()).GetProperty("code").GetString());

        var enabled = await s.Dm.Client.PutAsJsonAsync(rulesUrl, starterRule);
        var enabledRules = (await enabled.Content.ReadFromJsonAsync<CampaignRulesDto>())!;
        Assert.Contains(enabledRules.OptionalRules, r => r is { Kind: "starterFeats", Enabled: true });

        var choices = await GetAsync<OriginChoicesDto>(s.Player.Client, OriginUrl(draft.Id));
        var choice = choices.Choices.Single(c => c.Key == "campaign.starterFeat");
        Assert.Equal(("Starter feat", "Feat", "campaign", 0), (choice.Name, choice.Kind, choice.Source, choice.Required));
        Assert.Equal([I("chispa-temprana")], choice.Options.Select(o => o.Index).ToList());
        Assert.True(choices.Complete);

        var saved = await s.Player.Client.PutAsJsonAsync(OriginUrl(draft.Id), new { choices = new object[] { starter } });
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
        var hero = await s.Player.GetCharacterAsync(draft.Id);
        Assert.Contains(hero.Proficiencies, p => p is { Type: "Skill", Key: "perception" });
        Assert.Contains(hero.Feats, f => f.Index == I("chispa-temprana"));

        var veteran = await OriginDraftAsync(s, "human", null, "barbarian", 2);
        Assert.DoesNotContain((await GetAsync<OriginChoicesDto>(s.Player.Client, OriginUrl(veteran.Id))).Choices, c => c.Key == "campaign.starterFeat");
        var late = await s.Player.Client.PutAsJsonAsync(OriginUrl(veteran.Id), new { choices = new object[] { starter } });
        Assert.Equal("starter-feat-not-allowed", (await late.ReadProblemAsync()).GetProperty("code").GetString());

        var other = await factory.CreateCampaignScenarioAsync();
        var otherRules = await GetAsync<CampaignRulesDto>(other.Dm.Client, $"/api/v1/systems/dnd5e/campaigns/{other.CampaignId}/rules");
        Assert.DoesNotContain(otherRules.OptionalRules, r => r.Kind == "starterFeats");
    }

    [Fact]
    public async Task A_hit_point_caster_has_no_slots_and_pays_each_spell_with_a_use_and_hit_points()
    {
        var s = await ScenarioAsync();
        var penitent = I("penitente");
        var hero = await DraftAsync(s, penitent, 1, new { str = 10, dex = 12, con = 14, @int = 10, wis = 16, cha = 8 });
        var casting = hero.Sheet.Spellcasting.Single(c => c.ClassIndex == penitent);
        Assert.Equal(("hitPoints", 1, 3, I("plegarias")), (casting.Progression, casting.MaxSpellLevel, casting.PreparedMax, casting.UsesResource));
        Assert.Equal([5], casting.HitPointCost);
        Assert.All(hero.SpellSlots, slot => Assert.Equal(0, slot.Max));
        Assert.Equal(2, hero.Resources.Single(r => r.Key == I("plegarias")).Max);
        Assert.Equal(10, hero.HitPointsCurrent);

        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/class-actions/hit-point-cast";
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(url, new { classIndex = penitent, spellLevel = 2 })).StatusCode);
        var cast = await s.Player.Client.PostAsJsonAsync(url, new { classIndex = penitent, spellLevel = 1 });
        Assert.True(cast.StatusCode == HttpStatusCode.OK, await cast.Content.ReadAsStringAsync());
        var result = (await cast.Content.ReadFromJsonAsync<HitPointCastResultDto>())!;
        Assert.Equal(5, result.HitPointsLost);
        Assert.Equal(5, result.Character.HitPointsCurrent);
        Assert.Equal(1, result.Character.Resources.Single(r => r.Key == I("plegarias")).Used);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsJsonAsync(url, new { classIndex = penitent, spellLevel = 1 })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(url, new { classIndex = penitent, spellLevel = 1 })).StatusCode);

        var veteran = await DraftAsync(s, penitent, 9, new { str = 10, dex = 12, con = 14, @int = 10, wis = 16, cha = 8 });
        var later = veteran.Sheet.Spellcasting.Single(c => c.ClassIndex == penitent);
        Assert.Equal((3, 7), (later.MaxSpellLevel, later.PreparedMax));
        Assert.Equal([5, 10, 20], later.HitPointCost);
    }

    [Fact]
    public async Task Casting_a_spell_of_a_hit_point_caster_pays_with_a_use_and_hit_points()
    {
        var s = await ScenarioAsync();
        var penitent = I("penitente");
        var hero = await DraftAsync(s, penitent, 1, new { str = 10, dex = 12, con = 14, @int = 10, wis = 16, cha = 8 });
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            spells = new[] { new { spellIndex = "cure-wounds", classIndex = penitent, isPrepared = true } },
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());

        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/spells/cure-wounds/cast";
        var cast = await s.Player.Client.PostAsJsonAsync(url, new { level = 1 });
        Assert.True(cast.StatusCode == HttpStatusCode.OK, await cast.Content.ReadAsStringAsync());
        var result = (await cast.Content.ReadFromJsonAsync<SpellCastResultDto>())!;
        Assert.Equal(("hitPoints", 1, 5), (result.Cost, result.SlotLevel, result.HitPointsLost));
        Assert.Equal(5, result.Character.HitPointsCurrent);
        Assert.Equal(1, result.Character.Resources.Single(r => r.Key == I("plegarias")).Used);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(url, new { level = 2 })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsJsonAsync(url, new { level = 1 })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(url, new { level = 1 })).StatusCode);
    }

    [Fact]
    public async Task A_ritual_caster_learns_only_rituals_up_to_its_table_and_spells_it_treats_as_rituals()
    {
        var s = await ScenarioAsync();
        var scribe = I("escriba");
        var hero = await DraftAsync(s, scribe, 1, new { str = 10, dex = 12, con = 14, @int = 16, wis = 12, cha = 8 });
        var casting = hero.Sheet.Spellcasting.Single(c => c.ClassIndex == scribe);
        Assert.Equal(("ritualsOnly", 1, (int?)null), (casting.Progression, casting.MaxSpellLevel, casting.PreparedMax));

        await GrantAsync(s, hero.Id);
        var plan = await PlanAsync(s.Player, hero.Id, scribe);
        var rituals = plan.Choices.Single(c => c.Key == "rituales-2").Options.Select(o => o.Index)
            .Concat((await s.Player.GetCharacterAsync(hero.Id)).Spells.Where(sp => sp.ClassIndex == scribe).Select(sp => sp.SpellIndex))
            .ToList();
        Assert.Contains("detect-magic", rituals);
        Assert.Contains("mage-armor", rituals);
        Assert.DoesNotContain("magic-missile", rituals);
        Assert.DoesNotContain("gentle-repose", rituals);

        var spell = await GetAsync<SpellDetailDto>(s.Player.Client, $"{CatalogUrl}/spells/mage-armor");
        Assert.Equal([scribe], spell.RitualForClasses);
    }

    [Fact]
    public async Task A_subclass_may_cast_with_pact_magic_or_its_own_table()
    {
        var s = await ScenarioAsync();
        var smith = I("forjador");
        var scores = new { str = 14, dex = 12, con = 14, @int = 16, wis = 10, cha = 8 };
        var pact = await DraftAsync(s, smith, 3, scores, I("taller-pacto"));
        Assert.Equal(2, pact.Sheet.PactSlotLevel);
        Assert.Equal("pact", pact.Sheet.Spellcasting.Single(c => c.ClassIndex == smith).Progression);
        Assert.All(pact.SpellSlots.Where(slot => slot.Level > 0), slot => Assert.Equal(0, slot.Max));

        var table = await DraftAsync(s, smith, 3, scores, I("taller-tabla"));
        Assert.Null(table.Sheet.PactSlotLevel);
        Assert.Equal(2, table.SpellSlots.Single(slot => slot.Level == 1).Max);
        var seventh = await DraftAsync(s, smith, 7, scores, I("taller-tabla"));
        Assert.Equal((0, 3), (seventh.SpellSlots.FirstOrDefault(slot => slot.Level == 1)?.Max ?? 0, seventh.SpellSlots.Single(slot => slot.Level == 2).Max));
    }

    [Fact]
    public async Task A_subclass_adds_slots_to_a_class_that_only_knows_cantrips()
    {
        var s = await ScenarioAsync();
        var lookout = I("vigia");
        var scores = new { str = 10, dex = 14, con = 14, @int = 16, wis = 10, cha = 8 };
        var novice = await DraftAsync(s, lookout, 1, scores);
        Assert.Equal(0, novice.Sheet.Spellcasting.Single(c => c.ClassIndex == lookout).MaxSpellLevel);

        var tower = await DraftAsync(s, lookout, 3, scores, I("torre-tercio"));
        var casting = tower.Sheet.Spellcasting.Single(c => c.ClassIndex == lookout);
        Assert.Equal(("int", 1, 3), (casting.Ability, casting.MaxSpellLevel, casting.SpellsKnownMax));
        Assert.Equal(2, tower.SpellSlots.Single(slot => slot.Level == 1).Max);
    }

    [Fact]
    public async Task Casting_without_slots_and_subclass_tables_are_validated()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed(Build(), "vacio-malo-h01");
        var classes = pack["classes"]!.AsArray();
        var penitent = classes.Single(c => c!["index"]!.GetValue<string>() == "vacio-malo-h01-penitente")!;
        penitent["spellcasting"]!.AsObject().Remove("maxSpellLevel");
        penitent["spellcasting"]!["usesResource"] = "vacio-malo-h01-inexistente";
        penitent["spellcasting"]!["preparedFormula"] = "mod:wis+suerte";
        var smith = classes.Single(c => c!["index"]!.GetValue<string>() == "vacio-malo-h01-forjador")!;
        smith["subclasses"]![1]!["spellcasting"]!.AsObject().Remove("slots");
        var penitentIndex = classes.IndexOf(penitent);
        var smithIndex = classes.IndexOf(smith);

        var errors = await ImportErrorsAsync(admin, pack);

        Assert.Contains(errors, e => e.StartsWith($"classes[{penitentIndex}].spellcasting.maxSpellLevel:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith($"classes[{penitentIndex}].spellcasting.usesResource:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith($"classes[{penitentIndex}].spellcasting.preparedFormula:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith($"classes[{smithIndex}].subclasses[1].spellcasting.slots:", StringComparison.Ordinal));
    }
}
