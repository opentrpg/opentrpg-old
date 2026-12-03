using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Lore;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed partial class LoreEndpointsTests
{
    [Fact]
    public async Task Deleting_an_entry_moves_its_children_to_the_root()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var parent = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Padre");
        var child = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Hija", parentId: parent.Id);
        var grandChild = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Nieta", parentId: child.Id);
        Assert.Equal(parent.Id, child.ParentId);

        var delete = await scenario.Dm.Client.DeleteAsync($"/api/v1/lore/{parent.Id}");

        Assert.Equal(HttpStatusCode.NoContent, delete.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Dm.Client.GetAsync($"/api/v1/lore/{parent.Id}")).StatusCode);
        var movedChild = await scenario.Dm.Client.GetFromJsonAsync<LoreEntryDto>($"/api/v1/lore/{child.Id}");
        var untouched = await scenario.Dm.Client.GetFromJsonAsync<LoreEntryDto>($"/api/v1/lore/{grandChild.Id}");
        Assert.Null(movedChild!.ParentId);
        Assert.Equal(child.Id, untouched!.ParentId);
    }

    [Fact]
    public async Task Update_changes_fields_keeps_the_slug_and_moves_entries_without_cycles()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var parent = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Padre");
        var child = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Hija", parentId: parent.Id);
        var url = $"/api/v1/lore/{child.Id}";

        var patch = await scenario.Dm.Client.PatchAsJsonAsync(url, new { title = "Nuevo título", category = "Quest", contentMarkdown = "otro", visibility = "DmOnly", sortOrder = 7 });

        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        var updated = (await patch.Content.ReadFromJsonAsync<LoreEntryDto>())!;
        Assert.Equal("Nuevo título", updated.Title);
        Assert.Equal("hija", updated.Slug);
        Assert.Equal("Quest", updated.Category);
        Assert.Equal("DmOnly", updated.Visibility);
        Assert.Equal(7, updated.SortOrder);
        Assert.Equal(parent.Id, updated.ParentId);

        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PatchAsJsonAsync($"/api/v1/lore/{parent.Id}", new { parentId = child.Id })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PatchAsJsonAsync(url, new { parentId = child.Id })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PatchAsJsonAsync(url, new { parentId = Guid.NewGuid() })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PatchAsJsonAsync(url, new { category = "Dragon" })).StatusCode);

        var root = await scenario.Dm.Client.PatchAsJsonAsync(url, new { parentId = (Guid?)null });
        Assert.Null((await root.Content.ReadFromJsonAsync<LoreEntryDto>())!.ParentId);
    }

    [Fact]
    public async Task Attachments_reference_campaign_files_and_are_deleted_with_their_entry()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var entry = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Con adjuntos");
        var image = await scenario.Dm.UploadOkAsync(Png(), "LoreAttachment", scenario.CampaignId, fileName: "retrato.png");
        var pdf = await scenario.Dm.UploadOkAsync(Pdf(), "LoreAttachment", scenario.CampaignId, fileName: "nota.pdf");
        var url = $"/api/v1/lore/{entry.Id}/attachments";

        var added = await scenario.Dm.Client.PostAsJsonAsync(url, new { fileId = image.Id, caption = "  Su cara  " });
        await scenario.Dm.Client.PostAsJsonAsync(url, new { fileId = pdf.Id });

        Assert.Equal(HttpStatusCode.Created, added.StatusCode);
        var attachment = (await added.Content.ReadFromJsonAsync<LoreAttachmentDto>())!;
        Assert.Equal("Su cara", attachment.Caption);
        Assert.Equal(image.Url, attachment.Url);
        Assert.Equal("retrato.png", attachment.FileName);

        var read = await scenario.Player.Client.GetFromJsonAsync<LoreEntryDto>($"/api/v1/lore/{entry.Id}");
        Assert.Equal(["retrato.png", "nota.pdf"], read!.Attachments.Select(a => a.FileName));

        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Dm.Client.DeleteAsync($"{url}/{attachment.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Dm.Client.DeleteAsync($"{url}/{attachment.Id}")).StatusCode);
        Assert.False(await scenario.Dm.FileExistsAsync(image.Id));
        Assert.True(await scenario.Dm.FileExistsAsync(pdf.Id));

        await scenario.Dm.Client.DeleteAsync($"/api/v1/lore/{entry.Id}");
        Assert.False(await scenario.Dm.FileExistsAsync(pdf.Id));
    }

    [Fact]
    public async Task Attachment_files_must_be_lore_attachments_of_the_same_campaign_and_players_cannot_add_them()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var foreign = await factory.CreateCampaignScenarioAsync();
        var entry = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Entrada");
        var url = $"/api/v1/lore/{entry.Id}/attachments";
        var own = await scenario.Dm.UploadOkAsync(Png(), "LoreAttachment", scenario.CampaignId);
        var map = await scenario.Dm.UploadOkAsync(Png(), "MapImage", scenario.CampaignId);
        var foreignFile = await foreign.Dm.UploadOkAsync(Png(), "LoreAttachment", foreign.CampaignId);

        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsJsonAsync(url, new { fileId = foreignFile.Id })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsJsonAsync(url, new { fileId = map.Id })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsJsonAsync(url, new { fileId = Guid.NewGuid() })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.PostAsJsonAsync(url, new { fileId = own.Id })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.PostAsJsonAsync(url, new { fileId = own.Id })).StatusCode);
    }

    [Fact]
    public async Task Cover_must_be_an_image_of_the_campaign_and_is_released_when_replaced()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var cover = await scenario.Dm.UploadOkAsync(Png(), "LoreAttachment", scenario.CampaignId);
        var pdf = await scenario.Dm.UploadOkAsync(Pdf(), "LoreAttachment", scenario.CampaignId);

        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsJsonAsync(
            $"{scenario.Url}/lore", new { title = "T", category = "Place", contentMarkdown = "", visibility = "Players", coverFileId = pdf.Id })).StatusCode);

        var created = await scenario.Dm.Client.PostAsJsonAsync(
            $"{scenario.Url}/lore", new { title = "Con portada", category = "Place", contentMarkdown = "", visibility = "Players", coverFileId = cover.Id });
        var entry = (await created.Content.ReadFromJsonAsync<LoreEntryDto>())!;
        Assert.Equal(cover.Url, entry.CoverUrl);
        Assert.Equal(cover.Url, (await scenario.Player.Client.GetFromJsonAsync<List<LoreSummaryDto>>($"{scenario.Url}/lore"))!.Single().CoverUrl);

        var removed = await scenario.Dm.Client.PatchAsJsonAsync($"/api/v1/lore/{entry.Id}", new { coverFileId = (Guid?)null });
        Assert.Null((await removed.Content.ReadFromJsonAsync<LoreEntryDto>())!.CoverFileId);
        Assert.False(await scenario.Dm.FileExistsAsync(cover.Id));
    }
}
