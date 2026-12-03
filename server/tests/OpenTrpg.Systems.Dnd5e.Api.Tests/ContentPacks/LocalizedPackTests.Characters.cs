using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class LocalizedPackTests
{
    private static readonly object WardenScores = new { str = 15, dex = 13, con = 14, @int = 10, wis = 12, cha = 8 };

    [Fact]
    public async Task The_sheet_and_the_level_up_plan_name_pack_classes_in_the_request_language()
    {
        await ImportedAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(LocalizedPack.Id);
        foreach (var client in new[] { s.Player.Client, s.Dm.Client })
        {
            client.DefaultRequestHeaders.AcceptLanguage.ParseAdd("es");
        }

        var warden = await ContentPackCreationTests.DraftAsync(s, "lumen-warden", 1, WardenScores);
        Assert.Equal("Guardián de luz", warden.Classes.Single().ClassName);

        var fighter = await ContentPackCreationTests.DraftAsync(s, "fighter", 1, WardenScores);
        await ContentPackCreationTests.GrantAsync(s, fighter.Id);
        var plan = await ContentPackCreationTests.PlanAsync(s.Player, fighter.Id, "fighter");
        Assert.Equal("Guardián de luz", plan.Classes.Single(c => c.ClassIndex == "lumen-warden").Name);
    }
}
