using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.ContentPacks;

public sealed class ListContentPacksHandler(IContentPackImporter importer)
{
    public Task<IReadOnlyList<ContentPackDto>> HandleAsync(CancellationToken cancellationToken = default) =>
        importer.ListAsync(cancellationToken);
}

public sealed class ImportContentPackHandler(IContentPackImporter importer)
{
    public Task<ContentPackImportResultDto> HandleAsync(Stream json, bool confirm, CancellationToken cancellationToken = default) =>
        importer.ImportAsync(json, confirm, cancellationToken);

    public Task<ContentPackReportDto> PreviewAsync(Stream json, CancellationToken cancellationToken = default) =>
        importer.PreviewAsync(json, cancellationToken);
}

public sealed class DeleteContentPackHandler(IContentPackImporter importer)
{
    public async Task HandleAsync(string id, CancellationToken cancellationToken = default)
    {
        if (!await importer.DeleteAsync(id, cancellationToken))
        {
            throw AppException.NotFound(Strings.ContentPackNotFound);
        }
    }
}

public sealed class ListCampaignContentPacksHandler(ICampaignAccess access, ICampaignRepository campaigns, IContentPackRepository packs, IContentTextSource texts)
{
    public async Task<IReadOnlyList<CampaignContentPackDto>> HandleAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var systemId = await campaigns.GetSystemIdAsync(campaignId, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();
        var enabled = (await packs.ListEnabledAsync(campaignId, cancellationToken)).ToHashSet(StringComparer.Ordinal);
        var resolved = await texts.GetAsync(cancellationToken);
        return (await packs.ListBySystemAsync(systemId, cancellationToken))
            .OrderByDescending(p => p.IsBase)
            .ThenBy(p => p.Name, StringComparer.CurrentCultureIgnoreCase)
            .ThenBy(p => p.Id, StringComparer.Ordinal)
            .Select(p => CampaignContentPackDto.From(p, p.IsBase || enabled.Contains(p.Id), resolved))
            .ToList();
    }
}

public sealed class SetCampaignContentPacksHandler(
    ICampaignAccess access,
    ICampaignRepository campaigns,
    IContentPackRepository packs,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock,
    IContentTextSource texts)
{
    public const string UnknownPackCode = "unknown-pack";
    public const string MissingRequirementCode = "missing-requirement";

    public async Task<IReadOnlyList<CampaignContentPackDto>> HandleAsync(
        Guid currentUserId,
        Guid campaignId,
        SetCampaignContentPacksRequest request,
        CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var systemId = await campaigns.GetSystemIdAsync(campaignId, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();
        var available = (await packs.ListBySystemAsync(systemId, cancellationToken)).ToDictionary(p => p.Id, StringComparer.Ordinal);

        var requested = (request.PackIds ?? [])
            .Select(id => id?.Trim() ?? string.Empty)
            .Distinct(StringComparer.Ordinal)
            .ToList();
        if (requested.Count > ContentPackLimits.MaxEnabledPerCampaign)
        {
            throw AppException.Validation("packIds", string.Format(Strings.ContentPackTooManyEnabled, ContentPackLimits.MaxEnabledPerCampaign));
        }

        if (requested.FirstOrDefault(id => !available.ContainsKey(id)) is { } unknown)
        {
            throw AppException.Validation("packIds", string.Format(Strings.ContentPackUnknownForSystem, unknown), UnknownPackCode);
        }

        var resolved = await texts.GetAsync(cancellationToken);
        string Shown(Domain.Catalog.ContentPack pack) => resolved.Name(pack.Id, pack.LocalizedJson, pack.Name);
        var enabled = requested.Where(id => !available[id].IsBase).ToHashSet(StringComparer.Ordinal);
        foreach (var id in enabled)
        {
            if (available[id].Requires.FirstOrDefault(r => !enabled.Contains(r) && !(available.TryGetValue(r, out var required) && required.IsBase)) is { } missing)
            {
                throw AppException.Validation(
                    "packIds",
                    string.Format(Strings.ContentPackRequirementMissing, Shown(available[id]), (available.TryGetValue(missing, out var pack) ? Shown(pack) : missing)),
                    MissingRequirementCode);
            }
        }

        var now = clock.UtcNow;
        await packs.ReplaceEnabledAsync(campaignId, enabled, currentUserId, now, cancellationToken);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.NotifyAsync(new CampaignEvent(CampaignEventTypes.CampaignUpdated, campaignId, null, null, now), cancellationToken);

        return available.Values
            .OrderByDescending(p => p.IsBase)
            .ThenBy(p => p.Name, StringComparer.CurrentCultureIgnoreCase)
            .ThenBy(p => p.Id, StringComparer.Ordinal)
            .Select(p => CampaignContentPackDto.From(p, p.IsBase || enabled.Contains(p.Id), resolved))
            .ToList();
    }
}
