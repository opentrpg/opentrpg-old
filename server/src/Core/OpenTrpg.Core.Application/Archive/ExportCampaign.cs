using OpenTrpg.Core.Application.Resources;
using System.IO.Compression;
using System.Security.Cryptography;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Campaigns;
using Microsoft.Extensions.Logging;

namespace OpenTrpg.Core.Application.Archive;

public sealed record CampaignArchiveDownload(Stream Content, string FileName);

public sealed partial class ExportCampaignHandler(
    ICampaignRepository campaigns,
    IUserRepository users,
    IContentPackRepository packs,
    ICampaignArchiveStore store,
    IEnumerable<ICampaignArchiveContributor> contributors,
    IFileStorage storage,
    IDateTimeProvider clock,
    ILogger<ExportCampaignHandler> logger)
{
    internal static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web) { WriteIndented = false };

    public static string ServerVersion { get; } = typeof(ExportCampaignHandler).Assembly.GetName().Version?.ToString(3) ?? "0.0.0";

    public async Task<CampaignArchiveDownload> HandleAsync(Guid currentUserId, bool isAdmin, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var campaign = await campaigns.GetByIdAsync(campaignId, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();
        var members = await campaigns.ListMembersAsync(campaignId, cancellationToken);
        var role = members.FirstOrDefault(m => m.UserId == currentUserId)?.Role;
        if (!isAdmin && role is null)
        {
            throw CampaignErrors.CampaignNotFound();
        }

        if (!isAdmin && role != nameof(CampaignRole.Owner))
        {
            throw AppException.Forbidden(Strings.ArchiveExportForbidden);
        }

        var context = new CampaignArchiveExportContext(campaign.Id, campaign.SystemId);
        foreach (var member in members)
        {
            context.AddMember(member.UserId, member.DisplayName, member.Role);
        }

        var data = await store.ExportAsync(context, cancellationToken);
        var contributor = contributors.FirstOrDefault(c => string.Equals(c.SystemId, campaign.SystemId, StringComparison.Ordinal));
        var systemData = contributor is null ? null : await contributor.ExportAsync(context, cancellationToken);
        if (context.UnnamedUsers.Count > 0)
        {
            context.NameUsers(await users.GetDisplayNamesAsync(context.UnnamedUsers, cancellationToken));
        }

        var enabled = (await packs.ListEnabledAsync(campaign.Id, cancellationToken)).ToHashSet(StringComparer.Ordinal);
        var activePacks = (await packs.ListBySystemAsync(campaign.SystemId, cancellationToken))
            .Where(p => enabled.Contains(p.Id))
            .OrderBy(p => p.Id, StringComparer.Ordinal)
            .Select(p => new JsonObject { ["id"] = p.Id, ["version"] = p.Version, ["name"] = p.Name })
            .ToList();

        var now = clock.UtcNow;
        var blobs = new Dictionary<string, Func<Stream?>>(StringComparer.Ordinal);
        var files = new JsonArray();
        foreach (var file in data.Files)
        {
            blobs.TryAdd(file.Sha256, () => storage.OpenRead(file.StoragePath));
            files.Add(new JsonObject
            {
                ["id"] = file.Id,
                ["kind"] = file.Kind.ToString(),
                ["fileName"] = file.FileName,
                ["contentType"] = file.ContentType,
                ["sha256"] = file.Sha256,
                ["sizeBytes"] = file.SizeBytes,
                ["widthPx"] = file.WidthPx,
                ["heightPx"] = file.HeightPx,
                ["createdAt"] = file.CreatedAt,
            });
        }

        var fogs = new JsonArray();
        foreach (var fog in data.Fogs)
        {
            var sha = Convert.ToHexStringLower(SHA256.HashData(fog.Png));
            var png = fog.Png;
            blobs.TryAdd(sha, () => new MemoryStream(png, writable: false));
            fogs.Add(new JsonObject { ["mapId"] = fog.MapId, ["sha256"] = sha, ["widthPx"] = fog.WidthPx, ["heightPx"] = fog.HeightPx });
        }

        var documents = new JsonArray();
        foreach (var (document, file) in data.Documents)
        {
            if (!document.IsSystem)
            {
                blobs.TryAdd(file.Sha256, () => storage.OpenRead(file.StoragePath));
            }

            documents.Add(new JsonObject
            {
                ["id"] = document.Id,
                ["title"] = document.Title,
                ["description"] = document.Description,
                ["category"] = document.Category.ToString(),
                ["pageCount"] = document.PageCount,
                ["isSystem"] = document.IsSystem,
                ["file"] = new JsonObject { ["fileName"] = file.FileName, ["sha256"] = file.Sha256, ["sizeBytes"] = file.SizeBytes },
            });
        }

        var counts = new JsonObject();
        foreach (var (kind, count) in data.Counts.OrderBy(c => c.Key, StringComparer.Ordinal))
        {
            counts[kind] = count;
        }

        counts["members"] = members.Count;
        counts["files"] = data.Files.Count;

        var manifest = new JsonObject
        {
            ["format"] = CampaignArchiveFormat.Format,
            ["version"] = CampaignArchiveFormat.Version,
            ["systemId"] = campaign.SystemId,
            ["serverVersion"] = ServerVersion,
            ["exportedAt"] = now,
            ["name"] = campaign.Name,
            ["contentPacks"] = new JsonArray([.. activePacks]),
            ["counts"] = counts,
        };

        var campaignJson = new JsonObject
        {
            ["campaign"] = new JsonObject
            {
                ["name"] = campaign.Name,
                ["description"] = campaign.Description,
                ["timeZoneId"] = campaign.TimeZoneId,
                ["reminderOffsetsMinutes"] = new JsonArray([.. campaign.ReminderOffsetsMinutes.Select(o => (JsonNode)o)]),
                ["playersCanTakeFromStash"] = campaign.PlayersCanTakeFromStash,
                ["stashMoney"] = campaign.StashMoney,
                ["createdAt"] = campaign.CreatedAt,
            },
            ["members"] = new JsonArray([.. context.Members.OrderBy(m => m.ExportId.Length).ThenBy(m => m.ExportId, StringComparer.Ordinal)
                .Select(m => (JsonNode)new JsonObject { ["exportId"] = m.ExportId, ["displayName"] = m.DisplayName, ["role"] = m.Role })]),
            ["files"] = files,
            ["fogs"] = fogs,
            ["libraryDocuments"] = documents,
            ["tables"] = data.Tables,
        };

        var path = Path.Combine(Path.GetTempPath(), $"opentrpg-export-{Guid.NewGuid():N}{CampaignArchiveFormat.FileExtension}");
        try
        {
            await using (var output = new FileStream(path, FileMode.CreateNew, FileAccess.Write, FileShare.None, 81_920, useAsync: true))
            using (var zip = new ZipArchive(output, ZipArchiveMode.Create, leaveOpen: true))
            {
                await WriteJsonAsync(zip, CampaignArchiveFormat.ManifestEntry, manifest, cancellationToken);
                await WriteJsonAsync(zip, CampaignArchiveFormat.CampaignEntry, campaignJson, cancellationToken);
                if (systemData is not null)
                {
                    await WriteJsonAsync(zip, CampaignArchiveFormat.SystemEntry(campaign.SystemId), systemData, cancellationToken);
                }

                foreach (var (sha, open) in blobs.OrderBy(b => b.Key, StringComparer.Ordinal))
                {
                    await WriteBlobAsync(zip, sha, open, cancellationToken);
                }
            }

            var content = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.Read | FileShare.Delete, 81_920, FileOptions.Asynchronous | FileOptions.DeleteOnClose);
            logger.LogInformation(
                "User {UserId} exported campaign {CampaignId} ({Bytes} bytes, {Files} files).", currentUserId, campaign.Id, content.Length, blobs.Count);
            return new CampaignArchiveDownload(content, $"{FileNameOf(campaign.Name)}-{now:yyyyMMdd}{CampaignArchiveFormat.FileExtension}");
        }
        catch
        {
            TryDelete(path);
            throw;
        }
    }
}
