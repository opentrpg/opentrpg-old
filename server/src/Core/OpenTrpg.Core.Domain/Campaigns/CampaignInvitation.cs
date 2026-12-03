namespace OpenTrpg.Core.Domain.Campaigns;

public sealed class CampaignInvitation
{
    private CampaignInvitation()
    {
    }

    public Guid Id { get; init; } = Guid.NewGuid();

    public Guid CampaignId { get; private set; }

    public Guid UserId { get; private set; }

    public CampaignRole Role { get; private set; }

    public Guid InvitedByUserId { get; private set; }

    public DateTimeOffset CreatedAt { get; private set; }

    internal static CampaignInvitation Create(Guid campaignId, Guid userId, CampaignRole role, Guid invitedByUserId, DateTimeOffset now) => new()
    {
        CampaignId = campaignId,
        UserId = userId,
        Role = role,
        InvitedByUserId = invitedByUserId,
        CreatedAt = now,
    };
}
