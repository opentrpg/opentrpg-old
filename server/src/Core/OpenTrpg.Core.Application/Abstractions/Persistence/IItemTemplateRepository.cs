using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application.Items;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public enum ItemSource
{
    All,
    Catalog,
    Homebrew,
}

public interface IItemTemplateRepository
{
    Task<(IReadOnlyList<ItemTemplate> Items, int Total)> SearchAsync(
        Guid campaignId,
        ItemFilter filter,
        ItemSource source,
        int skip,
        int take,
        CancellationToken cancellationToken = default);

    Task<ItemTemplate?> GetVisibleAsync(Guid campaignId, Guid id, CancellationToken cancellationToken = default);

    Task<ItemTemplate?> GetSelectableAsync(Guid campaignId, Guid id, CancellationToken cancellationToken = default);

    Task<ItemTemplate?> GetHomebrewAsync(Guid campaignId, Guid id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ItemTemplate>> ListByIdsAsync(IReadOnlyCollection<Guid> ids, CancellationToken cancellationToken = default);

    Task<bool> IsInUseAsync(Guid id, CancellationToken cancellationToken = default);

    void Add(ItemTemplate template);

    void Remove(ItemTemplate template);
}
