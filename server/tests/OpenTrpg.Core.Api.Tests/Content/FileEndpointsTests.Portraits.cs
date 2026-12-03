using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using Microsoft.AspNetCore.Http.Features;
using Microsoft.AspNetCore.Server.Kestrel.Core;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed partial class FileEndpointsTests
{
    [Fact]
    public async Task Portrait_upload_is_for_the_owner_of_the_character_or_a_dm()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync();
        await scenario.Owner.AddMemberAsync(scenario.CampaignId, other, CampaignScenario.PlayerRole);
        var character = await scenario.Player.CreateCharacterAsync(scenario.CampaignId);

        Assert.Equal(HttpStatusCode.Created, (await scenario.Player.Client.UploadAsync(Png(), "Portrait", characterId: character.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.Created, (await scenario.Dm.Client.UploadAsync(Png(), "Portrait", characterId: character.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await other.Client.UploadAsync(Png(), "Portrait", characterId: character.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.UploadAsync(Png(), "Portrait", characterId: character.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Player.Client.UploadAsync(Png(), "Portrait", characterId: Guid.NewGuid())).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Player.Client.UploadAsync(Png(), "Portrait")).StatusCode);
    }

    [Fact]
    public async Task Portrait_shows_up_in_the_character_detail_and_summary_and_a_replaced_one_is_deleted()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var character = await scenario.Player.CreateCharacterAsync(scenario.CampaignId);
        Assert.Null(character.PortraitUrl);
        var first = await scenario.Player.UploadOkAsync(Png(), "Portrait", characterId: character.Id);
        var second = await scenario.Player.UploadOkAsync(Png(64, 64), "Portrait", characterId: character.Id);

        var set = await scenario.Player.Client.PatchAsJsonAsync($"/api/v1/characters/{character.Id}/portrait", new { fileId = first.Id });

        Assert.Equal(HttpStatusCode.OK, set.StatusCode);
        var detail = (await set.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal(first.Id, detail.PortraitFileId);
        Assert.Equal($"/api/v1/files/{first.Id}", detail.PortraitUrl);
        Assert.Equal($"/api/v1/files/{first.Id}", (await scenario.Dm.GetCharacterAsync(character.Id)).PortraitUrl);

        var list = await scenario.Dm.Client.GetFromJsonAsync<List<CharacterSummaryDto>>($"/api/v1/campaigns/{scenario.CampaignId}/characters");
        Assert.Equal($"/api/v1/files/{first.Id}", list!.Single().PortraitUrl);
        Assert.True(await scenario.Player.FileExistsAsync(first.Id));

        var replace = await scenario.Dm.Client.PatchAsJsonAsync($"/api/v1/characters/{character.Id}/portrait", new { fileId = second.Id });
        Assert.Equal(HttpStatusCode.OK, replace.StatusCode);
        Assert.False(await scenario.Player.FileExistsAsync(first.Id));
        Assert.True(await scenario.Player.FileExistsAsync(second.Id));

        var clear = await scenario.Player.Client.PatchAsJsonAsync($"/api/v1/characters/{character.Id}/portrait", new { fileId = (Guid?)null });
        Assert.Null((await clear.Content.ReadFromJsonAsync<CharacterDetailDto>())!.PortraitUrl);
        Assert.False(await scenario.Player.FileExistsAsync(second.Id));
    }

    [Fact]
    public async Task Setting_a_portrait_checks_permissions_and_the_file()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync();
        await scenario.Owner.AddMemberAsync(scenario.CampaignId, other, CampaignScenario.PlayerRole);
        var character = await scenario.Player.CreateCharacterAsync(scenario.CampaignId);
        var portrait = await scenario.Dm.UploadOkAsync(Png(), "Portrait", characterId: character.Id);
        var mapImage = await scenario.Dm.UploadOkAsync(Png(), "MapImage", scenario.CampaignId);
        var otherCampaign = await factory.CreateCampaignScenarioAsync();
        var foreignCharacter = await otherCampaign.Player.CreateCharacterAsync(otherCampaign.CampaignId);
        var foreignPortrait = await otherCampaign.Dm.UploadOkAsync(Png(), "Portrait", characterId: foreignCharacter.Id);
        var url = $"/api/v1/characters/{character.Id}/portrait";

        Assert.Equal(HttpStatusCode.Forbidden, (await other.Client.PatchAsJsonAsync(url, new { fileId = portrait.Id })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.PatchAsJsonAsync(url, new { fileId = portrait.Id })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Player.Client.PatchAsJsonAsync(url, new { fileId = mapImage.Id })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Player.Client.PatchAsJsonAsync(url, new { fileId = foreignPortrait.Id })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Player.Client.PatchAsJsonAsync(url, new { fileId = Guid.NewGuid() })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await scenario.Player.Client.PatchAsJsonAsync(url, new { fileId = portrait.Id })).StatusCode);
    }

    [Fact]
    public async Task Deleting_a_campaign_removes_its_files_from_disk()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var stored = await scenario.Dm.UploadOkAsync(Png(), "MapImage", scenario.CampaignId);
        var today = DateTime.UtcNow;
        var path = Path.Combine(factory.FilesRoot, today.ToString("yyyy"), today.ToString("MM"), $"{stored.Id}.png");
        Assert.True(File.Exists(path));

        var delete = await scenario.Owner.Client.DeleteAsync(scenario.Url);

        Assert.Equal(HttpStatusCode.NoContent, delete.StatusCode);
        Assert.False(File.Exists(path));
    }
}
