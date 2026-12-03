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

[Collection(CatalogCollection.Name)]
public partial class SpellPreparationEndpointsTests(CatalogApiFactory factory, ITestOutputHelper output)
{
    private static readonly object ClericScores = new { str = 10, dex = 12, con = 14, @int = 10, wis = 16, cha = 10 };
    private static readonly object WizardScores = new { str = 8, dex = 14, con = 14, @int = 16, wis = 12, cha = 10 };
    private static readonly object PaladinScores = new { str = 16, dex = 10, con = 14, @int = 8, wis = 10, cha = 14 };

    [Fact]
    public async Task A_new_level_1_cleric_with_Wis_16_must_prepare_up_to_4_spells_of_its_list()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await ActiveAsync(s, "cleric", 1, ClericScores, [("sacred-flame", true)]);

        Assert.True(cleric.SpellPreparationPending);
        Assert.Equal("Creation", cleric.SpellPreparationReason);
        var party = await GetPartyAsync(s.Dm, s.CampaignId);
        Assert.Equal((true, "Creation"), (party.Characters.Single().SpellPreparationPending, party.Characters.Single().SpellPreparationReason));

        var preparation = await GetAsync(s.Player, cleric.Id);

        Assert.True(preparation.Pending);
        Assert.False(preparation.CanKeep);
        var c = Assert.Single(preparation.Classes);
        Assert.Equal(("cleric", "Cleric", 4, 1), (c.ClassIndex, c.ClassName, c.Max, c.MaxSpellLevel));
        s.Player.Client.DefaultRequestHeaders.AcceptLanguage.ParseAdd("es");
        Assert.Equal("Clérigo", Assert.Single((await GetAsync(s.Player, cleric.Id)).Classes).ClassName);
        s.Player.Client.DefaultRequestHeaders.AcceptLanguage.Clear();
        Assert.Empty(c.Prepared);
        Assert.All(c.Candidates, spell => Assert.Equal(1, spell.Level));
        Assert.Contains(c.Candidates, spell => spell.Index == "cure-wounds" && spell.Category == "Healing" && spell.School == "Evocation");
        Assert.Contains(c.Candidates, spell => spell.Index == "bless" && spell.Category == "Buff" && spell.Concentration);
        Assert.DoesNotContain(c.Candidates, spell => spell.Index is "sacred-flame" or "spiritual-weapon" or "magic-missile");

        var tooMany = await PostAsync(s.Player, cleric.Id, Prepare("cleric", "bless", "cure-wounds", "guiding-bolt", "healing-word", "command"));
        Assert.Equal(HttpStatusCode.BadRequest, tooMany.StatusCode);
        Assert.Contains("at most 4", await DetailAsync(tooMany));

        var prepared = await PrepareAsync(s.Player, cleric.Id, Prepare("cleric", "bless", "cure-wounds", "guiding-bolt", "healing-word"));

