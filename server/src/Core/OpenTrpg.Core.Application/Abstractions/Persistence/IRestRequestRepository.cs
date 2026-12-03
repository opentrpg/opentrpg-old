using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public sealed record RestRequestQuery(
    Guid? Id = null,
    Guid? CampaignId = null,
    Guid? CharacterId = null,
    Guid? CharacterOwnerUserId = null,
    RestRequestStatus? Status = null);

public sealed record RestRequestView(
    RestRequest Request,
    string CharacterName,
    Guid? CharacterOwnerUserId,
    string RequestedByDisplayName,
    string? ResolvedByDisplayName);

public interface IRestRequestRepository
{
    Task<RestRequest?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<RestRequest?> GetPendingAsync(Guid characterId, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RestRequest>> ListPendingAsync(IReadOnlyCollection<Guid> characterIds, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RestRequestView>> ListViewsAsync(RestRequestQuery query, CancellationToken cancellationToken = default);

    void Add(RestRequest request);
}
