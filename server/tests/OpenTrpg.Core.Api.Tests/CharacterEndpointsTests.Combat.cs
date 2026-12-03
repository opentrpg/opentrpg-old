using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Core.Api.Tests;

public partial class CharacterEndpointsTests
{
    [Fact]
    public async Task Combat_update_restores_the_concentration_a_damage_ended_in_one_write()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Concentrada" });
        await PatchSheetAsync(s.Player, character.Id, Wizard5);
        await ActivateAsync(s.Dm, character.Id);
        var before = await PatchCombatAsync(s.Player, character.Id, new { hitPointsCurrent = 6, temporaryHitPoints = 2 });
        await PostAsync(s.Player, $"{Dnd5eCharacterUrl(character.Id)}/concentration", new { spellIndex = "shield" });

        var damage = await s.Player.Client.PostAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/damage", new { amount = 20 });
        Assert.Equal(HttpStatusCode.OK, damage.StatusCode);
        var down = await GetDetailAsync(s.Player, character.Id);
        Assert.Equal((0, 0, (string?)null), (down.HitPointsCurrent, down.TemporaryHitPoints, down.ConcentratingOnSpellIndex));

        var undone = await PatchCombatAsync(s.Player, character.Id, new
        {
            hitPointsCurrent = before.HitPointsCurrent,
            temporaryHitPoints = before.TemporaryHitPoints,
            concentratingOnSpellIndex = "shield",
        });

