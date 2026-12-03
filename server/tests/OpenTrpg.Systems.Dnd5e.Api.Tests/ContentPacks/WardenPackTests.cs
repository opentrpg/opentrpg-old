using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class WardenPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public sealed partial class WardenPackTests(WardenPackApiFactory factory) : IClassFixture<WardenPackApiFactory>
{
    private const string ClassesUrl = "/api/v1/systems/dnd5e/catalog/classes";

    [Fact]
    public async Task The_class_detail_gives_the_level_of_the_subclass_choice()
    {
        var s = await ScenarioAsync();

        Assert.Equal(1, (await GetAsync<ClassDetailDto>(s.Player, $"{ClassesUrl}/{I("warden")}")).SubclassLevel);
        Assert.Equal(1, (await GetAsync<ClassDetailDto>(s.Player, $"{ClassesUrl}/cleric")).SubclassLevel);
        Assert.Equal(2, (await GetAsync<ClassDetailDto>(s.Player, $"{ClassesUrl}/wizard")).SubclassLevel);
        Assert.Equal(3, (await GetAsync<ClassDetailDto>(s.Player, $"{ClassesUrl}/fighter")).SubclassLevel);
    }

    [Fact]
    public async Task The_class_detail_gives_the_prepared_spells_at_level_one_and_the_spellbook()
    {
        var s = await ScenarioAsync();
        async Task<ClassDetailDto> Class(string index) => await GetAsync<ClassDetailDto>(s.Player, $"{ClassesUrl}/{index}");

        var cleric = await Class("cleric");
        Assert.Equal((1, "wis", (int?)null), (cleric.PreparedAtLevelOne!.Base, Assert.Single(cleric.PreparedAtLevelOne.Abilities), cleric.SpellbookStartingSpells));
        var wizard = await Class("wizard");
        Assert.Equal((1, "int", (int?)6), (wizard.PreparedAtLevelOne!.Base, Assert.Single(wizard.PreparedAtLevelOne.Abilities), wizard.SpellbookStartingSpells));
        Assert.Null((await Class("bard")).PreparedAtLevelOne);
        Assert.Equal(0, (await Class(I("warden"))).PreparedAtLevelOne!.Base);
    }

    [Fact]
    public async Task A_class_that_casts_from_level_two_has_no_prepared_maximum_at_level_one()
    {
        var s = await ScenarioAsync();

        var novice = await DraftAsync(s, 1);
        Assert.Equal(I("oath-of-stone"), Assert.Single(novice.Classes).SubclassIndex);
        Assert.Empty(novice.Sheet.Spellcasting);

        var adept = await DraftAsync(s, 2);
        Assert.Equal(4, Assert.Single(adept.Sheet.Spellcasting).PreparedMax);

        var paladin = await DraftAsync(s, 1, "paladin");
        Assert.Empty(paladin.Sheet.Spellcasting);
    }

    [Fact]
    public async Task A_tool_choice_without_a_list_asks_for_free_text_with_its_translated_name()
    {
        var s = await ScenarioAsync();
        s.Player.Client.DefaultRequestHeaders.AcceptLanguage.ParseAdd("es");
        var hero = await DraftAsync(s, 1);
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/origin-choices";

        var game = Assert.Single((await GetAsync<OriginChoicesDto>(s.Player, url)).Choices, c => c.Key == "class.game");
        Assert.Equal(("Juego de mesa", true, 1), (game.Name, game.FreeText, game.Required));
        Assert.Empty(game.Options);

        var saved = await s.Player.Client.PutAsJsonAsync(url, new { choices = new[] { new { key = "class.game", selected = new[] { "Dragonchess set" } } } });
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
        var after = (await saved.Content.ReadFromJsonAsync<OriginChoicesDto>())!;
        Assert.True(after.Complete);
        Assert.Equal("Dragonchess set", Assert.Single(Assert.Single(after.Choices, c => c.Key == "class.game").Selected).Name);
    }

    private static async Task<CharacterDetailDto> DraftAsync(CampaignScenario s, int level, string? classIndex = null)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = classIndex ?? I("warden"), subclassIndex = classIndex is null ? I("oath-of-stone") : null, level } },
            baseAbilities = new { str = 12, dex = 10, con = 14, @int = 10, wis = 16, cha = 14 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static async Task<T> GetAsync<T>(SignedInUser actor, string url)
    {
        var response = await actor.Client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }
}
