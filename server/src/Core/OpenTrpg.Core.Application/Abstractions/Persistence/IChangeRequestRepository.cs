using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public sealed record ChangeRequestQuery(
    Guid? Id = null,
    Guid? CampaignId = null,
    Guid? CharacterId = null,
    Guid? RequestedByUserId = null,
    ChangeRequestStatus? Status = null);

public sealed record ChangeRequestView(
    ChangeRequest Request,
    string CharacterName,
    Guid? CharacterOwnerUserId,
    string RequestedByDisplayName,
    string? ResolvedByDisplayName);

public interface IChangeRequestRepository
{
    Task<ChangeRequest?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ChangeRequest>> ListPendingAsync(Guid characterId, string? type, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ChangeRequestView>> ListViewsAsync(ChangeRequestQuery query, CancellationToken cancellationToken = default);

    void Add(ChangeRequest request);
}
