using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.ContentPacks;

public sealed record AffectedCharacterDto(Guid Id, string Name, IReadOnlyList<PackContentUse> Uses);

public sealed record AffectedCampaignDto(Guid Id, string Name, IReadOnlyList<AffectedCharacterDto> Characters);

public sealed record ContentPackAffectedDto(IReadOnlyList<AffectedCampaignDto> Campaigns);

public sealed record ContentPackReportDto(
    string PackId,
    string Version,
    string? PreviousVersion,
    IReadOnlyList<PackElementRef> Added,
    IReadOnlyList<PackElementRef> Changed,
    IReadOnlyList<PackElementRef> Removed,
    IReadOnlyList<PackRenameRef> Renamed,
    ContentPackAffectedDto Affected)
{
    [JsonIgnore]
    public bool AffectsCharacters => Affected.Campaigns.Count > 0;

    public static ContentPackReportDto From(PackChangePlan plan, IReadOnlyDictionary<Guid, string> campaignNames)
    {
        var campaigns = plan.Affected
            .GroupBy(a => a.CampaignId)
            .Select(g => new AffectedCampaignDto(
                g.Key,
                campaignNames.GetValueOrDefault(g.Key) ?? string.Empty,
                g.OrderBy(c => c.Name, StringComparer.CurrentCultureIgnoreCase)
                    .ThenBy(c => c.Id)
                    .Select(c => new AffectedCharacterDto(c.Id, c.Name, c.Uses))
                    .ToList()))
            .OrderBy(c => c.Name, StringComparer.CurrentCultureIgnoreCase)
            .ThenBy(c => c.Id)
            .ToList();
        return new ContentPackReportDto(
            plan.PackId, plan.Version, plan.PreviousVersion, plan.Added, plan.Changed, plan.Removed, plan.Renamed, new ContentPackAffectedDto(campaigns));
    }
}

public sealed class ContentPackConfirmationRequiredException(ContentPackReportDto report)
    : Exception(Strings.ContentPackImportAffectsCharacters)
{
    public const string Code = "import-affects-characters";

    public ContentPackReportDto Report { get; } = report;
}
