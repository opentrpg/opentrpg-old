using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace OpenTrpg.Core.Domain.Catalog;

public sealed record CatalogProvenance(string? Book, string? Edition, string? Page)
{
    public const int BookMaxLength = 200;

    public const int EditionMaxLength = 40;

    public const int PageMaxLength = 40;

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping,
    };

    [JsonIgnore]
    public bool IsEmpty => Book is null && Edition is null && Page is null;

    public CatalogProvenance Over(CatalogProvenance? defaults) =>
        new(Book ?? defaults?.Book, Edition ?? defaults?.Edition, Page ?? defaults?.Page);

    public static CatalogProvenance? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            var provenance = JsonSerializer.Deserialize<CatalogProvenance>(json, JsonOptions);
            return provenance is { IsEmpty: false } ? provenance : null;
        }
        catch (JsonException)
        {
            return null;
        }
    }

    public static string? ToJson(CatalogProvenance? provenance) =>
        provenance is { IsEmpty: false } ? JsonSerializer.Serialize(provenance, JsonOptions) : null;
}
