using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PackReimportTests
{
    [Fact]
    public async Task The_report_names_the_pack_the_content_in_the_reader_language_and_the_player_of_each_character()
    {
        const string id = "brumas-nombres-informe";
        var admin = await factory.CreateAdminClientAsync();
        object Step(string text) => new
        {
            index = $"{id}-paso-sereno",
            name = "Quiet step",
            description = new[] { text },
            localized = new { es = new { name = "Paso sereno" } },
        };
        await ImportAsync(admin, Pack(id, "1.0.0", feats: [Step("Example text.")]));
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(id);
        var hero = await HeroAsync(s, id, "paso-sereno", "chispa");
        var next = Pack(id, "2.0.0", feats: [Step("New text.")], spells: [Spell(id, "rocio", "Rocío")]);

        var english = await DryRunAsync(admin, next);
        admin.DefaultRequestHeaders.AcceptLanguage.ParseAdd("es");
        var spanish = await DryRunAsync(admin, next);

        Assert.Equal("Brumas de ejemplo", spanish.Name);
        Assert.Equal("Quiet step", Assert.Single(english.Changed).Name);
        Assert.Equal("Paso sereno", Assert.Single(spanish.Changed).Name);
        var character = Assert.Single(Assert.Single(spanish.Affected.Campaigns).Characters);
        Assert.Equal((hero.Id, "Player User"), (character.Id, character.Owner));
        Assert.Equal(
            [new PackContentUse("feats", $"{id}-paso-sereno", "changed", "Paso sereno"), new PackContentUse("spells", $"{id}-chispa", "removed", "Chispa")],
            character.Uses);
        Assert.Equal("Quiet step", Assert.Single(english.Affected.Campaigns).Characters[0].Uses[0].Name);
    }
}
