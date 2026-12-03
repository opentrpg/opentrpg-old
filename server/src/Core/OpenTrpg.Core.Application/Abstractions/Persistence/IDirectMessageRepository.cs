using OpenTrpg.Core.Domain.Messages;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public sealed record DirectMessageView(DirectMessage Message, string SenderDisplayName, string CharacterName);

public interface IDirectMessageRepository
{
    void Add(DirectMessage message);

    Task<IReadOnlyList<DirectMessage>> ListByCharacterAsync(Guid characterId, CancellationToken cancellationToken = default);

    Task<DirectMessage?> GetAsync(Guid id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<DirectMessageView>> ListViewsAsync(IReadOnlyCollection<Guid> ids, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<DirectMessageView>> ListForRecipientAsync(Guid campaignId, Guid recipientUserId, bool unreadOnly, int limit, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<DirectMessageView>> ListSentAsync(Guid campaignId, Guid senderUserId, bool unreadOnly, int limit, CancellationToken cancellationToken = default);

    Task<int> CountUnreadAsync(Guid campaignId, Guid recipientUserId, CancellationToken cancellationToken = default);
}
