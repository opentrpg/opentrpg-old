using System.IO.Compression;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Archive;

namespace OpenTrpg.Core.Api.Tests;

/// <summary>Export and import of campaign archives through the API, and hand-made archives for the hostile cases.</summary>
public static class ArchiveTestHelpers
{
    public const string ImportUrl = "/api/v1/campaigns/import";

    public static string ExportUrl(Guid campaignId) => $"/api/v1/campaigns/{campaignId}/export";

    /// <summary>The archive of the campaign, exported by <paramref name="client"/> (200 expected).</summary>
    public static async Task<byte[]> ExportArchiveAsync(this HttpClient client, Guid campaignId)
    {
        var response = await client.GetAsync(ExportUrl(campaignId));
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        Assert.Equal("application/zip", response.Content.Headers.ContentType?.MediaType);
        return await response.Content.ReadAsByteArrayAsync();
    }

    /// <summary>Uploads an archive to the import endpoint as multipart (field <c>file</c>).</summary>
    public static Task<HttpResponseMessage> ImportArchiveAsync(this HttpClient client, byte[] archive, bool dryRun = false, bool allowMissingPacks = false)
    {
        var content = new MultipartFormDataContent();
        var file = new ByteArrayContent(archive);
        file.Headers.ContentType = new MediaTypeHeaderValue("application/zip");
        content.Add(file, "file", "campana.otrpg");
        return client.PostAsync($"{ImportUrl}?dryRun={dryRun.ToString().ToLowerInvariant()}&allowMissingPacks={allowMissingPacks.ToString().ToLowerInvariant()}", content);
    }

    public static async Task<CampaignArchivePreviewDto> PreviewArchiveAsync(this HttpClient client, byte[] archive)
    {
        var response = await client.ImportArchiveAsync(archive, dryRun: true);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CampaignArchivePreviewDto>())!;
    }

    public static async Task<CampaignArchiveImportResultDto> ImportArchiveOkAsync(this HttpClient client, byte[] archive, bool allowMissingPacks = false)
    {
        var response = await client.ImportArchiveAsync(archive, allowMissingPacks: allowMissingPacks);
        Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CampaignArchiveImportResultDto>())!;
    }

    /// <summary>The entries of an archive, by name.</summary>
    public static Dictionary<string, byte[]> ReadEntries(byte[] archive)
    {
        using var zip = new ZipArchive(new MemoryStream(archive), ZipArchiveMode.Read);
        var result = new Dictionary<string, byte[]>(StringComparer.Ordinal);
        foreach (var entry in zip.Entries)
        {
            using var stream = entry.Open();
            using var buffer = new MemoryStream();
            stream.CopyTo(buffer);
            result[entry.FullName] = buffer.ToArray();
        }

        return result;
    }

    public static JsonObject ReadJsonEntry(byte[] archive, string name) => JsonNode.Parse(ReadEntries(archive)[name])!.AsObject();

    /// <summary>A ZIP with the given entries (all deflated), for hand-made archives.</summary>
    public static byte[] Zip(IEnumerable<(string Name, byte[] Content)> entries, Action<ZipArchive>? extra = null)
    {
        using var buffer = new MemoryStream();
        using (var zip = new ZipArchive(buffer, ZipArchiveMode.Create, leaveOpen: true))
        {
            foreach (var (name, content) in entries)
            {
                var entry = zip.CreateEntry(name, CompressionLevel.Fastest);
                using var stream = entry.Open();
                stream.Write(content);
            }

            extra?.Invoke(zip);
        }

        return buffer.ToArray();
    }

    /// <summary>A copy of <paramref name="archive"/> with entries replaced (null removes one) or added.</summary>
    public static byte[] Rewrite(byte[] archive, IReadOnlyDictionary<string, byte[]?> changes)
    {
        var entries = ReadEntries(archive);
        foreach (var (name, content) in changes)
        {
            if (content is null)
            {
                entries.Remove(name);
            }
            else
            {
                entries[name] = content;
            }
        }

        return Zip(entries.Select(e => (e.Key, e.Value)));
    }

    public static byte[] Utf8(JsonNode json) => Encoding.UTF8.GetBytes(json.ToJsonString(new JsonSerializerOptions { WriteIndented = false }));

    public static string Sha256(byte[] content) => Convert.ToHexStringLower(SHA256.HashData(content));

    /// <summary>
    /// A minimal valid archive of a D&amp;D 5e campaign: one map with its image, no characters. <paramref name="files"/>
    /// adds <c>files/</c> entries; <paramref name="campaign"/> edits campaign.json before it is written.
    /// </summary>
    public static byte[] MinimalArchive(byte[] mapImage, Action<JsonObject>? campaign = null, Action<JsonObject>? manifest = null, IEnumerable<(string, byte[])>? files = null)
    {
        var sha = Sha256(mapImage);
        var fileId = Guid.NewGuid();
        var manifestJson = new JsonObject
        {
            ["format"] = "opentrpg-campaign",
            ["version"] = 1,
            ["systemId"] = "dnd5e",
            ["serverVersion"] = "1.0.0",
            ["exportedAt"] = DateTimeOffset.UtcNow,
            ["contentPacks"] = new JsonArray(),
        };
        var campaignJson = new JsonObject
        {
            ["campaign"] = new JsonObject { ["name"] = "Campaña de prueba", ["description"] = "", ["timeZoneId"] = "Europe/Madrid" },
            ["members"] = new JsonArray(new JsonObject { ["exportId"] = "u1", ["displayName"] = "Dueña de ejemplo", ["role"] = "Owner" }),
            ["files"] = new JsonArray(new JsonObject
            {
                ["id"] = fileId,
                ["kind"] = "MapImage",
                ["fileName"] = "mapa.png",
                ["sha256"] = sha,
                ["sizeBytes"] = mapImage.Length,
            }),
            ["tables"] = new JsonObject
            {
                ["maps"] = new JsonArray(new JsonObject
                {
                    ["id"] = Guid.NewGuid(),
                    ["name"] = "Mapa",
                    ["fileId"] = fileId,
                    ["widthPx"] = 640,
                    ["heightPx"] = 480,
                    ["visibility"] = "Players",
                    ["sortOrder"] = 0,
                    ["createdAt"] = DateTimeOffset.UtcNow,
                    ["updatedAt"] = DateTimeOffset.UtcNow,
                }),
            },
        };
        manifest?.Invoke(manifestJson);
        campaign?.Invoke(campaignJson);
        var entries = new List<(string, byte[])>
        {
            ("manifest.json", Utf8(manifestJson)),
            ("campaign.json", Utf8(campaignJson)),
            ($"files/{sha}", mapImage),
        };
        entries.AddRange(files ?? []);
        return Zip(entries);
    }
}
