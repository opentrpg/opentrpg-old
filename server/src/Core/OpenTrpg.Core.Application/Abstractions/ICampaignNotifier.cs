using OpenTrpg.Core.Domain.Sessions;

namespace OpenTrpg.Core.Application.Abstractions;

public sealed record CampaignEvent(string Type, Guid CampaignId, Guid? CharacterId, Guid? EntityId, DateTimeOffset At)
{
    public CharacterDelta? Delta { get; init; }
}

public static class CampaignEventTypes
{
    public const string MessageReceived = "message.received";

    public const string MessageRead = "message.read";

    public const string CharacterUpdated = "character.updated";

    public const string ShopUpdated = "shop.updated";

    public const string ChangeRequestUpdated = "changeRequest.updated";

    public const string ChangeRequestResolved = "changeRequest.resolved";

    public const string SessionUpdated = "session.updated";

    public const string PartyStashUpdated = "party.stash.updated";

    public const string MembershipRemoved = "membership.removed";

    public const string RestRequestUpdated = "restRequest.updated";

    public const string InvitationReceived = "invitation.received";

    public const string MembersUpdated = "members.updated";

    public const string CampaignUpdated = "campaign.updated";

    public const string MapUpdated = "map.updated";

    public const string MapFogUpdated = "map.fog.updated";

    public const string ActivityLogged = "activity.logged";
}

public interface ICampaignNotifier
{
    Task PublishAsync(CampaignEvent e, CampaignAudience audience, CancellationToken cancellationToken = default);
}

public sealed class NoopCampaignNotifier : ICampaignNotifier
{
    public Task PublishAsync(CampaignEvent e, CampaignAudience audience, CancellationToken cancellationToken = default) => Task.CompletedTask;
}

public static class CampaignNotifierExtensions
{
    public static Task NotifyAsync(this ICampaignNotifier notifier, CampaignEvent e, CancellationToken cancellationToken = default) =>
        notifier.PublishAsync(e, CampaignAudience.Campaign, cancellationToken);

    public static Task NotifyUserAsync(this ICampaignNotifier notifier, Guid userId, CampaignEvent e, CancellationToken cancellationToken = default) =>
        notifier.PublishAsync(e, CampaignAudience.Only([userId]), cancellationToken);

    public static Task NotifyUsersAsync(this ICampaignNotifier notifier, IReadOnlyCollection<Guid> userIds, CampaignEvent e, CancellationToken cancellationToken = default) =>
        userIds.Count == 0 ? Task.CompletedTask : notifier.PublishAsync(e, CampaignAudience.Only(userIds), cancellationToken);

    public static Task CharacterUpdatedAsync(this ICampaignNotifier notifier, Guid campaignId, Guid characterId, DateTimeOffset at, CancellationToken cancellationToken = default) =>
        notifier.NotifyAsync(new CampaignEvent(CampaignEventTypes.CharacterUpdated, campaignId, characterId, null, at), cancellationToken);

    public static Task ChangeRequestUpdatedAsync(this ICampaignNotifier notifier, Guid campaignId, Guid characterId, Guid requestId, DateTimeOffset at, CancellationToken cancellationToken = default) =>
        notifier.NotifyAsync(new CampaignEvent(CampaignEventTypes.ChangeRequestUpdated, campaignId, characterId, requestId, at), cancellationToken);

    public static Task ChangeRequestResolvedAsync(this ICampaignNotifier notifier, Guid requesterUserId, Guid campaignId, Guid characterId, Guid requestId, DateTimeOffset at, CancellationToken cancellationToken = default) =>
        notifier.NotifyUserAsync(requesterUserId, new CampaignEvent(CampaignEventTypes.ChangeRequestResolved, campaignId, characterId, requestId, at), cancellationToken);

    public static Task SessionUpdatedAsync(this ICampaignNotifier notifier, GameSession session, DateTimeOffset at, CancellationToken cancellationToken = default) =>
        notifier.NotifyAsync(new CampaignEvent(CampaignEventTypes.SessionUpdated, session.CampaignId, null, session.Id, at), cancellationToken);

    public static Task RestRequestUpdatedAsync(this ICampaignNotifier notifier, Guid campaignId, Guid characterId, Guid requestId, DateTimeOffset at, CancellationToken cancellationToken = default) =>
        notifier.NotifyAsync(new CampaignEvent(CampaignEventTypes.RestRequestUpdated, campaignId, characterId, requestId, at), cancellationToken);

    public static Task MembershipRemovedAsync(this ICampaignNotifier notifier, Guid campaignId, Guid userId, DateTimeOffset at, CancellationToken cancellationToken = default) =>
        notifier.NotifyUserAsync(userId, new CampaignEvent(CampaignEventTypes.MembershipRemoved, campaignId, null, null, at), cancellationToken);

    public static Task InvitationReceivedAsync(this ICampaignNotifier notifier, Guid campaignId, Guid userId, Guid invitationId, DateTimeOffset at, CancellationToken cancellationToken = default) =>
        notifier.NotifyUserAsync(userId, new CampaignEvent(CampaignEventTypes.InvitationReceived, campaignId, null, invitationId, at), cancellationToken);

    public static Task MembersUpdatedAsync(this ICampaignNotifier notifier, Guid campaignId, DateTimeOffset at, CancellationToken cancellationToken = default) =>
        notifier.NotifyAsync(new CampaignEvent(CampaignEventTypes.MembersUpdated, campaignId, null, null, at), cancellationToken);

    public static Task MapUpdatedAsync(this ICampaignNotifier notifier, Guid campaignId, Guid mapId, IReadOnlyCollection<Guid>? onlyUserIds, DateTimeOffset at, CancellationToken cancellationToken = default) =>
        notifier.MapEventAsync(CampaignEventTypes.MapUpdated, campaignId, mapId, onlyUserIds, at, cancellationToken);

    public static Task MapFogUpdatedAsync(this ICampaignNotifier notifier, Guid campaignId, Guid mapId, IReadOnlyCollection<Guid>? onlyUserIds, DateTimeOffset at, CancellationToken cancellationToken = default) =>
        notifier.MapEventAsync(CampaignEventTypes.MapFogUpdated, campaignId, mapId, onlyUserIds, at, cancellationToken);

    public static Task StashUpdatedAsync(this ICampaignNotifier notifier, Guid campaignId, DateTimeOffset at, CancellationToken cancellationToken = default) =>
        notifier.NotifyAsync(new CampaignEvent(CampaignEventTypes.PartyStashUpdated, campaignId, null, null, at), cancellationToken);

    private static Task MapEventAsync(this ICampaignNotifier notifier, string type, Guid campaignId, Guid mapId, IReadOnlyCollection<Guid>? onlyUserIds, DateTimeOffset at, CancellationToken cancellationToken)
    {
        var e = new CampaignEvent(type, campaignId, null, mapId, at);
        return onlyUserIds is null ? notifier.NotifyAsync(e, cancellationToken) : notifier.NotifyUsersAsync(onlyUserIds, e, cancellationToken);
    }
}
