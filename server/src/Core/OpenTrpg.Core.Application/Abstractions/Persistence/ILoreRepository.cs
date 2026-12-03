using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Lore;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public sealed record LoreFilter(bool PlayersOnly, LoreCategory? Category = null, string? Search = null, Guid? ParentId = null);

public interface ILoreRepository
{
    Task<IReadOnlyList<LoreEntry>> ListByCampaignAsync(Guid campaignId, LoreFilter filter, CancellationToken cancellationToken = default);

    Task<LoreEntry?> GetWithAttachmentsAsync(Guid id, CancellationToken cancellationToken = default);

    Task<LoreEntry?> FindInCampaignAsync(Guid campaignId, Guid id, CancellationToken cancellationToken = default);

    Task<bool> SlugExistsAsync(Guid campaignId, string slug, CancellationToken cancellationToken = default);

    Task<IReadOnlyDictionary<Guid, Guid?>> ListParentLinksAsync(Guid campaignId, CancellationToken cancellationToken = default);

    void Add(LoreEntry entry);

    void Remove(LoreEntry entry);
}