        Assert.Equal((6, 2, "shield"), (undone.HitPointsCurrent, undone.TemporaryHitPoints, undone.ConcentratingOnSpellIndex));
        var atZero = await s.Player.Client.PatchAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/combat", new { hitPointsCurrent = 0, concentratingOnSpellIndex = "shield" });
        var unknown = await s.Player.Client.PatchAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/combat", new { concentratingOnSpellIndex = "no-existe" });
        Assert.Equal(HttpStatusCode.BadRequest, atZero.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, unknown.StatusCode);
    }

    [Fact]
    public async Task Short_rest_spends_hit_dice()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Guerrero" });
        await PatchSheetAsync(s.Player, character.Id, new { classes = new[] { new { classIndex = "fighter", level = 3 } } });
        await ActivateAsync(s.Dm, character.Id);
        await PatchCombatAsync(s.Player, character.Id, new { hitPointsCurrent = 1 });

        var rested = await PostAsync(s.Dm, $"{Dnd5eCharacterUrl(character.Id)}/rest/short", new { hitDice = new Dictionary<string, int> { ["fighter"] = 2 } });
        var tooMany = await s.Dm.Client.PostAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/rest/short", new { hitDice = new Dictionary<string, int> { ["fighter"] = 2 } });

        Assert.Equal(2, rested.HitDiceUsed["fighter"]);
        Assert.Equal(1, Assert.Single(rested.Sheet.HitDice).Remaining);
        Assert.InRange(rested.HitPointsCurrent, 3, 21);
        Assert.Equal(HttpStatusCode.BadRequest, tooMany.StatusCode);
    }

    [Fact]
    public async Task Combat_update_sets_conditions_and_inspiration()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Envenenado" });

        var updated = await PatchCombatAsync(s.Dm, character.Id, new { conditions = new[] { new { index = "poisoned", note = "1 hora" } }, inspiration = true });

        var condition = Assert.Single(updated.Conditions);
        Assert.Equal("poisoned", condition.Index);
        Assert.Equal("1 hora", condition.Note);
        Assert.True(updated.Inspiration);
        var other = await factory.CreateSignedInUserAsync();
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var forbidden = await other.Client.PatchAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/combat", new { inspiration = false });
        Assert.Equal(HttpStatusCode.Forbidden, forbidden.StatusCode);
    }

    [Fact]
    public async Task Manual_resources_can_be_added_spent_and_deleted_but_auto_ones_cannot_be_deleted()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Monje" });
        var monk = await PatchSheetAsync(s.Player, character.Id, new { classes = new[] { new { classIndex = "monk", level = 4 } } });
        var ki = Assert.Single(monk.Resources, r => r.Key == "ki");

        var created = await s.Player.Client.PostAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/resources", new { name = "Varita", max = 7, recharge = "Dawn" });
        Assert.Equal(HttpStatusCode.Created, created.StatusCode);
        var wand = (await created.Content.ReadFromJsonAsync<CharacterResourceDto>())!;
        Assert.False(wand.IsAuto);

        var spent = await PostAsync(s.Player, $"{Dnd5eCharacterUrl(character.Id)}/resources/{wand.Id}/spend", new { amount = 7 });
        Assert.Equal(7, Assert.Single(spent.Resources, r => r.Id == wand.Id).Used);
        var overspend = await s.Player.Client.PostAsync($"{Dnd5eCharacterUrl(character.Id)}/resources/{wand.Id}/spend", null);
        Assert.Equal(HttpStatusCode.BadRequest, overspend.StatusCode);
        var restored = await PostAsync(s.Player, $"{Dnd5eCharacterUrl(character.Id)}/resources/{wand.Id}/restore", new { amount = 2 });
        Assert.Equal(5, Assert.Single(restored.Resources, r => r.Id == wand.Id).Used);

        var badRecharge = await s.Player.Client.PostAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/resources", new { name = "X", max = 1, recharge = "Weekly" });
        Assert.Equal(HttpStatusCode.BadRequest, badRecharge.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.DeleteAsync($"{Dnd5eCharacterUrl(character.Id)}/resources/{ki.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await s.Player.Client.DeleteAsync($"{Dnd5eCharacterUrl(character.Id)}/resources/{wand.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Player.Client.PostAsync($"{Dnd5eCharacterUrl(character.Id)}/resources/{wand.Id}/spend", null)).StatusCode);
    }

    [Fact]
    public async Task Only_a_dm_restores_an_auto_class_resource()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Monje" });
        var monk = await PatchSheetAsync(s.Player, character.Id, new { classes = new[] { new { classIndex = "monk", level = 4 } } });
        var ki = Assert.Single(monk.Resources, r => r.Key == "ki");
        Assert.True(ki.IsAuto);
        await PostAsync(s.Player, $"{Dnd5eCharacterUrl(character.Id)}/resources/{ki.Id}/spend", new { amount = 2 });

        var forbidden = await s.Player.Client.PostAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/resources/{ki.Id}/restore", new { amount = 1 });
        var restored = await PostAsync(s.Dm, $"{Dnd5eCharacterUrl(character.Id)}/resources/{ki.Id}/restore", new { amount = 1 });
        var byOwner = await PostAsync(s.Owner, $"{Dnd5eCharacterUrl(character.Id)}/resources/{ki.Id}/restore", new { amount = 1 });

        Assert.Equal(HttpStatusCode.Forbidden, forbidden.StatusCode);
        Assert.Equal(1, Assert.Single(restored.Resources, r => r.Id == ki.Id).Used);
        Assert.Equal(0, Assert.Single(byOwner.Resources, r => r.Id == ki.Id).Used);
    }

    [Fact]
    public async Task A_player_restores_sorcery_points_with_font_of_magic()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Hechicera" });
        var sorcerer = await PatchSheetAsync(s.Player, character.Id, new { classes = new[] { new { classIndex = "sorcerer", level = 3 } } });
        var points = Assert.Single(sorcerer.Resources, r => r.Key == "sorcery-points");
        Assert.True(points.IsAuto);
        await PostAsync(s.Player, $"{Dnd5eCharacterUrl(character.Id)}/resources/{points.Id}/spend", new { amount = 3 });

        var restored = await PostAsync(s.Player, $"{Dnd5eCharacterUrl(character.Id)}/resources/{points.Id}/restore", new { amount = 2 });

        Assert.Equal(1, Assert.Single(restored.Resources, r => r.Id == points.Id).Used);
    }

    [Fact]
    public async Task Without_optional_rules_inspiration_is_one_point_and_desperation_does_not_exist()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Inspirada" });

        var given = await PatchCombatAsync(s.Dm, character.Id, new { inspirationPoints = 1 });
        Assert.Equal((1, true, 1, null, null), (given.InspirationPoints, given.Inspiration, given.InspirationMax, given.DesperationPoints, given.DesperationMax));
        var stacked = await s.Dm.Client.PatchAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/combat", new { inspirationPoints = 2 });
        var desperation = await s.Dm.Client.PatchAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/combat", new { desperationPoints = 1 });
        Assert.Equal((HttpStatusCode.BadRequest, HttpStatusCode.BadRequest), (stacked.StatusCode, desperation.StatusCode));

        var gain = await s.Player.Client.PatchAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/combat", new { inspirationPoints = 1 });
        Assert.Equal(HttpStatusCode.OK, gain.StatusCode);
        var spent = await PatchCombatAsync(s.Player, character.Id, new { inspiration = false });
        Assert.Equal((0, false), (spent.InspirationPoints, spent.Inspiration));
        var regain = await s.Player.Client.PatchAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/combat", new { inspirationPoints = 1 });
        Assert.Equal(HttpStatusCode.Forbidden, regain.StatusCode);
    }
}
