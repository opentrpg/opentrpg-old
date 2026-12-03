using OpenTrpg.Core.Application.Resources;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Items;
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

public sealed partial class ImportCampaignHandler
{
    private async Task<ImportPlan> PlanAsync(CampaignArchiveReader reader, User user, bool isAdmin, CancellationToken cancellationToken)
    {
        var manifest = reader.ReadJson(CampaignArchiveFormat.ManifestEntry, required: true)!;
        if (ArchiveJson.OptionalString(manifest, "format", 64) != CampaignArchiveFormat.Format)
        {
            throw CampaignArchiveErrors.Invalid(Strings.ArchiveNotCampaign);
        }

        if (ArchiveJson.OptionalInt(manifest, "version") != CampaignArchiveFormat.Version)
        {
            throw CampaignArchiveErrors.Invalid(Strings.ArchiveVersionUnsupported);
        }

        var systemId = ArchiveJson.String(manifest, "systemId", Campaign.SystemIdMaxLength);
        var system = systems.Find(systemId) ?? throw CampaignArchiveErrors.UnknownSystem(systemId);

        var now = clock.UtcNow;
        var data = reader.ReadJson(CampaignArchiveFormat.CampaignEntry, required: true)!;
        var systemData = reader.ReadJson(CampaignArchiveFormat.SystemEntry(system.Id), required: false);
        var details = ArchiveJson.Object(data, "campaign");

        var campaign = Campaign.Create(
            ArchiveJson.String(details, "name", Campaign.NameMaxLength),
            ArchiveJson.OptionalString(details, "description", Campaign.DescriptionMaxLength),
            user.Id,
            system.Id,
            now,
            ArchiveJson.OptionalString(details, "timeZoneId", 64) is { } zone && CampaignSchedule.IsValidTimeZone(zone) ? zone : null);
        var offsets = details["reminderOffsetsMinutes"] is JsonArray list
            ? list.Select(o => o is JsonValue v && v.TryGetValue<int>(out var minutes) ? minutes : throw CampaignArchiveErrors.Invalid(Strings.ArchiveRemindersInvalid)).ToList()
            : null;
        campaign.UpdateSettings(
            user.Id,
            null,
            offsets is not null && CampaignSchedule.AreValidOffsets(offsets) ? offsets : null,
            now,
            ArchiveJson.OptionalBool(details, "playersCanTakeFromStash"));
        if (ArchiveJson.OptionalLong(details, "stashMoney") is { } stash && stash > 0)
        {
            if (stash > Campaign.MaxStashMoney)
            {
                throw CampaignArchiveErrors.Invalid(MoneyLimits.StashTooHighMessage(system.Currency));
            }

            campaign.AdjustStashMoney(stash, now);
        }

        var members = ArchiveJson.Objects(data, "members")
            .Select(m => new ArchiveMember(
                ArchiveJson.String(m, "exportId", 16),
                ArchiveJson.OptionalString(m, "displayName", User.DisplayNameMaxLength) ?? string.Empty,
                ArchiveJson.OptionalString(m, "role", 16)))
            .ToList();
        var context = new CampaignArchiveImportContext(campaign.Id, user.Id, now, members);

        var plan = new ImportPlan(campaign, context, system.Id, system.Info.Name)
        {
            ServerVersion = ArchiveJson.OptionalString(manifest, "serverVersion", 64),
            ExportedAt = ArchiveJson.OptionalDate(manifest, "exportedAt"),
        };

        await PlanPacksAsync(plan, manifest, cancellationToken);
        PlanFiles(plan, reader, data);
        await PlanDocumentsAsync(plan, reader, data, isAdmin, cancellationToken);

        plan.Entities.AddRange(await store.BuildAsync(ArchiveJson.OptionalObject(data, "tables") ?? [], context, cancellationToken));
        PlanFogs(plan, reader, data);

        if (systemData is not null)
        {
            var contributor = contributors.FirstOrDefault(c => string.Equals(c.SystemId, system.Id, StringComparison.Ordinal));
            if (contributor is null)
            {
                context.Warn(Strings.ArchiveSystemDataUnreadable);
            }
            else
            {
                plan.Entities.AddRange(await contributor.ImportAsync(systemData, context, cancellationToken));
            }
        }

        foreach (var session in plan.Entities.OfType<GameSession>())
        {
            session.SyncReminders(campaign.ReminderOffsetsMinutes, now);
        }

        return plan;
    }

    private async Task PlanPacksAsync(ImportPlan plan, JsonObject manifest, CancellationToken cancellationToken)
    {
        var installed = (await packs.ListBySystemAsync(plan.SystemId, cancellationToken)).ToDictionary(p => p.Id, StringComparer.Ordinal);
        foreach (var pack in ArchiveJson.Objects(manifest, "contentPacks"))
        {
            var id = ArchiveJson.String(pack, "id", ContentPack.IdMaxLength);
            var version = ArchiveJson.OptionalString(pack, "version", ContentPack.VersionMaxLength) ?? string.Empty;
            var name = ArchiveJson.OptionalString(pack, "name", ContentPack.NameMaxLength) ?? id;
            if (plan.Packs.Any(p => p.Id == id))
            {
                continue;
            }

            if (!installed.TryGetValue(id, out var local))
            {
                plan.Packs.Add(new ArchivePackStatusDto(id, name, version, "missing", null));
                continue;
            }

            plan.Packs.Add(new ArchivePackStatusDto(id, name, version, local.Version == version ? "ok" : "version", local.Version));
            if (!local.IsBase)
            {
                plan.EnabledPacks.Add(id);
            }
        }

        if (plan.Packs.Any(p => p.Status == "missing"))
        {
            plan.Context.Warn(
                Strings.ArchivePacksMissingWarning);
        }

        if (plan.Packs.Any(p => p.Status == "version"))
        {
            plan.Context.Warn(Strings.ArchivePacksVersionWarning);
        }
    }

    private sealed record CheckedFile(string Path, string ContentType, ImageSize? Size);

    private sealed record PendingFile(Guid Id, Guid? CampaignId, FileKind Kind, string FileName, CheckedFile Checked);

    private sealed class ImportPlan(Campaign campaign, CampaignArchiveImportContext context, string systemId, string systemName)
    {
        public Campaign Campaign { get; } = campaign;

        public CampaignArchiveImportContext Context { get; } = context;

        public string SystemId { get; } = systemId;

        public string? ServerVersion { get; init; }

        public DateTimeOffset? ExportedAt { get; init; }

        public List<ArchivePackStatusDto> Packs { get; } = [];

        public List<string> EnabledPacks { get; } = [];

        public List<PendingFile> Files { get; } = [];

        public List<LibraryDocument> Documents { get; } = [];

        public List<object> Entities { get; } = [];

        public List<MapFog> Fogs { get; } = [];

        public int UnassignedCharacters => Entities.OfType<Character>().Count(c => c.IsAwaitingAssignment);

        public CampaignArchivePreviewDto Preview(long sizeBytes, long uncompressedBytes) => new(
            Campaign.Name,
            SystemId,
            systemName,
            ServerVersion,
            ExportedAt,
            Context.Counts,
            Packs,
            Packs.Any(p => p.Status == "missing"),
            UnassignedCharacters,
            sizeBytes,
            uncompressedBytes,
            Context.Warnings);
    }
}
