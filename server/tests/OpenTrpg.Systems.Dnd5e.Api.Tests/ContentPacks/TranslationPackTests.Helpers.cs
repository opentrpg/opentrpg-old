using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class TranslationPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class TranslationPackTests(TranslationPackApiFactory factory) : IClassFixture<TranslationPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";

    private static string? Text(JsonElement element, string name) =>
        element.TryGetProperty(name, out var value) && value.ValueKind == JsonValueKind.String ? value.GetString() : null;

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private async Task<HttpClient> ImportedAsync(params JsonObject[] packs)
    {
        var admin = await factory.CreateAdminClientAsync();
        if (!(await admin.GetStringAsync(PacksUrl)).Contains($"\"{LocalizedNestedPack.Id}\"", StringComparison.Ordinal))
        {
            await ImportAsync(admin, LocalizedNestedPack.Build());
        }

        foreach (var pack in packs)
        {
            await ImportAsync(admin, pack);
        }

        return admin;
    }

    private static async Task ImportAsync(HttpClient admin, JsonNode pack)
    {
        var import = await admin.PostAsync($"{PacksUrl}?confirm=true", Json(pack));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
    }

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonNode pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static async Task<JsonElement> GetAsync(HttpClient client, string url, string? acceptLanguage)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, url);
        if (acceptLanguage is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", acceptLanguage);
        }

        var response = await client.SendAsync(request);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return await response.Content.ReadFromJsonAsync<JsonElement>();
    }

    private async Task<string?> CatalogNameAsync(HttpClient client, string path, string? acceptLanguage) =>
        Text(await GetAsync(client, $"{CatalogUrl}/{path}", acceptLanguage), "name");
}
