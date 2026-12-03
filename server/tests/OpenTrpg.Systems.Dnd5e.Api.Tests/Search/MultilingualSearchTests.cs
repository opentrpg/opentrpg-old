using System.Net;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Search;

public sealed class MultilingualSearchApiFactory : ApiFactory;

public class MultilingualSearchTests(MultilingualSearchApiFactory factory) : IClassFixture<MultilingualSearchApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";

    private static readonly SemaphoreSlim Lock = new(1, 1);

    [Theory]
    [InlineData("healing tonic")]
    [InlineData("TONICO sanador")]
    [InlineData("poción de glifo")]
    [InlineData("pocion")]
    [InlineData("kz")]
    public async Task Items_are_found_in_every_language_without_accents(string term) =>
        Assert.Contains("glyph-tonic", await FoundAsync($"items?search={term}", "items"));

    [Theory]
    [InlineData("glyph flare")]
    [InlineData("runico")]
    [InlineData("FULGOR")]
    public async Task Spells_are_found_in_every_language_without_accents(string term) =>
        Assert.Contains("glyph-flare", await FoundAsync($"spells?search={term}", "items"));

    [Theory]
    [InlineData("glyph moth")]
    [InlineData("polilla runica")]
    [InlineData("mariposa")]
    public async Task Creatures_are_found_in_every_language_without_accents(string term) =>
        Assert.Contains("glyph-moth", await FoundAsync($"creatures?q={term}", null));

    [Theory]
    [InlineData("glyph inks")]
    [InlineData("tintas runicas")]
    [InlineData("magicas")]
    [InlineData("tinta")]
    public async Task Rules_are_found_by_title_and_tags_in_every_language(string term) =>
        Assert.Contains("glyph-inks", await FoundAsync($"rules?q={term}", null));

    [Fact]
    public async Task Removing_the_translation_pack_and_reimporting_the_content_pack_rebuild_the_search_text()
    {
        await Lock.WaitAsync();
        try
        {
            var admin = await PreparedAsync();
            Assert.Equal(HttpStatusCode.NoContent, (await admin.DeleteAsync($"{PacksUrl}/{MultilingualSearchPack.TranslationId}")).StatusCode);
            Assert.DoesNotContain("glyph-flare", await FoundAsync(admin, "spells?search=fulgor", "items"));
            Assert.DoesNotContain("glyph-tonic", await FoundAsync(admin, "items?search=pocion", "items"));
            Assert.Contains("glyph-flare", await FoundAsync(admin, "spells?search=destello", "items"));

            await ImportAsync(admin, MultilingualSearchPack.Translation());
            var changed = MultilingualSearchPack.Content("Healing Draught");
            changed["version"] = "1.0.1";
            await ImportAsync(admin, changed);
            Assert.Contains("glyph-tonic", await FoundAsync(admin, "items?search=draught", "items"));
            Assert.Contains("glyph-tonic", await FoundAsync(admin, "items?search=pocion", "items"));
            Assert.DoesNotContain("glyph-tonic", await FoundAsync(admin, "items?search=healing tonic", "items"));
        }
        finally
        {
            await ImportAsync(await factory.CreateAdminClientAsync(), MultilingualSearchPack.Content());
            Lock.Release();
        }
    }

    private async Task<List<string>> FoundAsync(string path, string? list)
    {
        await Lock.WaitAsync();
        try
        {
            return await FoundAsync(await PreparedAsync(), path, list);
        }
        finally
        {
            Lock.Release();
        }
    }

    private static async Task<List<string>> FoundAsync(HttpClient client, string path, string? list)
    {
        var response = await client.GetAsync($"{CatalogUrl}/{path}");
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        var root = JsonDocument.Parse(await response.Content.ReadAsStringAsync()).RootElement;
        var rows = list is null ? root : root.GetProperty(list);
        return rows.EnumerateArray().Select(r => r.GetProperty("index").GetString()!).ToList();
    }

    private async Task<HttpClient> PreparedAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        var packs = await admin.GetStringAsync(PacksUrl);
        if (!packs.Contains($"\"{MultilingualSearchPack.Id}\"", StringComparison.Ordinal))
        {
            await ImportAsync(admin, MultilingualSearchPack.Content());
        }

        if (!packs.Contains($"\"{MultilingualSearchPack.TranslationId}\"", StringComparison.Ordinal))
        {
            await ImportAsync(admin, MultilingualSearchPack.Translation());
        }

        return admin;
    }

    private static async Task ImportAsync(HttpClient admin, JsonNode pack)
    {
        var import = await admin.PostAsync($"{PacksUrl}?confirm=true", new StringContent(pack.ToJsonString(), Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
    }
}
