using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class TranslationPackTests
{
    [Fact]
    public async Task A_translation_pack_beats_inline_texts_field_by_field_and_keeps_original_names()
    {
        var admin = await ImportedAsync(TranslationPack.Nested());

        var keeper = await GetAsync(admin, $"{CatalogUrl}/classes/nidus-keeper", "es");
        Assert.Equal(("Guardián del nido", "es", "Nest Keeper"), (Text(keeper, "name"), Text(keeper, "language"), Text(keeper.GetProperty("original"), "name")));
        var sparks = keeper.GetProperty("resources")[0];
        Assert.Equal(("Chispitas", "Sparks", "Al alba"), (Text(sparks, "name"), Text(sparks, "originalName"), Text(sparks, "rechargeText")));
        Assert.Equal("Guardián del nido", await CatalogNameAsync(admin, "classes/nidus-keeper", "es-AR,en;q=0.5"));
        Assert.Equal("Nest Keeper", await CatalogNameAsync(admin, "classes/nidus-keeper", "fr"));

        var dust = (await GetAsync(admin, $"{CatalogUrl}/creatures/nidus-moth", "es")).GetProperty("actions")[0];
        Assert.Equal(("Polvillo", "Dust", "Suelta polvo."), (Text(dust, "name"), Text(dust, "originalName"), Text(dust, "description")));

        var staff = (await GetAsync(admin, $"{CatalogUrl}/items?search=nest", "es")).GetProperty("items").EnumerateArray().Single(i => Text(i, "index") == "nidus-staff");
        Assert.Equal("Bastón del nido", Text(staff, "name"));
        var modes = (await GetAsync(admin, $"{CatalogUrl}/items/{Text(staff, "id")}", "es")).GetProperty("system").GetProperty("modes");
        Assert.Equal(("Puntera", "Tip"), (Text(modes[0], "name"), Text(modes[0], "originalName")));

        var watcher = (await GetAsync(admin, $"{CatalogUrl}/backgrounds", "es")).EnumerateArray().Single(b => Text(b, "index") == "nidus-watcher");
        Assert.Equal("Miro el cielo.", Text(watcher.GetProperty("personality").GetProperty("traits")[0], "text"));
    }

    [Fact]
    public async Task An_srd_translation_pack_translates_an_srd_spell_and_a_class_feature()
    {
        var admin = await ImportedAsync(TranslationPack.Srd());

        var spell = await GetAsync(admin, $"{CatalogUrl}/spells/acid-arrow", "es");
        Assert.Equal(("Flecha ácida", "Acid Arrow"), (Text(spell, "name"), Text(spell.GetProperty("original"), "name")));
        Assert.Equal("Furia", await CatalogNameAsync(admin, "features/rage", "es"));
        Assert.Equal("Acid Arrow", await CatalogNameAsync(admin, "spells/acid-arrow", null));
    }

    [Fact]
    public async Task Inside_a_campaign_only_enabled_translation_packs_apply_and_the_sheet_says_the_name_language()
    {
        await ImportedAsync(TranslationPack.Srd());
        var enabled = await factory.CreateCampaignScenarioAsync();
        await enabled.EnablePacksAsync(TranslationPack.SrdId);
        var other = await factory.CreateCampaignScenarioAsync();

        Assert.Equal("Flecha ácida", await CatalogNameAsync(enabled.Player.Client, $"spells/acid-arrow?campaignId={enabled.CampaignId}", "es"));
        Assert.Equal("Acid Arrow", await CatalogNameAsync(other.Player.Client, $"spells/acid-arrow?campaignId={other.CampaignId}", "es"));
        Assert.Equal("Flecha ácida", await CatalogNameAsync(other.Player.Client, "spells/acid-arrow", "es"));

        var translated = await RageAsync(enabled, "es");
        Assert.Equal(("Furia", "es"), (Text(translated, "name"), Text(translated, "language")));
        var english = await RageAsync(enabled, null);
        Assert.Equal(("Rage", "en"), (Text(english, "name"), Text(english, "language")));
        var untranslated = await RageAsync(other, "es");
        Assert.Equal(("Rage", "en"), (Text(untranslated, "name"), Text(untranslated, "language")));
    }

    [Fact]
    public async Task The_most_recently_imported_translation_pack_wins()
    {
        var admin = await ImportedAsync(TranslationPack.Srd("srd-es-first", "aid", "Ayuda"), TranslationPack.Srd("srd-es-second", "aid", "Auxilio"));
        Assert.Equal("Auxilio", await CatalogNameAsync(admin, "spells/aid", "es"));

        await ImportAsync(admin, TranslationPack.Srd("srd-es-first", "aid", "Ayuda"));
        Assert.Equal("Ayuda", await CatalogNameAsync(admin, "spells/aid", "es"));
    }

    private static async Task<JsonElement> RageAsync(CampaignScenario s, string? acceptLanguage)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Furiosa");
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "barbarian", level = 1 } },
            baseAbilities = new { str = 15, dex = 14, con = 14, @int = 8, wis = 10, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var detail = await GetAsync(s.Player.Client, ItemTestHelpers.CharacterUrl(hero.Id), acceptLanguage);
        var sheet = detail.TryGetProperty("system", out var system) ? system : detail;
        return sheet.GetProperty("features").EnumerateArray().Single(f => Text(f, "index") == "rage");
    }
}
