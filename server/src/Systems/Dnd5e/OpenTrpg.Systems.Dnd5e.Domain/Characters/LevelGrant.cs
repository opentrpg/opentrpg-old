using OpenTrpg.Core.Domain.Common;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed class LevelGrant : EntityBase
{
    private LevelGrant()
    {
    }

    public Guid CampaignId { get; private set; }

    public Guid CharacterId { get; private set; }

    public int Level { get; private set; }

    public Guid GrantedByUserId { get; private set; }

    public DateTimeOffset GrantedAt { get; private set; }

    public DateTimeOffset? SeenAt { get; private set; }

    public DateTimeOffset? CompletedAt { get; private set; }

    public bool IsOpen => CompletedAt is null;

    public static LevelGrant Create(Guid campaignId, Guid characterId, int level, Guid grantedByUserId, DateTimeOffset now) => new()
    {
        CampaignId = campaignId,
        CharacterId = characterId,
        Level = level,
        GrantedByUserId = grantedByUserId,
        GrantedAt = now,
        CreatedAt = now,
    };

    public bool MarkSeen(DateTimeOffset now)
    {
        if (SeenAt is not null || !IsOpen)
        {
            return false;
        }

        SeenAt = now;
        return true;
    }

    public bool Complete(DateTimeOffset now)
    {
        if (!IsOpen)
        {
            return false;
        }

        CompletedAt = now;
        return true;
    }
}
