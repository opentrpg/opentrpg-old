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
    public async Task Rage_spends_a_use_and_is_rejected_for_other_classes()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var barbarian = await SetupAsync(s.Player, s.CampaignId, "barbarian", 1, new { str = 16, dex = 14, con = 16, @int = 8, wis = 10, cha = 10 });
        var fighter = await SetupAsync(s.Player, s.CampaignId, "fighter", 1, new { str = 16, dex = 14, con = 16, @int = 8, wis = 10, cha = 10 });

        var detail = await ActionAsync<CharacterDetailDto>(s.Dm, barbarian.Id, "rage");
        var wrongClass = await s.Player.Client.PostAsync(ActionUrl(fighter.Id, "rage"), null);

        Assert.Equal(1, detail.Resources.Single(r => r.Key == "rage").Used);
        var data = (JsonElement)Assert.Single(detail.Combat.ClassPanels).Data;
        Assert.Equal(1, data.GetProperty("rageUses").GetProperty("used").GetInt32());
        Assert.Equal(HttpStatusCode.BadRequest, wrongClass.StatusCode);
    }

    [Fact]
    public async Task Divine_smite_at_1st_level_returns_2d8_and_spends_the_slot()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, "paladin", 2, new { str = 16, dex = 10, con = 14, @int = 8, wis = 10, cha = 14 });

        var result = await ActionAsync<DivineSmiteResultDto>(s.Player, character.Id, "divine-smite", new { slotLevel = 1 });

        Assert.Equal("2d8", result.DamageDice);
        Assert.Equal((1, 2, 1), result.Character.Combat.SpellSlots.Select(x => (x.Level, x.Max, x.Used)).Single());
        var data = (JsonElement)Assert.Single(result.Character.Combat.ClassPanels).Data;
        var slot = Assert.Single(data.GetProperty("divineSmite").GetProperty("slotsByLevel").EnumerateArray());
        Assert.Equal((1, 1, "2d8"), (slot.GetProperty("level").GetInt32(), slot.GetProperty("available").GetInt32(), slot.GetProperty("extraDice").GetString()));
        Assert.Equal(10, data.GetProperty("layOnHands").GetProperty("pool").GetInt32());

        await ActionAsync<DivineSmiteResultDto>(s.Player, character.Id, "divine-smite", new { slotLevel = 1 });
        var noSlots = await s.Player.Client.PostAsJsonAsync(ActionUrl(character.Id, "divine-smite"), new { slotLevel = 1 });
        Assert.Equal(HttpStatusCode.BadRequest, noSlots.StatusCode);
    }

    [Fact]
    public async Task Lay_on_hands_heals_the_character_and_never_exceeds_the_pool()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, "paladin", 1, new { str = 16, dex = 10, con = 10, @int = 8, wis = 10, cha = 14 });
        var hurt = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/combat", new { hitPointsCurrent = 4 });
        Assert.Equal(HttpStatusCode.OK, hurt.StatusCode);

        var tooMuch = await s.Player.Client.PostAsJsonAsync(ActionUrl(character.Id, "lay-on-hands"), new { amount = 6 });
        var healed = await ActionAsync<CharacterDetailDto>(s.Player, character.Id, "lay-on-hands", new { amount = 3 });
        var longNote = await s.Player.Client.PostAsJsonAsync(ActionUrl(character.Id, "lay-on-hands"), new { amount = 1, targetSelf = false, note = new string('x', 201) });
        var other = await ActionAsync<CharacterDetailDto>(s.Player, character.Id, "lay-on-hands", new { amount = 2, targetSelf = false, note = "Curar a Thorin" });
        var exhausted = await s.Player.Client.PostAsJsonAsync(ActionUrl(character.Id, "lay-on-hands"), new { amount = 1 });

        Assert.Equal(HttpStatusCode.BadRequest, tooMuch.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, longNote.StatusCode);
        Assert.Contains(factory.Logs.Entries, e => e.Message.Contains("Curar a Thorin", StringComparison.Ordinal));
        Assert.Equal(7, healed.HitPointsCurrent);
        Assert.Equal(7, other.HitPointsCurrent);
        Assert.Equal(5, other.Resources.Single(r => r.Key == "lay-on-hands").Used);
        Assert.Equal(HttpStatusCode.BadRequest, exhausted.StatusCode);
    }

    [Fact]
    public async Task Arcane_recovery_rejects_more_levels_than_allowed_and_works_once()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, "wizard", 5, new { str = 8, dex = 14, con = 12, @int = 18, wis = 10, cha = 10 });
        foreach (var level in new[] { 1, 2, 3 })
        {
            Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/spell-slots/{level}/spend", null)).StatusCode);
        }

        var excess = await s.Player.Client.PostAsJsonAsync(ActionUrl(character.Id, "arcane-recovery"), new { slotLevels = new[] { 3, 1 } });
        var empty = await s.Player.Client.PostAsJsonAsync(ActionUrl(character.Id, "arcane-recovery"), new { slotLevels = Array.Empty<int>() });
        var recovered = await ActionAsync<CharacterDetailDto>(s.Player, character.Id, "arcane-recovery", new { slotLevels = new[] { 2, 1 } });
        var again = await s.Player.Client.PostAsJsonAsync(ActionUrl(character.Id, "arcane-recovery"), new { slotLevels = new[] { 3 } });

        Assert.Equal(HttpStatusCode.BadRequest, excess.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, empty.StatusCode);
        Assert.Equal([(1, 0), (2, 0), (3, 1)], recovered.Combat.SpellSlots.Select(x => (x.Level, x.Used)));
        Assert.True(Assert.Single(recovered.Combat.OnceSinceLongRest).Used);
        Assert.Equal(HttpStatusCode.BadRequest, again.StatusCode);
    }

    [Fact]
    public async Task Unknown_action_is_404_and_other_players_cannot_act()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var character = await SetupAsync(s.Player, s.CampaignId, "barbarian", 1, new { str = 16, dex = 14, con = 16, @int = 8, wis = 10, cha = 10 });

        var unknown = await s.Player.Client.PostAsync(ActionUrl(character.Id, "fireball"), null);
        var asOther = await other.Client.PostAsync(ActionUrl(character.Id, "rage"), null);
        var asOutsider = await s.Outsider.Client.PostAsync(ActionUrl(character.Id, "rage"), null);

        Assert.Equal(HttpStatusCode.NotFound, unknown.StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, asOther.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, asOutsider.StatusCode);
    }
}
