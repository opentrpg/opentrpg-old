using System.Net;
using System.Net.Http.Json;
using System.Text;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Api.Tests.Sessions;

namespace OpenTrpg.Core.Api.Tests.Errors;

public sealed class MalformedBodyTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task A_body_that_cannot_be_read_answers_400_with_problem_details()
    {
        using var throwing = factory.WithWebHostBuilder(b => b.ConfigureServices(services =>
            services.Configure<RouteHandlerOptions>(o => o.ThrowOnBadRequest = true)));
        var s = await factory.CreateCampaignScenarioAsync();
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var session = await s.Dm.CreateSessionAsync(s.CampaignId);
        var client = throwing.CreateClient();
        client.DefaultRequestHeaders.Authorization = s.Dm.Client.DefaultRequestHeaders.Authorization;

        var listAsId = await PostAsync(client, $"/api/v1/shops/{shop.Id}/items", "{\"templateId\": [], \"price\": 1}");
        var cutShort = await PostAsync(client, $"/api/v1/shops/{shop.Id}/items", "{\"templateId\": ");
        var noNotice = await PostAsync(client, $"/api/v1/sessions/{session.Id}/notify", "");

        foreach (var response in new[] { listAsId, cutShort, noNotice })
        {
            Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
            Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
            var problem = (await response.Content.ReadFromJsonAsync<ProblemDetails>())!;
            Assert.Equal((400, "The request is not valid."), (problem.Status, problem.Title));
        }
    }

    [Fact]
    public async Task Notifying_a_session_without_text_answers_400()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var session = await s.Dm.CreateSessionAsync(s.CampaignId);
        var url = $"/api/v1/sessions/{session.Id}/notify";

        foreach (var json in new[] { "{}", "{\"subject\": \"Aviso\"}", "{\"subject\": \"Aviso\", \"message\": \"  \"}", "null" })
        {
            var response = await PostAsync(s.Dm.Client, url, json);
            Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
            Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
        }

        Assert.Empty(factory.Emails.SentTo(s.Player.Email));
    }

    private static Task<HttpResponseMessage> PostAsync(HttpClient client, string url, string json) =>
        client.PostAsync(url, new StringContent(json, Encoding.UTF8, "application/json"));
}
