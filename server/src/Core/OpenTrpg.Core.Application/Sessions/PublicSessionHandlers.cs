using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Sessions;

namespace OpenTrpg.Core.Application.Sessions;

public sealed class PublicSessionLoader(
    ISessionLinkTokens tokens,
    ISessionRepository sessions,
    ICampaignRepository campaigns,
    IUserRepository users)
{
    public async Task<(GameSession Session, string CampaignName, string TimeZoneId, string UserDisplayName, Guid UserId)> LoadAsync(
        Guid sessionId,
        string? token,
        CancellationToken cancellationToken)
    {
        if (!tokens.TryValidate(sessionId, token, out var userId))
        {
            throw SessionErrors.InvalidLink();
        }

        var session = await sessions.GetWithDetailsAsync(sessionId, cancellationToken) ?? throw SessionErrors.SessionNotFound();
        var user = await users.GetByIdAsync(userId, cancellationToken);
        var info = (await campaigns.ListScheduleInfoAsync([session.CampaignId], cancellationToken)).FirstOrDefault();
        var isMember = (await campaigns.ListMemberContactsAsync([session.CampaignId], cancellationToken)).Any(m => m.UserId == userId);
        if (user is null || !user.IsActive || info is null || !isMember)
        {
            throw SessionErrors.InvalidLink();
        }

        return (session, info.Name, info.TimeZoneId, user.DisplayName, userId);
    }

    public static PublicSessionDto ToDto(GameSession session, string campaignName, string timeZoneId, string userDisplayName, Guid userId)
    {
        var rsvp = session.FindRsvp(userId);
        return new PublicSessionDto(
            session.Id,
            session.Number,
            campaignName,
            session.Title,
            session.StartsAt,
            CampaignSchedule.ToLocalIso(session.StartsAt, timeZoneId),
            timeZoneId,
            session.DurationMinutes,
            session.Location,
            session.Notes,
            session.Status.ToString(),
            userDisplayName,
            rsvp?.Status.ToString(),
            rsvp?.Comment);
    }
}

public sealed class GetPublicSessionHandler(PublicSessionLoader loader)
{
    public async Task<PublicSessionDto> HandleAsync(Guid sessionId, string? token, CancellationToken cancellationToken = default)
    {
        var (session, campaignName, zone, name, userId) = await loader.LoadAsync(sessionId, token, cancellationToken);
        return PublicSessionLoader.ToDto(session, campaignName, zone, name, userId);
    }
}

public sealed class PublicRsvpHandler(PublicSessionLoader loader, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task<PublicSessionDto> HandleAsync(Guid sessionId, string? token, PublicRsvpRequest request, CancellationToken cancellationToken = default)
    {
        var (session, campaignName, zone, name, userId) = await loader.LoadAsync(sessionId, token, cancellationToken);

        session.Respond(userId, EnumNames.Parse<RsvpStatus>(request.Status), session.FindRsvp(userId)?.Comment, clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        return PublicSessionLoader.ToDto(session, campaignName, zone, name, userId);
    }
}
