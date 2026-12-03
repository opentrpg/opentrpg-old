using System.IO.Compression;
using System.Net;
using System.Net.Http.Json;
using System.Text.Json;

namespace OpenTrpg.Core.Api.Tests;

public class ResponseCompressionTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task Json_answers_are_gzipped_when_the_client_accepts_gzip()
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, "/api/v1/app/info");
        request.Headers.AcceptEncoding.ParseAdd("gzip");

        var response = await factory.CreateClient().SendAsync(request);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(["gzip"], response.Content.Headers.ContentEncoding);
        await using var gzip = new GZipStream(await response.Content.ReadAsStreamAsync(), CompressionMode.Decompress);
        using var json = await JsonDocument.ParseAsync(gzip);
        Assert.Equal(JsonValueKind.Object, json.RootElement.ValueKind);
    }

    [Fact]
    public async Task Json_answers_are_plain_without_accept_encoding()
    {
        var response = await factory.CreateClient().GetAsync("/api/v1/app/info");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Empty(response.Content.Headers.ContentEncoding);
        using var json = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.Equal(JsonValueKind.Object, json.RootElement.ValueKind);
    }

    [Fact]
    public async Task Token_answers_are_never_compressed()
    {
        var user = await factory.CreateUserAsync();
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/v1/auth/login")
        {
            Content = JsonContent.Create(new { email = user.Email, password = user.Password }),
        };
        request.Headers.AcceptEncoding.ParseAdd("gzip");

        var response = await factory.CreateClient().SendAsync(request);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Empty(response.Content.Headers.ContentEncoding);
        using var json = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.True(json.RootElement.TryGetProperty("accessToken", out _));
    }
}
