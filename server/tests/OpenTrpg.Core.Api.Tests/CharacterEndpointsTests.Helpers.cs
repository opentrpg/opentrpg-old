using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Core.Api.Tests;

public partial class CharacterEndpointsTests
{
    private static string CharactersUrl(Guid campaignId) => $"/api/v1/campaigns/{campaignId}/characters";

    private static string CharacterUrl(Guid id) => $"/api/v1/characters/{id}";

    private static string Dnd5eCharacterUrl(Guid id) => $"/api/v1/systems/dnd5e/characters/{id}";

    private static string SheetUrl(Guid id) => $"{Dnd5eCharacterUrl(id)}/sheet";

    private static string OwnerUrl(Guid id) => $"{CharacterUrl(id)}/owner";

    private static async Task<CharacterDetailDto> PutOwnerAsync(SignedInUser actor, Guid id, object body)
    {
        var response = await actor.Client.PutAsJsonAsync(OwnerUrl(id), body);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static async Task<CharacterDetailDto> CreateAsync(SignedInUser actor, Guid campaignId, object body)
    {
        var response = await actor.Client.PostAsJsonAsync(CharactersUrl(campaignId), body);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var character = (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal($"/api/v1/characters/{character.Id}", response.Headers.Location?.OriginalString);
        return character;
    }

    private static async Task<IReadOnlyList<CharacterSummaryDto>> ListAsync(SignedInUser actor, Guid campaignId)
    {
        var response = await actor.Client.GetAsync(CharactersUrl(campaignId));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<List<CharacterSummaryDto>>())!;
    }

    private static async Task<CharacterDetailDto> GetDetailAsync(SignedInUser actor, Guid id)
    {
        var response = await actor.Client.GetAsync(CharacterUrl(id));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static async Task<CharacterDetailDto> PatchSheetAsync(SignedInUser actor, Guid id, object patch)
    {
        var response = await actor.Client.PatchAsJsonAsync(SheetUrl(id), patch);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static async Task<ChangeRequestDto> PatchSheetForApprovalAsync(SignedInUser actor, Guid id, object patch)
    {
        var response = await actor.Client.PatchAsJsonAsync(SheetUrl(id), patch);
        Assert.Equal(HttpStatusCode.Accepted, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
    }

    private static async Task<CharacterDetailDto> PatchCombatAsync(SignedInUser actor, Guid id, object body)
    {
        var response = await actor.Client.PatchAsJsonAsync($"{Dnd5eCharacterUrl(id)}/combat", body);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static async Task<CharacterDetailDto> PostAsync(SignedInUser actor, string url, object? body)
    {
        var response = body is null ? await actor.Client.PostAsync(url, null) : await actor.Client.PostAsJsonAsync(url, body);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static async Task<CharacterDetailDto> ActivateAsync(SignedInUser dm, Guid id)
    {
        await dm.Client.AnswerClassChoicesAsync(id);
        return await PostAsync(dm, $"{CharacterUrl(id)}/activate", null);
    }

    private static async Task ReadyAsync(SignedInUser owner, Guid id, string classIndex = "barbarian", int level = 1)
    {
        await PatchSheetAsync(owner, id, new { raceIndex = "half-orc", classes = new[] { new { classIndex, level } } });
        await owner.Client.AnswerClassChoicesAsync(id);
    }

    private static async Task<ChangeRequestDto> SubmitAsync(SignedInUser owner, Guid id)
    {
        var response = await owner.Client.PostAsync($"{CharacterUrl(id)}/submit", null);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
    }

    private static async Task<ChangeRequestDto> ApproveAsync(SignedInUser dm, Guid requestId)
    {
        var response = await dm.Client.PostAsync($"/api/v1/change-requests/{requestId}/approve", null);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
    }

    private static async Task<ChangeRequestDto> GetChangeRequestAsync(SignedInUser actor, Guid requestId)
    {
        var response = await actor.Client.GetAsync($"/api/v1/change-requests/{requestId}");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
    }

    private static async Task<IReadOnlyList<ChangeRequestDto>> ListChangeRequestsAsync(SignedInUser actor, Guid campaignId, string? status)
    {
        var url = $"/api/v1/campaigns/{campaignId}/change-requests" + (status is null ? string.Empty : $"?status={status}");
        var response = await actor.Client.GetAsync(url);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<List<ChangeRequestDto>>())!;
    }
}
