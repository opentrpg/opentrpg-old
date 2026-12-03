using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Core.Domain.Catalog;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Xunit.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.SpellPreparation;

public partial class SpellPreparationEndpointsTests
{
    [Fact]
    public async Task A_wizard_prepares_only_from_its_spellbook_and_keeps_the_rest_of_the_book()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        string[] book = ["burning-hands", "detect-magic", "mage-armor", "magic-missile", "shield", "sleep"];
        var wizard = await ActiveAsync(s, "wizard", 1, WizardScores, [("fire-bolt", true), .. book.Select(b => (b, false))]);
        Assert.Equal((true, "Creation"), (wizard.SpellPreparationPending, wizard.SpellPreparationReason));

        var preparation = await GetAsync(s.Player, wizard.Id);

        var c = Assert.Single(preparation.Classes);
        Assert.Equal(4, c.Max);
        Assert.Equal(book, c.Candidates.Select(sp => sp.Index).Order(StringComparer.Ordinal));
        Assert.Equal("Defense", c.Candidates.Single(sp => sp.Index == "shield").Category);
        var notInBook = await PostAsync(s.Player, wizard.Id, Prepare("wizard", "charm-person"));
        Assert.Contains("is not in your spellbook", await DetailAsync(notInBook));

        var prepared = await PrepareAsync(s.Player, wizard.Id, Prepare("wizard", "magic-missile", "shield"));

        Assert.Equal(7, prepared.Spells.Count);
        Assert.Equal(["fire-bolt", "magic-missile", "shield"], prepared.Spells.Where(sp => sp.IsPrepared).Select(sp => sp.SpellIndex).Order(StringComparer.Ordinal));
    }

    [Fact]
    public async Task A_paladin_reaching_level_2_prepares_for_the_first_time()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var paladin = await ActiveAsync(s, "paladin", 1, PaladinScores, []);
        Assert.False(paladin.SpellPreparationPending);
        Assert.Empty((await GetAsync(s.Player, paladin.Id)).Classes);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { paladin.Id } })).StatusCode);

        var levelUpUrl = $"{ItemTestHelpers.Dnd5eCharacterUrl(paladin.Id)}/level-up";
        var plan = (await s.Player.Client.GetFromJsonAsync<LevelUpPlanDto>(levelUpUrl))!;
        var choices = plan.Choices
            .Select(ch => new { key = ch.Key, selected = ch.Options.Where(o => o.Eligible).Take(ch.Required).Select(o => o.Index).ToArray() })
            .ToArray();
        var response = await s.Player.Client.PostAsJsonAsync(levelUpUrl, new { classIndex = "paladin", hitPointsRolled = 6, choices });
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        var leveled = (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;

        Assert.Equal((true, "LevelUp"), (leveled.SpellPreparationPending, leveled.SpellPreparationReason));
        var c = Assert.Single((await GetAsync(s.Player, paladin.Id)).Classes);
        Assert.Equal((3, 1), (c.Max, c.MaxSpellLevel));
        Assert.Contains(c.Candidates, sp => sp.Index == "bless");
    }

    [Fact]
    public async Task A_forced_long_rest_asks_the_preparing_characters_only()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await ActiveAsync(s, "cleric", 1, ClericScores, [("bless", true)]);
        var fighter = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId, "Guerrera");

        var response = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/rest", new { kind = "long" });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var party = (await response.Content.ReadFromJsonAsync<PartyDto>())!;
        Assert.Equal((true, "LongRest"), party.Characters.Where(c => c.Id == cleric.Id).Select(c => (c.SpellPreparationPending, c.SpellPreparationReason)).Single());
        Assert.False(party.Characters.Single(c => c.Id == fighter.Id).SpellPreparationPending);
    }

    [Fact]
    public async Task A_sheet_edit_request_of_the_owner_does_not_change_the_preparation()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await ActiveAsync(s, "cleric", 1, ClericScores, [("bless", true), ("cure-wounds", false)]);

        var patch = await s.Player.Client.PatchAsJsonAsync(
            $"{ItemTestHelpers.Dnd5eCharacterUrl(cleric.Id)}/sheet",
            new { spells = new[] { new { spellIndex = "bless", classIndex = "cleric", isPrepared = false }, new { spellIndex = "cure-wounds", classIndex = "cleric", isPrepared = true } } });
        Assert.Equal(HttpStatusCode.Accepted, patch.StatusCode);
        var request = (await patch.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
        await s.Dm.ApproveAsync(request.Id);

        var after = await s.Player.GetCharacterAsync(cleric.Id);
        Assert.Equal([("bless", true), ("cure-wounds", false)], after.Spells.Select(sp => (sp.SpellIndex, sp.IsPrepared)).OrderBy(sp => sp.SpellIndex));
    }
}
