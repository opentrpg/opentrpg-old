using OpenTrpg.Core.Application.Resources;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Domain.Library;
using OpenTrpg.Core.Domain.Maps;
using OpenTrpg.Core.Domain.Sessions;
using OpenTrpg.Core.Domain.Users;
using Microsoft.Extensions.Logging;

namespace OpenTrpg.Core.Application.Archive;

public sealed record ArchivePackStatusDto(string Id, string Name, string Version, string Status, string? InstalledVersion);

public sealed record CampaignArchivePreviewDto(
    string Name,
    string SystemId,
    string SystemName,
    string? ServerVersion,
    DateTimeOffset? ExportedAt,
    IReadOnlyDictionary<string, int> Counts,
    IReadOnlyList<ArchivePackStatusDto> ContentPacks,
    bool MissingPacks,
    int UnassignedCharacters,
    long SizeBytes,
    long UncompressedBytes,
    IReadOnlyList<string> Warnings);

public sealed record CampaignArchiveImportResultDto(
    Guid CampaignId,
    string Name,
    string SystemId,
    int UnassignedCharacters,
    IReadOnlyDictionary<string, int> Counts,
    IReadOnlyList<string> Warnings);

public sealed record CampaignArchiveImportOutcome(CampaignArchivePreviewDto Preview, CampaignArchiveImportResultDto? Result);

public sealed partial class ImportCampaignHandler(
    IUserRepository users,
    IGameSystemRegistry systems,
    IContentPackRepository packs,
    ICampaignArchiveStore store,
    IEnumerable<ICampaignArchiveContributor> contributors,
    IFileStorage storage,
    ICampaignArchiveLimits limits,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock,
    FileCleanup cleanup,
    ILogger<ImportCampaignHandler> logger)
{
    public async Task<CampaignArchiveImportOutcome> HandleAsync(
        Guid currentUserId, bool isAdmin, Stream archive, bool dryRun, bool allowMissingPacks, CancellationToken cancellationToken = default)
    {
        var user = await users.GetByIdAsync(currentUserId, cancellationToken) ?? throw AppException.Unauthorized(Strings.AuthSessionInvalid);
        if (!user.IsActive)
        {
            throw AppException.Forbidden(Strings.AccountDisabled);
        }

        if (archive.Length > limits.MaxArchiveBytes)
        {
            throw AppException.PayloadTooLarge(string.Format(Strings.ArchiveTooBig, limits.MaxArchiveBytes / (1024 * 1024)));
        }

        using var reader = CampaignArchiveReader.Open(archive, limits);
        try
        {
            var plan = await PlanAsync(reader, user, isAdmin, cancellationToken);
            var preview = plan.Preview(archive.Length, reader.DeclaredUncompressedBytes);
            if (dryRun)
            {
                return new CampaignArchiveImportOutcome(preview, null);
            }

            if (preview.MissingPacks && !allowMissingPacks)
            {
                throw AppException.Validation(
                    "allowMissingPacks",
                    Strings.ArchiveMissingPacks,
                    "missing-packs");
            }

            var result = await SaveAsync(plan, user, cancellationToken);
            return new CampaignArchiveImportOutcome(preview, result);
        }
        catch (DomainException exception)
        {
            throw CampaignArchiveErrors.Invalid(exception.Message);
        }
    }

    private async Task<CampaignArchiveImportResultDto> SaveAsync(ImportPlan plan, User user, CancellationToken cancellationToken)
    {
        var context = plan.Context;
        var saved = new List<string>();
        try
        {
            var stored = new List<StoredFile>();
            foreach (var file in plan.Files)
            {
                await using var content = File.OpenRead(file.Checked.Path);
                var location = await storage.SaveAsync(file.Id, FileContent.ExtensionFor(file.Checked.ContentType), content, context.Now, cancellationToken);
                saved.Add(location.StoragePath);
                stored.Add(StoredFile.Create(
                    file.Id,
                    file.CampaignId,
                    user.Id,
                    file.FileName,
                    file.Checked.ContentType,
                    location.SizeBytes,
                    location.Sha256,
                    file.Kind,
                    location.StoragePath,
                    file.Checked.Size?.Width,
                    file.Checked.Size?.Height,
                    context.Now));
            }

            store.Stage([plan.Campaign]);
            store.Stage(stored);
            store.Stage(plan.Documents);
            store.Stage(plan.Entities);
            store.Stage(plan.Fogs);
            store.Stage(plan.EnabledPacks.Select(id => new CampaignContentPack
            {
                CampaignId = plan.Campaign.Id,
                PackId = id,
                EnabledAt = context.Now,
                EnabledByUserId = user.Id,
            }));
            await unitOfWork.SaveChangesAsync(cancellationToken);
        }
        catch
        {
            await cleanup.DeleteFromDiskAsync(saved);
            throw;
        }

        logger.LogInformation(
            "User {UserId} imported campaign {CampaignId} ({Files} files, {Entities} rows).", user.Id, plan.Campaign.Id, plan.Files.Count, plan.Entities.Count);
        return new CampaignArchiveImportResultDto(plan.Campaign.Id, plan.Campaign.Name, plan.SystemId, plan.UnassignedCharacters, context.Counts, context.Warnings);
    }

    private static string CleanFileName(string? fileName, string extension)
    {
        var name = (fileName ?? string.Empty).Replace('\\', '/');
        name = name[(name.LastIndexOf('/') + 1)..];
        name = new string(name.Where(c => !char.IsControl(c)).ToArray()).Trim();
        if (name.Length > StoredFile.FileNameMaxLength)
        {
            name = name[^StoredFile.FileNameMaxLength..];
        }

        return name.Length == 0 ? Strings.ArchiveDefaultImportFileName + extension : name;
    }
}
