using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PackReimportTests
{
    [Fact]
    public async Task Changed_class_race_spell_and_item_give_content_notices_until_acknowledged()
    {
        const string id = "nieblas-cambio";
        var admin = await factory.CreateAdminClientAsync();
        await ImportAsync(admin, NoticePack(id, "1.0.0"));
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(id);
        var hero = await NoticeHeroAsync(s, id);
        Assert.Empty(hero.InvalidChoices);

        await ImportAsync(admin, NoticePack(id, "1.1.0", changed: true), confirm: true);

        var notices = Notices(await s.Player.GetCharacterAsync(hero.Id));
        Assert.Equal(
            [
                ("classes", $"{id}-guardian", "Guardián de niebla", 1, (string?)$"{id}-guardian"),
                ("items", $"{id}-farol", "Farol de niebla", 0, null),
                ("races", $"{id}-nebulino", "Nebulino", 0, null),
                ("spells", $"{id}-chispa", "Chispa", 0, $"{id}-guardian"),
            ],
            notices.Select(n => (n.SetId, n.Item.Index, n.Item.Name, n.Level, n.ClassIndex)));
        Assert.All(notices, n => Assert.Equal(("content-changed", "This content changed in a new version of its pack."), (n.Code, n.Reason)));

        var acknowledged = await AcknowledgeAsync(s.Player, hero.Id, "races", $"{id}-nebulino");
        Assert.Equal(HttpStatusCode.OK, acknowledged.StatusCode);
        var after = (await acknowledged.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal(["classes", "items", "spells"], Notices(after).Select(n => n.SetId));
        Assert.Equal(HttpStatusCode.NotFound, (await AcknowledgeAsync(s.Player, hero.Id, "races", $"{id}-nebulino")).StatusCode);

        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        Assert.Equal(HttpStatusCode.Forbidden, (await AcknowledgeAsync(other, hero.Id, "spells", $"{id}-chispa")).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await AcknowledgeAsync(s.Dm, hero.Id, "spells", $"{id}-chispa")).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await AcknowledgeAsync(s.Dm, hero.Id, string.Empty, $"{id}-chispa")).StatusCode);
        Assert.Equal(["classes", "items"], Notices(await s.Player.GetCharacterAsync(hero.Id)).Select(n => n.SetId));
    }

    [Fact]
    public async Task A_removed_spell_gives_one_content_removed_notice_that_clears_when_the_spell_comes_back()
    {
        const string id = "nieblas-quitado";
        var admin = await factory.CreateAdminClientAsync();
        await ImportAsync(admin, NoticePack(id, "1.0.0"));
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(id);
        var hero = await NoticeHeroAsync(s, id);

        await ImportAsync(admin, NoticePack(id, "2.0.0", spark: false), confirm: true);

        var after = await s.Player.GetCharacterAsync(hero.Id);
        var notice = Assert.Single(after.InvalidChoices);
        Assert.Equal(("content", "spells", $"{id}-chispa", "content-removed"), (notice.Kind, notice.SetId, notice.Item.Index, notice.Code));
        Assert.Contains("removed", notice.Reason, StringComparison.Ordinal);
        Assert.False(Assert.Single(after.Spells).CatalogMissing);
        Assert.False(after.CatalogMissing);

        await ImportAsync(admin, NoticePack(id, "2.1.0"));
        after = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Empty(after.InvalidChoices);
        Assert.False(Assert.Single(after.Spells).CatalogMissing);
    }

    [Fact]
    public async Task A_rename_moves_the_content_notice_to_the_new_index()
    {
        const string id = "nieblas-nombre";
        var admin = await factory.CreateAdminClientAsync();
        await ImportAsync(admin, NoticePack(id, "1.0.0"));
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(id);
        var hero = await NoticeHeroAsync(s, id);
        await ImportAsync(admin, NoticePack(id, "1.1.0", changed: true), confirm: true);
        foreach (var type in new[] { "classes", "items", "spells" })
        {
            var index = Notices(await s.Player.GetCharacterAsync(hero.Id)).Single(n => n.SetId == type).Item.Index;
            Assert.Equal(HttpStatusCode.OK, (await AcknowledgeAsync(s.Player, hero.Id, type, index)).StatusCode);
        }

        var renames = new object[] { new { type = "races", from = $"{id}-nebulino", to = $"{id}-brumoso" } };
        await ImportAsync(admin, NoticePack(id, "2.0.0", changed: true, race: "brumoso", renames: renames), confirm: true);

        var after = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal($"{id}-brumoso", after.RaceIndex);
        var notice = Assert.Single(Notices(after));
        Assert.Equal(("races", $"{id}-brumoso", "content-changed"), (notice.SetId, notice.Item.Index, notice.Code));
        Assert.False(after.RaceCatalogMissing);
    }
}
