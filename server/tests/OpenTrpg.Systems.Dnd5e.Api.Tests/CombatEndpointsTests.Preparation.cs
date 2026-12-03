using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public partial class CombatEndpointsTests
{
    [Fact]
    public async Task A_wizard_casts_an_unprepared_spell_only_as_a_ritual_from_the_spellbook()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var wizard = await SetupAsync(s.Player, s.CampaignId, "wizard", 3, new { str = 8, dex = 14, con = 12, @int = 16, wis = 10, cha = 10 });
        await PatchSheetAsync(s.Player, wizard.Id, new
        {
            spells = new[]
            {
                new { spellIndex = "fire-bolt", classIndex = "wizard", isPrepared = false },
                new { spellIndex = "disguise-self", classIndex = "wizard", isPrepared = false },
                new { spellIndex = "detect-magic", classIndex = "wizard", isPrepared = false },
            },
        });

        var refused = await s.Player.Client.PostAsJsonAsync(CastUrl(wizard.Id, "disguise-self"), new { });
        Assert.Equal(HttpStatusCode.BadRequest, refused.StatusCode);
        Assert.Contains("Disguise Self is not prepared.", await refused.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(CastUrl(wizard.Id, "detect-magic"), new { level = 1 })).StatusCode);

        var ritual = await CastAsync(s.Player, wizard.Id, "detect-magic", new { ritual = true });
        var cantrip = await CastAsync(s.Player, wizard.Id, "fire-bolt", null);

        Assert.Equal(("ritual", "cantrip"), (ritual.Cost, cantrip.Cost));
        Assert.All(cantrip.Character.Combat.SpellSlots, slot => Assert.Equal(0, slot.Used));
    }

    [Fact]
    public async Task A_cleric_casts_rituals_only_from_prepared_spells()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await SetupAsync(s.Player, s.CampaignId, "cleric", 3, new { str = 10, dex = 10, con = 12, @int = 10, wis = 16, cha = 10 });
        await PatchSheetAsync(s.Player, cleric.Id, new
        {
            spells = new[]
            {
                new { spellIndex = "detect-magic", classIndex = "cleric", isPrepared = false },
                new { spellIndex = "purify-food-and-drink", classIndex = "cleric", isPrepared = true },
            },
        });

        var unprepared = await s.Player.Client.PostAsJsonAsync(CastUrl(cleric.Id, "detect-magic"), new { ritual = true });
        var prepared = await CastAsync(s.Player, cleric.Id, "purify-food-and-drink", new { ritual = true });

        Assert.Equal(HttpStatusCode.BadRequest, unprepared.StatusCode);
        Assert.Contains("casts rituals only from its prepared spells", await unprepared.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        Assert.Equal("ritual", prepared.Cost);
    }
}
