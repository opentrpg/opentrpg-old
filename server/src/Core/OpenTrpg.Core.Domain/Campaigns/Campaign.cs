using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;
using OpenTrpg.Core.Domain.Sessions;

namespace OpenTrpg.Core.Domain.Campaigns;

public sealed partial class Campaign : EntityBase
{
    public const int NameMaxLength = 100;
    public const int DescriptionMaxLength = 2000;

    public const string DefaultSystemId = "dnd5e";

    public const int SystemIdMaxLength = 32;

    public const long MaxStashCopperPieces = 1_000_000_000_000;

    private readonly List<CampaignMember> _members = [];

    private Campaign()
    {
    }

    public string Name { get; private set; } = string.Empty;

    public string Description { get; private set; } = string.Empty;

    public Guid OwnerId { get; private set; }

    public string SystemId { get; private set; } = DefaultSystemId;

    public DateTimeOffset UpdatedAt { get; private set; }

    public string TimeZoneId { get; private set; } = CampaignSchedule.FallbackTimeZoneId;

    public string ReminderOffsetsMinutesJson { get; private set; } = CampaignSchedule.SerializeOffsets(CampaignSchedule.DefaultOffsetsMinutes);

    public IReadOnlyList<int> ReminderOffsetsMinutes => CampaignSchedule.ParseOffsets(ReminderOffsetsMinutesJson);

    public bool PlayersCanTakeFromStash { get; private set; } = true;

    public long StashMoney { get; private set; }

    public IReadOnlyCollection<CampaignMember> Members => _members;

    public static Campaign Create(
        string name, string? description, Guid ownerId, DateTimeOffset now, string? timeZoneId = null, string? systemId = null)
    {
        var campaign = new Campaign
        {
            OwnerId = ownerId,
            SystemId = NormalizeSystemId(systemId),
            CreatedAt = now,
            UpdatedAt = now,
            TimeZoneId = CampaignSchedule.RequireTimeZone(timeZoneId ?? CampaignSchedule.FallbackTimeZoneId),
        };
        campaign.SetName(name);
        campaign.SetDescription(description);
        campaign._members.Add(CampaignMember.Create(campaign.Id, ownerId, CampaignRole.Owner, now));
        return campaign;
    }

    public static string NormalizeSystemId(string? systemId)
    {
        if (string.IsNullOrWhiteSpace(systemId))
        {
            return DefaultSystemId;
        }

        var value = systemId.Trim().ToLowerInvariant();
        if (value.Length > SystemIdMaxLength || !value.All(c => c is (>= 'a' and <= 'z') or (>= '0' and <= '9') or '-'))
        {
            throw DomainException.RuleViolation(
                string.Format(Strings.CampaignSystemIdInvalid, SystemIdMaxLength));
        }

        return value;
    }

    public CampaignMember? FindMember(Guid userId) => _members.FirstOrDefault(m => m.UserId == userId);

    public CampaignRole? RoleOf(Guid userId) => FindMember(userId)?.Role;

    public void UpdateDetails(Guid actorUserId, string? name, string? description, DateTimeOffset now)
    {
        RequireActor(actorUserId, CampaignRole.DM, Strings.CampaignOnlyDmCanEdit);

        if (name is not null)
        {
            SetName(name);
        }

        if (description is not null)
        {
            SetDescription(description);
        }

        UpdatedAt = now;
    }

    public bool UpdateSettings(
        Guid actorUserId,
        string? timeZoneId,
        IReadOnlyCollection<int>? reminderOffsetsMinutes,
        DateTimeOffset now,
        bool? playersCanTakeFromStash = null)
    {
        RequireActor(actorUserId, CampaignRole.DM, Strings.CampaignOnlyDmCanEditSettings);

        var newZone = timeZoneId is null ? TimeZoneId : CampaignSchedule.RequireTimeZone(timeZoneId);
        var newOffsetsJson = reminderOffsetsMinutes is null
            ? ReminderOffsetsMinutesJson
            : CampaignSchedule.SerializeOffsets(CampaignSchedule.RequireOffsets(reminderOffsetsMinutes));

        var offsetsChanged = newOffsetsJson != ReminderOffsetsMinutesJson;
        TimeZoneId = newZone;
        ReminderOffsetsMinutesJson = newOffsetsJson;
        PlayersCanTakeFromStash = playersCanTakeFromStash ?? PlayersCanTakeFromStash;
        UpdatedAt = now;
        return offsetsChanged;
    }

    public void AdjustStashGold(long deltaCp, DateTimeOffset now)
    {
        var result = StashMoney + deltaCp;
        if (result < 0)
        {
            throw DomainException.RuleViolation(Strings.CampaignStashGoldInsufficient);
        }

        if (result > MaxStashCopperPieces)
        {
            throw DomainException.RuleViolation(string.Format(Strings.CampaignStashGoldTooHigh, MaxStashCopperPieces));
        }

        StashMoney = result;
        UpdatedAt = now;
    }

    public long SplitStashGold(int recipients, DateTimeOffset now)
    {
        if (recipients < 1)
        {
            throw DomainException.RuleViolation(Strings.CampaignNoCharactersToShare);
        }

        var share = StashMoney / recipients;
        if (share == 0)
        {
            throw DomainException.RuleViolation(Strings.CampaignStashGoldNotEnoughToShare);
        }

        StashMoney -= share * recipients;
        UpdatedAt = now;
        return share;
    }

    private void SetName(string name)
    {
        var trimmed = name.Trim();
        if (trimmed.Length is 0 or > NameMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.NameLength, NameMaxLength));
        }

        Name = trimmed;
    }

    private void SetDescription(string? description)
    {
        var value = description ?? string.Empty;
        if (value.Length > DescriptionMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.DescriptionTooLong, DescriptionMaxLength));
        }

        Description = value;
    }
}