        Assert.False(prepared.SpellPreparationPending);
        Assert.Null(prepared.SpellPreparationReason);
        Assert.Equal(
            ["bless", "cure-wounds", "guiding-bolt", "healing-word", "sacred-flame"],
            prepared.Spells.Where(sp => sp.IsPrepared).Select(sp => sp.SpellIndex).Order(StringComparer.Ordinal));
        Assert.Equal("Healing", prepared.Spells.Single(sp => sp.SpellIndex == "cure-wounds").Category);
        Assert.Equal("Damage", prepared.Spells.Single(sp => sp.SpellIndex == "sacred-flame").Category);
        Assert.True((await GetAsync(s.Player, cleric.Id)).CanKeep);
    }

    [Fact]
    public async Task Cantrips_always_prepared_spells_and_spells_of_other_lists_are_rejected()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await ActiveAsync(s, "cleric", 1, ClericScores, [("sacred-flame", true)]);
        var domain = await s.Dm.Client.PatchAsJsonAsync(
            $"{ItemTestHelpers.Dnd5eCharacterUrl(cleric.Id)}/sheet",
            new
            {
                spells = new[]
                {
                    new { spellIndex = "sacred-flame", classIndex = "cleric", isPrepared = true, alwaysPrepared = false },
                    new { spellIndex = "bless", classIndex = "cleric", isPrepared = true, alwaysPrepared = true },
                },
            });
        Assert.Equal(HttpStatusCode.OK, domain.StatusCode);
        var c = Assert.Single((await GetAsync(s.Player, cleric.Id)).Classes);
        Assert.Equal(["bless"], c.AlwaysPrepared.Select(sp => sp.Index));
        Assert.DoesNotContain(c.Candidates, sp => sp.Index == "bless");

        var always = await PostAsync(s.Player, cleric.Id, Prepare("cleric", "bless"));
        var cantrip = await PostAsync(s.Player, cleric.Id, Prepare("cleric", "sacred-flame"));
        var otherList = await PostAsync(s.Player, cleric.Id, Prepare("cleric", "magic-missile"));
        var tooHigh = await PostAsync(s.Player, cleric.Id, Prepare("cleric", "spiritual-weapon"));
        var wrongClass = await PostAsync(s.Player, cleric.Id, Prepare("wizard", "magic-missile"));

        Assert.Equal(HttpStatusCode.BadRequest, cantrip.StatusCode);
        Assert.Contains("Cantrips are not prepared", await DetailAsync(cantrip));
        Assert.Contains("is always prepared", await DetailAsync(always));
        Assert.Contains("is not on the Cleric spell list", await DetailAsync(otherList));
        Assert.Contains("you do not have slots of that level yet", await DetailAsync(tooHigh));
        Assert.Equal(HttpStatusCode.BadRequest, wrongClass.StatusCode);
        Assert.True((await s.Player.GetCharacterAsync(cleric.Id)).SpellPreparationPending);
    }

    [Fact]
    public async Task The_owner_cannot_prepare_without_a_pending_preparation_but_the_dm_always_can()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await ActiveAsync(s, "cleric", 1, ClericScores, [("bless", true), ("cure-wounds", true)]);
        Assert.False(cleric.SpellPreparationPending);

        var owner = await PostAsync(s.Player, cleric.Id, Prepare("cleric", "guiding-bolt"));
        var keep = await s.Player.Client.PostAsync($"{Url(cleric.Id)}/keep", null);
        var outsider = await s.Outsider.Client.GetAsync(Url(cleric.Id));

        Assert.Equal(HttpStatusCode.Conflict, owner.StatusCode);
        Assert.Equal("It is not time to prepare spells.", await DetailAsync(owner));
        Assert.Equal(HttpStatusCode.Conflict, keep.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, outsider.StatusCode);

        var byDm = await PrepareAsync(s.Dm, cleric.Id, Prepare("cleric", "guiding-bolt"));

        Assert.Equal(["guiding-bolt"], byDm.Spells.Where(sp => sp.IsPrepared).Select(sp => sp.SpellIndex));
    }

    [Fact]
    public async Task An_approved_long_rest_asks_for_the_preparation_and_keeping_it_clears_the_pending()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await ActiveAsync(s, "cleric", 1, ClericScores, [("bless", true), ("cure-wounds", true)]);
        var rest = await AskRestAsync(s.Player, cleric.Id);

        await ApproveRestAsync(s.Dm, rest.Id);

        var rested = await s.Player.GetCharacterAsync(cleric.Id);
        Assert.Equal((true, "LongRest"), (rested.SpellPreparationPending, rested.SpellPreparationReason));
        var preparation = await GetAsync(s.Player, cleric.Id);
        Assert.Equal(["bless", "cure-wounds"], Assert.Single(preparation.Classes).Prepared);
        Assert.True(preparation.CanKeep);

        var kept = await KeepAsync(s.Player, cleric.Id);

        Assert.False(kept.SpellPreparationPending);
        Assert.Equal(["bless", "cure-wounds"], kept.Spells.Where(sp => sp.IsPrepared).Select(sp => sp.SpellIndex).Order(StringComparer.Ordinal));
    }

    [Fact]
    public async Task Keeping_fails_when_the_maximum_went_down()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await ActiveAsync(s, "cleric", 1, ClericScores, [("bless", true), ("cure-wounds", true), ("guiding-bolt", true)]);
        var lowered = await s.Dm.Client.PatchAsJsonAsync(
            $"{ItemTestHelpers.Dnd5eCharacterUrl(cleric.Id)}/sheet",
            new { baseAbilities = new { str = 10, dex = 12, con = 14, @int = 10, wis = 10, cha = 10 } });
        Assert.Equal(HttpStatusCode.OK, lowered.StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(cleric.Id)}/rest/long", null)).StatusCode);

        var preparation = await GetAsync(s.Player, cleric.Id);
        var keep = await s.Player.Client.PostAsync($"{Url(cleric.Id)}/keep", null);

        Assert.Equal((1, false), (preparation.Classes.Single().Max, preparation.CanKeep));
        Assert.Contains("at most 1", preparation.KeepProblem);
        Assert.Equal(HttpStatusCode.BadRequest, keep.StatusCode);
        Assert.Contains("at most 1 Cleric spells and you have 3", await DetailAsync(keep));
        Assert.True((await s.Player.GetCharacterAsync(cleric.Id)).SpellPreparationPending);

        var prepared = await PrepareAsync(s.Player, cleric.Id, Prepare("cleric", "cure-wounds"));
        Assert.False(prepared.SpellPreparationPending);
    }
}
