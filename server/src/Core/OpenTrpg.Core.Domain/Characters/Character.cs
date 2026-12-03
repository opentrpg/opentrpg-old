using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Characters;

public sealed partial class Character : EntityBase
{
    public const int NameMaxLength = 100;

    public const int PreviousOwnerNameMaxLength = 100;
    public const int TextMaxLength = 20000;

    public const int PersonalityMaxLength = 1000;

    public const int MaxMoney = 1_000_000_000;

    public const int MinHeightInches = 1;
    public const int MaxHeightInches = 200;
    public const int MinWeightPounds = 1;
    public const int MaxWeightPounds = 2000;

    private readonly List<CharacterItem> _items = [];

    private Character()
    {
    }

    public Guid CampaignId { get; private set; }

    public Guid? OwnerUserId { get; private set; }

    public string? PreviousOwnerName { get; private set; }

    public bool IsAwaitingAssignment => PreviousOwnerName is not null && OwnerUserId is null;

    public string Name { get; private set; } = string.Empty;

    public CharacterStatus Status { get; private set; }

    public int Money { get; private set; }

    public string Notes { get; private set; } = string.Empty;

    public string Backstory { get; private set; } = string.Empty;

    public string PersonalityTraits { get; private set; } = string.Empty;

    public string Ideals { get; private set; } = string.Empty;

    public string Bonds { get; private set; } = string.Empty;

    public string Flaws { get; private set; } = string.Empty;

    public int? HeightInches { get; private set; }

    public int? WeightPounds { get; private set; }

    public Guid? PortraitFileId { get; private set; }

    public DateTimeOffset UpdatedAt { get; private set; }

    public int Version { get; private set; }

    public IReadOnlyCollection<CharacterItem> Items => _items;

    public int AttunedCount => _items.Count(i => i.Attuned);

    public static Character Create(Guid campaignId, Guid? ownerUserId, string name, DateTimeOffset now) => new()
    {
        CampaignId = campaignId,
        OwnerUserId = ownerUserId,
        Name = NormalizeName(name),
        Status = CharacterStatus.Draft,
        CreatedAt = now,
        UpdatedAt = now,
    };

    public bool IsOwnedBy(Guid userId) => OwnerUserId == userId;

    public bool CanViewSheet(Guid actorUserId, bool actorIsDm) => actorIsDm || IsOwnedBy(actorUserId);

    public void SetPortrait(Guid? fileId, DateTimeOffset now)
    {
        PortraitFileId = fileId;
        Touch(now);
    }

    public void Rename(string name, DateTimeOffset now)
    {
        Name = NormalizeName(name);
        Touch(now);
    }

    public void ChangeOwner(Guid? ownerUserId, DateTimeOffset now)
    {
        OwnerUserId = ownerUserId;
        PreviousOwnerName = null;
        Touch(now);
    }

    public void AdjustMoney(long delta, DateTimeOffset now)
    {
        var result = Money + delta;
        if (result < 0)
        {
            throw DomainException.RuleViolation(Strings.CharacterNotEnoughMoney);
        }

        if (result > MaxMoney)
        {
            throw DomainException.RuleViolation(string.Format(Strings.CharacterMoneyTooHigh, MaxMoney));
        }

        Money = (int)result;
        Touch(now);
    }

    public void Touch(DateTimeOffset now)
    {
        UpdatedAt = now;
        Version++;
    }

    private static void ValidateQuantity(int quantity)
    {
        if (quantity is < 1 or > ItemLimits.MaxQuantity)
        {
            throw DomainException.RuleViolation(string.Format(Strings.QuantityRange, ItemLimits.MaxQuantity));
        }
    }

    private static string NormalizeName(string name)
    {
        var trimmed = (name ?? string.Empty).Trim();
        if (trimmed.Length is 0 or > NameMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.NameLength, NameMaxLength));
        }

        return trimmed;
    }

    private static void ValidateMoney(int money)
    {
        if (money is < 0 or > MaxMoney)
        {
            throw DomainException.RuleViolation(string.Format(Strings.CharacterMoneyRange, MaxMoney));
        }
    }
}
