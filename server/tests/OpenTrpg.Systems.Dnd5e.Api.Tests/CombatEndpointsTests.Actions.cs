using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public partial class CombatEndpointsTests
{
    [Fact]
    public async Task Casting_spends_a_slot_of_the_chosen_level_and_nothing_for_rituals_or_cantrips()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var wizard = await SetupAsync(s.Player, s.CampaignId, "wizard", 5, new { str = 8, dex = 14, con = 12, @int = 18, wis = 10, cha = 10 });
        await PatchSheetAsync(s.Player, wizard.Id, new
        {
            spells = new[]
            {
                new { spellIndex = "fire-bolt", classIndex = "wizard", isPrepared = true },
                new { spellIndex = "magic-missile", classIndex = "wizard", isPrepared = true },
                new { spellIndex = "detect-magic", classIndex = "wizard", isPrepared = true },
            },
        });

        var upcast = await CastAsync(s.Player, wizard.Id, "magic-missile", new { level = 2 });
        Assert.Equal(("slot", 2), (upcast.Cost, upcast.SlotLevel));
        Assert.Equal([(1, 0), (2, 1), (3, 0)], upcast.Character.Combat.SpellSlots.Select(x => (x.Level, x.Used)));

        var ritual = await CastAsync(s.Player, wizard.Id, "detect-magic", new { ritual = true });
        Assert.Equal("ritual", ritual.Cost);
        var cantrip = await CastAsync(s.Player, wizard.Id, "fire-bolt", null);
        Assert.Equal(("cantrip", (int?)null), (cantrip.Cost, cantrip.SlotLevel));
        Assert.Equal([(1, 0), (2, 1), (3, 0)], cantrip.Character.Combat.SpellSlots.Select(x => (x.Level, x.Used)));

        Assert.Equal(1, (await CastAsync(s.Player, wizard.Id, "magic-missile", null)).SlotLevel);
        await CastAsync(s.Player, wizard.Id, "magic-missile", new { level = 3 });
        await CastAsync(s.Player, wizard.Id, "magic-missile", new { level = 3 });

        var url = CastUrl(wizard.Id, "magic-missile");
        var empty = await s.Player.Client.PostAsJsonAsync(url, new { level = 3 });
        Assert.Equal(HttpStatusCode.BadRequest, empty.StatusCode);
        Assert.Contains("No level 3 slots left.", await empty.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(url, new { ritual = true })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(CastUrl(wizard.Id, "fireball"), new { level = 3 })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(url, new { level = 12 })).StatusCode);
    }

    [Fact]
    public async Task A_warlock_casts_with_a_pact_slot_of_its_level()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var warlock = await SetupAsync(s.Player, s.CampaignId, "warlock", 3, new { str = 8, dex = 14, con = 12, @int = 10, wis = 10, cha = 16 });
        await PatchSheetAsync(s.Player, warlock.Id, new
        {
            spells = new[] { new { spellIndex = "hellish-rebuke", classIndex = "warlock", isPrepared = true } },
        });

        var cast = await CastAsync(s.Player, warlock.Id, "hellish-rebuke", new { level = 2 });

        Assert.Equal(("pactSlot", 2), (cast.Cost, cast.SlotLevel));
        Assert.Equal(1, cast.Character.Combat.PactSlots!.Used);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsJsonAsync(CastUrl(warlock.Id, "hellish-rebuke"), new { level = 2 })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(CastUrl(warlock.Id, "hellish-rebuke"), new { level = 2 })).StatusCode);
    }

    [Fact]
    public async Task A_warlock_casting_without_a_level_uses_the_pact_slot_level()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var warlock = await SetupAsync(s.Player, s.CampaignId, "warlock", 5, new { str = 8, dex = 14, con = 12, @int = 10, wis = 10, cha = 16 });
        await PatchSheetAsync(s.Player, warlock.Id, new
        {
            spells = new[] { new { spellIndex = "hellish-rebuke", classIndex = "warlock", isPrepared = true } },
        });

        var cast = await CastAsync(s.Player, warlock.Id, "hellish-rebuke", null);

        Assert.Equal(("pactSlot", 3), (cast.Cost, cast.SlotLevel));
        Assert.Equal(1, cast.Character.Combat.PactSlots!.Used);
    }

    [Fact]
    public async Task Unknown_action_is_404_and_other_players_cannot_act()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var character = await SetupAsync(s.Player, s.CampaignId, "barbarian", 1, new { str = 16, dex = 14, con = 16, @int = 8, wis = 10, cha = 10 });

        var unknown = await s.Player.Client.PostAsync(ActionUrl(character.Id, "fireball"), null);
        var asOther = await other.Client.PostAsJsonAsync(PanelUrl(character.Id), new { classIndex = "barbarian", row = "rage" });
        var asOutsider = await s.Outsider.Client.PostAsJsonAsync(PanelUrl(character.Id), new { classIndex = "barbarian", row = "rage" });

        Assert.Equal(HttpStatusCode.NotFound, unknown.StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, asOther.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, asOutsider.StatusCode);
    }
}
