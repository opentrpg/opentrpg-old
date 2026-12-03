using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Sessions;
using Microsoft.Extensions.Logging;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Sessions;

public sealed class GetJournalHandler(ICampaignAccess access, ISessionRepository sessions, ICampaignRepository campaigns)
{
    public async Task<PagedResult<SessionSummaryDto>> HandleAsync(Guid currentUserId, Guid campaignId, JournalQuery query, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var campaign = await campaigns.GetByIdAsync(campaignId, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();

        var page = query.Page ?? 1;
        var pageSize = query.PageSize ?? SessionRules.DefaultPageSize;
        var all = await sessions.ListWithSummaryAsync(campaignId, includeCancelled: role.IsAtLeast(CampaignRole.DM), cancellationToken);

        var items = all
            .Skip((int)Math.Min((long)(page - 1) * pageSize, int.MaxValue))
            .Take(pageSize)
            .Select(s => new SessionSummaryDto(
                s.Id,
                s.Number,
                s.Title,
                s.StartsAt,
                CampaignSchedule.ToLocalIso(s.StartsAt, campaign.TimeZoneId),
                s.Status.ToString(),
                s.SummaryMarkdown!,
                s.SummaryUpdatedAt))
            .ToList();
        return new PagedResult<SessionSummaryDto>(items, all.Count, page, pageSize);
    }
}

public sealed class ListMySessionsHandler(ICampaignRepository campaigns, ISessionRepository sessions, SessionViewBuilder views, IDateTimeProvider clock)
{
    public async Task<IReadOnlyList<SessionDto>> HandleAsync(Guid currentUserId, MySessionsQuery query, CancellationToken cancellationToken = default)
    {
        var campaignIds = await campaigns.ListCampaignIdsOfUserAsync(currentUserId, cancellationToken);
        if (campaignIds.Count == 0)
        {
            return [];
        }

        var now = clock.UtcNow;
        var all = await sessions.ListByCampaignsAsync(campaignIds, cancellationToken);
        var filtered = all.Where(s =>
            s.Status == SessionStatus.Scheduled
            && (query.From is { } from ? s.StartsAt >= from : s.IsUpcomingOrInProgress(now))
            && (query.To is not { } to || s.StartsAt < to)).ToList();
        return await views.BuildAsync(filtered, currentUserId, cancellationToken);
    }
}

public sealed class NotifySessionHandler(
    SessionLoader loader,
    ICampaignRepository campaigns,
    ISessionEmailService emails,
    ILogger<NotifySessionHandler> logger)
{
    public async Task HandleAsync(Guid currentUserId, Guid sessionId, NotifySessionRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadForDmAsync(sessionId, currentUserId, Strings.SessionOnlyDmCanNotify, cancellationToken);
        var context = SessionEmails.ContextOf(loaded.Session, loaded.Campaign.Name, loaded.Campaign.TimeZoneId);

        var recipients = (await campaigns.ListMemberContactsAsync([loaded.Campaign.Id], cancellationToken))
            .Where(m => m.WantsEmails)
            .ToList();
        var result = await EmailFanOut.SendAsync(
            recipients,
            m => emails.SendNoticeAsync(context, SessionEmails.RecipientOf(m), request.Subject.Trim(), request.Message, cancellationToken),
            logger,
            cancellationToken);

        if (result.AllFailed)
        {
            throw result.Failures[0];
        }
    }
}

public static class SessionEmails
{
    public static SessionEmailContext ContextOf(GameSession session, string campaignName, string timeZoneId) => new(
        session.Id,
        session.Number,
        campaignName,
        session.Title,
        session.StartsAt,
        timeZoneId,
        session.DurationMinutes,
        session.Location,
        session.Notes);

    public static EmailRecipient RecipientOf(MemberContact member) => new(member.UserId, member.Email, member.DisplayName, member.PreferredLanguage);
}
