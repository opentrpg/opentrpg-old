using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Items;

public enum TransactionType
{
    Purchase,

    Sale,

    StashAdd,

    StashRemove,

    StashTake,

    StashReturn,

    StashGoldAdd,

    StashGoldSplit,
}

public sealed class Transaction : EntityBase
{
    private Transaction()
    {
    }

    public Guid CampaignId { get; private set; }

    public Guid? ShopId { get; private set; }

    public Guid? CharacterId { get; private set; }

    public Guid? ActorUserId { get; private set; }

    public TransactionType Type { get; private set; }

    public string ItemName { get; private set; } = string.Empty;

    public int Quantity { get; private set; }

    public int Total { get; private set; }

    public DateTimeOffset At { get; private set; }

    public static Transaction Record(
        Guid campaignId,
        Guid? shopId,
        Guid? characterId,
        Guid? actorUserId,
        TransactionType type,
        string itemName,
        int quantity,
        long totalCp,
        DateTimeOffset now)
    {
        if (quantity < 1 || totalCp is < 0 or > int.MaxValue)
        {
            throw DomainException.RuleViolation(Strings.TransactionAmountInvalid);
        }

        if (!Enum.IsDefined(type))
        {
            throw DomainException.RuleViolation(Strings.TransactionTypeInvalid);
        }

        return new Transaction
        {
            CampaignId = campaignId,
            ShopId = shopId,
            CharacterId = characterId,
            ActorUserId = actorUserId,
            Type = type,
            ItemName = itemName.Length > ItemLimits.NameMaxLength ? itemName[..ItemLimits.NameMaxLength] : itemName,
            Quantity = quantity,
            Total = (int)totalCp,
            At = now,
            CreatedAt = now,
        };
    }
}
