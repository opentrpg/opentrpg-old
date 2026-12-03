using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Messages;

public sealed class DirectMessage : EntityBase
{
    public const int BodyMaxLength = 2000;

    private DirectMessage()
    {
    }

    public Guid CampaignId { get; private set; }

    public Guid SenderUserId { get; private set; }

    public Guid RecipientUserId { get; private set; }

    public Guid CharacterId { get; private set; }

    public string Body { get; private set; } = string.Empty;

    public DateTimeOffset SentAt { get; private set; }

    public DateTimeOffset? ReadAt { get; private set; }

    public bool IsRead => ReadAt is not null;

    public static DirectMessage Create(Guid campaignId, Guid senderUserId, Guid recipientUserId, Guid characterId, string body, DateTimeOffset now)
    {
        var trimmed = (body ?? string.Empty).Trim();
        if (trimmed.Length is 0 or > BodyMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.MessageBodyLength, BodyMaxLength));
        }

        return new DirectMessage
        {
            CampaignId = campaignId,
            SenderUserId = senderUserId,
            RecipientUserId = recipientUserId,
            CharacterId = characterId,
            Body = trimmed,
            SentAt = now,
            CreatedAt = now,
        };
    }

    public void Readdress(Guid recipientUserId) => RecipientUserId = recipientUserId;

    public void MarkRead(DateTimeOffset now)
    {
        ReadAt ??= now;
    }
}
