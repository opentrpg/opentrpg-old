using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Mvc;

namespace OpenTrpg.Core.Api.Tests.Localization;

public sealed class LocalizationTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Theory]
    [InlineData(null, "Unauthorized.")]
    [InlineData("en-US", "Unauthorized.")]
    [InlineData("fr", "Unauthorized.")]
    [InlineData("es", "No autorizado.")]
    [InlineData("es-AR,en;q=0.5", "No autorizado.")]
    public async Task Problem_titles_follow_the_accept_language_header(string? acceptLanguage, string title)
    {
        var client = factory.CreateClient();
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/v1/auth/login")
        {
            Content = JsonContent.Create(new { email = "nobody@example.com", password = "wrong-password" }),
        };
        if (acceptLanguage is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", acceptLanguage);
        }

        var response = await client.SendAsync(request);

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
        Assert.Equal(title, (await response.Content.ReadFromJsonAsync<ProblemDetails>())!.Title);
    }
}
