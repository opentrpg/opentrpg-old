using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public sealed record TransactionQuery(Guid CampaignId, Guid? CharacterId = null, Guid? CharacterOwnerUserId = null);

public sealed record TransactionView(Transaction Transaction, string? ShopName, string? CharacterName, string? ActorDisplayName);

public interface ITransactionRepository
{
    Task<(IReadOnlyList<TransactionView> Items, int Total)> ListViewsAsync(TransactionQuery query, int skip, int take, CancellationToken cancellationToken = default);

    Task<TransactionView?> GetViewAsync(Guid id, CancellationToken cancellationToken = default);

    void Add(Transaction transaction);
}
