using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Sessions;

public sealed class StartSessionHandler(
    SessionLoader loader,
    ICharacterRepository characters,
    CampaignSystems systems,
    SessionViewBuilder views,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<SessionDto> HandleAsync(Guid currentUserId, Guid sessionId, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadForDmAsync(sessionId, currentUserId, Strings.SessionOnlyDmCanStart, cancellationToken);
        var session = loaded.Session;
        var now = clock.UtcNow;
        if (!session.Start(now))
        {
            return await views.BuildOneAsync(session, currentUserId, cancellationToken);
        }

        var active = await characters.ListActiveAsync(session.CampaignId, cancellationToken);
        if (active.Count > 0)
        {
            var system = await systems.ForCampaignAsync(session.CampaignId, cancellationToken);
            await system.Party.RechargeAsync(active.Select(c => new CharacterRef(c)).ToList(), nameof(RechargeKind.Session), now, cancellationToken);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.SessionUpdatedAsync(session, now, cancellationToken);
        foreach (var character in active)
        {
            await notifier.CharacterUpdatedAsync(session.CampaignId, character.Id, now, cancellationToken);
        }

        return await views.BuildOneAsync(session, currentUserId, cancellationToken);
    }
}
