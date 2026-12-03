using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Infrastructure.Catalog;

internal sealed partial class ContentPackRegistry
{
    public async Task<ContentPackReportDto> PreviewAsync(Stream json, CancellationToken cancellationToken = default)
    {
        var buffered = json as MemoryStream ?? await CopyAsync(json, cancellationToken);
        return await ReportAsync(SystemOf(buffered), buffered, cancellationToken);
    }

    private async Task<ContentPackReportDto> ReportAsync(IGameSystem system, MemoryStream json, CancellationToken cancellationToken)
    {
        json.Position = 0;
        var plan = await system.Catalog.PlanPackAsync(json, cancellationToken);
        var campaignIds = plan.Affected.Select(a => a.CampaignId).Distinct().ToList();
        var names = campaignIds.Count == 0
            ? new Dictionary<Guid, string>()
            : await db.Campaigns.AsNoTracking()
                .Where(c => campaignIds.Contains(c.Id))
                .ToDictionaryAsync(c => c.Id, c => c.Name, cancellationToken);
        return ContentPackReportDto.From(plan, names);
    }

    private static async Task<MemoryStream> CopyAsync(Stream json, CancellationToken cancellationToken)
    {
        var buffer = new MemoryStream();
        await json.CopyToAsync(buffer, cancellationToken);
        buffer.Position = 0;
        return buffer;
    }

    private static IReadOnlyDictionary<string, int> ParseCounts(string json)
    {
        try
        {
            return JsonSerializer.Deserialize<Dictionary<string, int>>(json) ?? [];
        }
        catch (JsonException)
        {
            return new Dictionary<string, int>();
        }
    }
}
