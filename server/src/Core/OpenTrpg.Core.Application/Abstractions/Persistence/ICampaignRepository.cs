using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public sealed record MemberContact(Guid CampaignId, Guid UserId, CampaignRole Role, string DisplayName, string Email, bool NotificationsEnabled, bool IsActive, string? PreferredLanguage = null)
{
    public bool WantsEmails => NotificationsEnabled && IsActive;
}

public sealed record CampaignScheduleInfo(Guid Id, string Name, string TimeZoneId, IReadOnlyList<int> ReminderOffsetsMinutes);

public interface ICampaignRepository
{
    Task<Campaign?> GetWithMembersAsync(Guid id, CancellationToken cancellationToken = default);

    Task<Campaign?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<string?> GetSystemIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<CampaignSummaryDto>> ListSummariesForUserAsync(Guid userId, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<MemberDto>> ListMembersAsync(Guid campaignId, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<MemberContact>> ListMemberContactsAsync(IReadOnlyCollection<Guid> campaignIds, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<CampaignScheduleInfo>> ListScheduleInfoAsync(IReadOnlyCollection<Guid> campaignIds, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Guid>> ListCampaignIdsOfUserAsync(Guid userId, CancellationToken cancellationToken = default);

    void Add(Campaign campaign);

    void Remove(Campaign campaign);

    void AddOwnershipTransfer(OwnershipTransfer transfer);

    Task<CampaignInvitation?> GetInvitationAsync(Guid id, CancellationToken cancellationToken = default);

    Task<CampaignInvitation?> FindInvitationAsync(Guid campaignId, Guid userId, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<CampaignInvitationDto>> ListInvitationsForCampaignAsync(Guid campaignId, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<MyInvitationDto>> ListInvitationsForUserAsync(Guid userId, CancellationToken cancellationToken = default);

    void AddInvitation(CampaignInvitation invitation);

    void RemoveInvitation(CampaignInvitation invitation);
}
