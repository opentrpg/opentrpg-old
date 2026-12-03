using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Library;
using OpenTrpg.Core.Infrastructure.Files;
using OpenTrpg.Core.Infrastructure.Persistence;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed class SystemDocumentLanguageTests(SrdApiFactory factory) : IClassFixture<SrdApiFactory>
{
    [Fact]
    public async Task A_system_document_stores_no_description_and_shows_the_system_one_in_the_request_language()
    {
        var user = await factory.CreateSignedInUserAsync();
        using (var scope = factory.Services.CreateScope())
        {
            await scope.ServiceProvider.GetRequiredService<SystemDocumentSeeder>().SeedAsync();
            var stored = await scope.ServiceProvider.GetRequiredService<AppDbContext>().LibraryDocuments.SingleAsync(d => d.IsSystem);
            Assert.Null(stored.Description);
        }

        Assert.StartsWith("Core D&D 5e rules", await DescriptionAsync(user.Client, null), StringComparison.Ordinal);
        Assert.StartsWith("Reglas básicas de D&D 5e", await DescriptionAsync(user.Client, "es"), StringComparison.Ordinal);
    }

    private static async Task<string?> DescriptionAsync(HttpClient client, string? language)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, "/api/v1/library?search=srd");
        if (language is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", language);
        }

        var documents = await (await client.SendAsync(request)).Content.ReadFromJsonAsync<List<LibraryDocumentDto>>();
        return Assert.Single(documents!, d => d.IsSystem).Description;
    }
}
