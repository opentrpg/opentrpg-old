using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Domain.Lore;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Lore;

public static class LoreErrors
{
    public static AppException EntryNotFound() => AppException.NotFound(Strings.LoreEntryNotFound);
}

public sealed record LoadedLoreEntry(LoreEntry Entry, CampaignRole Role)
{
    public bool IsDm => Role.IsAtLeast(CampaignRole.DM);
}

public sealed class LoreLoader(ILoreRepository lore, ICampaignAccess access, IFileRepository files, CampaignFileGuard fileGuard)
{
    public async Task<LoadedLoreEntry> LoadAsync(Guid entryId, Guid actorUserId, CancellationToken cancellationToken)
    {
        var entry = await lore.GetWithAttachmentsAsync(entryId, cancellationToken) ?? throw LoreErrors.EntryNotFound();
        var role = await access.GetRoleAsync(entry.CampaignId, actorUserId, cancellationToken) ?? throw LoreErrors.EntryNotFound();
        var loaded = new LoadedLoreEntry(entry, role);
        return !loaded.IsDm && entry.Visibility == ContentVisibility.DmOnly ? throw LoreErrors.EntryNotFound() : loaded;
    }

    public async Task<LoreEntry> LoadForDmAsync(Guid entryId, Guid actorUserId, CancellationToken cancellationToken)
    {
        var loaded = await LoadAsync(entryId, actorUserId, cancellationToken);
        return loaded.IsDm ? loaded.Entry : throw AppException.Forbidden(Strings.LoreOnlyDmCanEdit);
    }

    public async Task<LoreEntryDto> ToDtoAsync(LoreEntry entry, CancellationToken cancellationToken)
    {
        var fileIds = entry.Attachments.Select(a => a.FileId).ToList();
        var byId = (await files.ListByIdsAsync(fileIds, cancellationToken)).ToDictionary(f => f.Id);
        var attachments = entry.Attachments
            .Where(a => byId.ContainsKey(a.FileId))
            .OrderBy(a => a.CreatedAt)
            .ThenBy(a => a.Id)
            .Select(a => LoreAttachmentDto.From(a, byId[a.FileId]))
            .ToList();

        return new LoreEntryDto(
            entry.Id,
            entry.CampaignId,
            entry.Title,
            entry.Slug,
            entry.Category.ToString(),
            entry.ContentMarkdown,
            entry.Visibility.ToString(),
            entry.ParentId,
            entry.SortOrder,
            entry.CoverFileId,
            FileUrls.For(entry.CoverFileId),
            entry.CreatedByUserId,
            entry.CreatedAt,
            entry.UpdatedAt,
            attachments);
    }

    public async Task EnsureParentAsync(Guid campaignId, Guid parentId, CancellationToken cancellationToken)
    {
        if (await lore.FindInCampaignAsync(campaignId, parentId, cancellationToken) is null)
        {
            throw AppException.Validation("parentId", Strings.LoreParentNotFound);
        }
    }

    public Task EnsureCoverAsync(Guid campaignId, Guid fileId, CancellationToken cancellationToken) =>
        fileGuard.RequireAsync(campaignId, fileId, FileKind.LoreAttachment, "coverFileId", Strings.LoreCoverMustBeImage, imageOnly: true, cancellationToken);
}
