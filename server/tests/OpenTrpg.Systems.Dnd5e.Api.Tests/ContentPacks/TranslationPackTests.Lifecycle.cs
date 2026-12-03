using System.Net;
using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class TranslationPackTests
{
    [Fact]
    public async Task The_preview_and_the_pack_list_show_kind_language_targets_and_counts()
    {
        var admin = await ImportedAsync();
        var pack = TranslationPack.Srd("srd-es-preview", "alarm", "Alarma");

        var preview = await admin.PostAsync($"{PacksUrl}?dryRun=true", Json(pack));
        Assert.Equal(HttpStatusCode.OK, preview.StatusCode);
        var report = JsonDocument.Parse(await preview.Content.ReadAsStringAsync()).RootElement;
        Assert.Equal(("Translation", "es", "srd"), (Text(report, "kind"), Text(report, "language"), report.GetProperty("translates")[0].GetString()));
        Assert.Equal((1, 1), (report.GetProperty("translated").GetProperty("spells").GetInt32(), report.GetProperty("translated").GetProperty("features").GetInt32()));

        await ImportAsync(admin, pack);
        var listed = (await GetAsync(admin, PacksUrl, null)).EnumerateArray().Single(p => Text(p, "id") == "srd-es-preview");
        Assert.Equal(("Translation", "es", "srd"), (Text(listed, "kind"), Text(listed, "language"), listed.GetProperty("translates")[0].GetString()));
        var content = (await GetAsync(admin, PacksUrl, null)).EnumerateArray().Single(p => Text(p, "id") == LocalizedNestedPack.Id);
        Assert.Equal(("Content", 0), (Text(content, "kind"), content.GetProperty("translates").GetArrayLength()));
    }

    [Fact]
    public async Task Removing_a_translation_pack_removes_its_texts()
    {
        var admin = await ImportedAsync(TranslationPack.Srd("srd-es-removed", "alter-self", "Alterar el propio aspecto"));
        Assert.Equal("Alterar el propio aspecto", await CatalogNameAsync(admin, "spells/alter-self", "es"));

        Assert.Equal(HttpStatusCode.NoContent, (await admin.DeleteAsync($"{PacksUrl}/srd-es-removed")).StatusCode);
        Assert.Equal("Alter Self", await CatalogNameAsync(admin, "spells/alter-self", "es"));
    }

    [Fact]
    public async Task Reimporting_the_translated_content_pack_keeps_its_translations()
    {
        var admin = await ImportedAsync(TranslationPack.Nested());
        var changed = LocalizedNestedPack.Build();
        changed["version"] = "1.0.1";
        await ImportAsync(admin, changed);

        Assert.Equal("Guardián del nido", await CatalogNameAsync(admin, "classes/nidus-keeper", "es"));
    }
}
