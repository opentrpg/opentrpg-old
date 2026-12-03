using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Core.Domain.Catalog;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Xunit.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.SpellPreparation;

public partial class SpellPreparationEndpointsTests
{
    private static string Url(Guid id) => $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/spell-preparation";

    private static object Prepare(string classIndex, params string[] spells) => new { classes = new[] { new { classIndex, spells } } };

    private static async Task<CharacterDetailDto> ActiveAsync(CampaignScenario s, string classIndex, int level, object scores, (string Index, bool Prepared)[] spells)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, classIndex);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex, subclassIndex = (string?)null, level } },
            baseAbilities = scores,
            applyRacialBonuses = false,
            spells = spells.Select(sp => new { spellIndex = sp.Index, classIndex, isPrepared = sp.Prepared }).ToArray(),
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var activate = await s.Dm.ActivateAsync(character.Id);
        Assert.Equal(HttpStatusCode.OK, activate.StatusCode);
        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static async Task<SpellPreparationDto> GetAsync(SignedInUser actor, Guid id)
    {
        var response = await actor.Client.GetAsync(Url(id));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<SpellPreparationDto>())!;
    }

    private static Task<HttpResponseMessage> PostAsync(SignedInUser actor, Guid id, object body) => actor.Client.PostAsJsonAsync(Url(id), body);

    private static async Task<CharacterDetailDto> PrepareAsync(SignedInUser actor, Guid id, object body)
    {
        var response = await PostAsync(actor, id, body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static async Task<CharacterDetailDto> KeepAsync(SignedInUser actor, Guid id)
    {
        var response = await actor.Client.PostAsync($"{Url(id)}/keep", null);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static async Task<string> DetailAsync(HttpResponseMessage response) =>
        (await response.Content.ReadFromJsonAsync<ProblemDetails>())?.Detail ?? string.Empty;

    private static async Task<RestRequestDto> AskRestAsync(SignedInUser player, Guid characterId)
    {
        var response = await player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(characterId)}/rest-requests", new { kind = "long" });
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<RestRequestDto>())!;
    }

    private static async Task ApproveRestAsync(SignedInUser dm, Guid requestId)
    {
        var response = await dm.Client.PostAsync($"/api/v1/rest-requests/{requestId}/approve", null);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    private static async Task<PartyDto> GetPartyAsync(SignedInUser dm, Guid campaignId) =>
        (await dm.Client.GetFromJsonAsync<PartyDto>($"/api/v1/systems/dnd5e/campaigns/{campaignId}/party"))!;
}
