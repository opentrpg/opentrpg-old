using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Releases;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Api.Tests.Content;
using Microsoft.EntityFrameworkCore;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Releases;

internal static class ReleaseTestHelpers
{
    public static byte[] ApkOfSize(int size, byte fill = 0x2A)
    {
        var bytes = new byte[size];
        Array.Fill(bytes, fill);
        Apk().CopyTo(bytes, 0);
        return bytes;
    }

    public static async Task<HttpResponseMessage> PublishAsync(
        this HttpClient client,
        byte[]? apk,
        string version,
        int buildNumber,
        string? notes = null,
        bool? isMandatory = null,
        string fileName = "app-release.apk")
    {
        using var content = new MultipartFormDataContent();
        if (apk is not null)
        {
            var file = new ByteArrayContent(apk);
            file.Headers.ContentType = MediaTypeHeaderValue.Parse("application/octet-stream");
            content.Add(file, "file", fileName);
        }

        content.Add(new StringContent(version), "version");
        content.Add(new StringContent(buildNumber.ToString()), "buildNumber");
        if (notes is not null)
        {
            content.Add(new StringContent(notes), "notes");
        }

        if (isMandatory is { } mandatory)
        {
            content.Add(new StringContent(mandatory ? "true" : "false"), "isMandatory");
        }

        return await client.PostAsync("/api/v1/admin/releases", content);
    }

    public static async Task<ReleaseDto> PublishOkAsync(
        this HttpClient client,
        string version,
        int buildNumber,
        string? notes = null,
        bool? isMandatory = null,
        byte[]? apk = null)
    {
        var response = await client.PublishAsync(apk ?? ApkOfSize(64), version, buildNumber, notes, isMandatory);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<ReleaseDto>())!;
    }

    public static Task<int> CountFilesAsync(this ApiFactory factory, FileKind kind)
    {
        var count = 0;
        return CountAsync();

        async Task<int> CountAsync()
        {
            await factory.WithDbAsync(async db => count = await db.StoredFiles.CountAsync(f => f.Kind == kind));
            return count;
        }
    }
}
