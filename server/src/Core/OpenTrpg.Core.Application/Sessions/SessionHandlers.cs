using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Sessions;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Sessions;

public sealed class ListSessionsHandler(ICampaignAccess access, ISessionRepository sessions, SessionViewBuilder views, IDateTimeProvider clock)
{
    public async Task<IReadOnlyList<SessionDto>> HandleAsync(Guid currentUserId, Guid campaignId, ListSessionsQuery query, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);

        var now = clock.UtcNow;
        var all = await sessions.ListByCampaignsAsync([campaignId], cancellationToken);
        var filtered = all.Where(s =>
            (query.From is { } from ? s.StartsAt >= from : query.IncludePast == true || s.IsUpcomingOrInProgress(now))
            && (query.To is not { } to || s.StartsAt < to)).ToList();
        return await views.BuildAsync(filtered, currentUserId, cancellationToken);
    }
}

public sealed class CreateSessionHandler(
    ICampaignAccess access,
    ICampaignRepository campaigns,
    ISessionRepository sessions,
    SessionViewBuilder views,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<SessionDto> HandleAsync(Guid currentUserId, Guid campaignId, CreateSessionRequest request, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var campaign = await campaigns.GetByIdAsync(campaignId, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();

        var now = clock.UtcNow;
        var number = await sessions.NextNumberAsync(campaignId, cancellationToken);
        var session = GameSession.Create(
            campaignId,
            number,
            request.Title,
            request.StartsAt,
            request.DurationMinutes,
            request.Location,
            request.Notes,
            currentUserId,
            now);
        session.SyncReminders(campaign.ReminderOffsetsMinutes, now);

        sessions.Add(session);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.SessionUpdatedAsync(session, now, cancellationToken);
        return await views.BuildOneAsync(session, currentUserId, cancellationToken);
    }
}

public sealed class GetSessionHandler(SessionLoader loader, SessionViewBuilder views)
{
    public async Task<SessionDto> HandleAsync(Guid currentUserId, Guid sessionId, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(sessionId, currentUserId, cancellationToken);
        return await views.BuildOneAsync(loaded.Session, currentUserId, cancellationToken);
    }
}

public sealed class UpdateSessionHandler(
    SessionLoader loader,
    ISessionRepository sessions,
    SessionViewBuilder views,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<SessionDto> HandleAsync(Guid currentUserId, Guid sessionId, UpdateSessionRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadForDmAsync(sessionId, currentUserId, Strings.SessionOnlyDmCanEdit, cancellationToken);
        var session = loaded.Session;
        var now = clock.UtcNow;

        var regenerateReminders = false;
        if (request.Title is not null)
        {
            session.Rename(request.Title, now);
        }

        if (request.StartsAt is { } startsAt && startsAt.ToUniversalTime() != session.StartsAt)
        {
            session.Reschedule(startsAt, now);
            regenerateReminders = true;
        }

        if (request.DurationMinutes.IsSet)
        {
            session.SetDuration(request.DurationMinutes.Value, now);
        }

        if (request.Location.IsSet)
        {
            session.SetLocation(request.Location.Value, now);
        }

        if (request.Notes.IsSet)
        {
            session.SetNotes(request.Notes.Value, now);
        }

        if (request.Status is not null)
        {
            var status = EnumNames.Parse<SessionStatus>(request.Status);
            if (status != session.Status)
            {
                session.SetStatus(status, now);
                regenerateReminders = true;
            }
        }

        if (regenerateReminders)
        {
            var (removed, added) = session.SyncReminders(loaded.Campaign.ReminderOffsetsMinutes, now);
            sessions.RemoveReminders(removed);
            sessions.AddReminders(added);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.SessionUpdatedAsync(session, now, cancellationToken);
        return await views.BuildOneAsync(session, currentUserId, cancellationToken);
    }
}

public sealed class DeleteSessionHandler(SessionLoader loader, ISessionRepository sessions, IUnitOfWork unitOfWork, ICampaignNotifier notifier, IDateTimeProvider clock)
{
    public async Task HandleAsync(Guid currentUserId, Guid sessionId, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadForDmAsync(sessionId, currentUserId, Strings.SessionOnlyDmCanDelete, cancellationToken);
        sessions.Remove(loaded.Session);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.SessionUpdatedAsync(loaded.Session, clock.UtcNow, cancellationToken);
    }
}

public sealed class RespondToSessionHandler(SessionLoader loader, SessionViewBuilder views, IUnitOfWork unitOfWork, ICampaignNotifier notifier, IDateTimeProvider clock)
{
    public async Task<SessionDto> HandleAsync(Guid currentUserId, Guid sessionId, RsvpRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(sessionId, currentUserId, cancellationToken);
        loaded.Session.Respond(currentUserId, EnumNames.Parse<RsvpStatus>(request.Status), request.Comment, clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.SessionUpdatedAsync(loaded.Session, clock.UtcNow, cancellationToken);
        return await views.BuildOneAsync(loaded.Session, currentUserId, cancellationToken);
    }
}

public sealed class SetSessionSummaryHandler(SessionLoader loader, SessionViewBuilder views, IUnitOfWork unitOfWork, ICampaignNotifier notifier, IDateTimeProvider clock)
{
    public async Task<SessionDto> HandleAsync(Guid currentUserId, Guid sessionId, SetSessionSummaryRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadForDmAsync(sessionId, currentUserId, Strings.SessionOnlyDmCanWriteSummary, cancellationToken);
        loaded.Session.SetSummary(request.SummaryMarkdown, clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.SessionUpdatedAsync(loaded.Session, clock.UtcNow, cancellationToken);
        return await views.BuildOneAsync(loaded.Session, currentUserId, cancellationToken);
    }
}
