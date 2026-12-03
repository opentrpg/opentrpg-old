using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Sessions;
using FluentValidation;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Sessions;

public sealed record UpdateCampaignSettingsRequest(
    string? TimeZoneId,
    IReadOnlyList<int>? ReminderOffsetsMinutes,
    bool? PlayersCanTakeFromStash = null);

public sealed class UpdateCampaignSettingsRequestValidator : AbstractValidator<UpdateCampaignSettingsRequest>
{
    public UpdateCampaignSettingsRequestValidator()
    {
        RuleFor(x => x.TimeZoneId).Must(CampaignSchedule.IsValidTimeZone).When(x => x.TimeZoneId is not null)
            .WithMessage(_ => SessionRules.TimeZoneMessage);
        RuleFor(x => x.ReminderOffsetsMinutes).Must(o => CampaignSchedule.AreValidOffsets(o!.ToList())).When(x => x.ReminderOffsetsMinutes is not null)
            .WithMessage(_ => string.Format(
                Strings.SessionRemindersInvalid, CampaignSchedule.MaxOffsets, CampaignSchedule.MinOffsetMinutes, CampaignSchedule.MaxOffsetMinutes));
    }
}

public sealed class UpdateCampaignSettingsHandler(
    ICampaignRepository campaigns,
    ISessionRepository sessions,
    ICampaignAccess access,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock)
{
    public async Task<CampaignDto> HandleAsync(Guid currentUserId, Guid campaignId, UpdateCampaignSettingsRequest request, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);

        var campaign = await campaigns.GetWithMembersAsync(campaignId, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();
        var now = clock.UtcNow;
        var offsetsChanged = campaign.UpdateSettings(currentUserId, request.TimeZoneId, request.ReminderOffsetsMinutes, now, request.PlayersCanTakeFromStash);

        if (offsetsChanged)
        {
            foreach (var session in await sessions.ListUpcomingScheduledAsync(campaignId, now, cancellationToken))
            {
                var (removed, added) = session.SyncReminders(campaign.ReminderOffsetsMinutes, now);
                sessions.RemoveReminders(removed);
                sessions.AddReminders(added);
            }
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);

        var members = await campaigns.ListMembersAsync(campaignId, cancellationToken);
        return CampaignDto.From(campaign, members, currentUserId);
    }
}
