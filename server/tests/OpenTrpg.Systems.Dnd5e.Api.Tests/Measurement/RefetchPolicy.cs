using OpenTrpg.Core.Api.Realtime;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public enum MeasurementMode
{
    Refetch,
    LineRefetch,
    Delta,
}

public enum Resource
{
    CharacterList,
    CharacterLine,
    CharacterDetail,
    Inventory,
    Party,
    RestRequests,
    ChangeRequests,
    Stash,
    Shops,
    MySessions,
    Messages,
    UnreadCount,
    Activity,
}

public readonly record struct Invalidation(Resource Resource, Guid? CharacterId = null);

public static class RefetchPolicy
{
    public static IReadOnlySet<Resource> PlayerScreen { get; } = new HashSet<Resource>
    {
        Resource.CharacterList, Resource.CharacterDetail, Resource.Inventory, Resource.Messages, Resource.UnreadCount,
    };

    public static IReadOnlySet<Resource> DmScreen { get; } = new HashSet<Resource>
    {
        Resource.Party, Resource.RestRequests, Resource.ChangeRequests, Resource.Stash, Resource.Shops, Resource.MySessions, Resource.Activity,
    };

    public static IReadOnlyList<Invalidation> Invalidated(MeasurementMode mode, HubEvent e) => mode switch
    {
        MeasurementMode.Refetch => Refetched(e, false),
        MeasurementMode.LineRefetch or MeasurementMode.Delta => Refetched(e, true),
        _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, null),
    };

    public static IReadOnlyList<Invalidation> FullRefresh { get; } =
    [
        .. Characters(null, false),
        new(Resource.RestRequests), new(Resource.Shops), new(Resource.Stash), new(Resource.ChangeRequests),
        new(Resource.Messages), new(Resource.UnreadCount), new(Resource.MySessions),
    ];

    public static string Path(Resource resource, Guid campaignId, Guid? characterId) => resource switch
    {
        Resource.CharacterList => $"/api/v1/campaigns/{campaignId}/characters",
        Resource.CharacterLine => $"/api/v1/campaigns/{campaignId}/characters/{characterId}",
        Resource.CharacterDetail => $"/api/v1/characters/{characterId}",
        Resource.Inventory => $"/api/v1/characters/{characterId}/inventory",
        Resource.Party => $"/api/v1/systems/dnd5e/campaigns/{campaignId}/party",
        Resource.RestRequests => $"/api/v1/campaigns/{campaignId}/rest-requests?status=Pending",
        Resource.ChangeRequests => $"/api/v1/campaigns/{campaignId}/change-requests?status=Pending",
        Resource.Stash => $"/api/v1/campaigns/{campaignId}/stash",
        Resource.Shops => $"/api/v1/campaigns/{campaignId}/shops",
        Resource.MySessions => "/api/v1/me/sessions",
        Resource.Messages => $"/api/v1/campaigns/{campaignId}/messages",
        Resource.UnreadCount => $"/api/v1/campaigns/{campaignId}/messages/unread-count",
        Resource.Activity => $"/api/v1/campaigns/{campaignId}/activity",
        _ => throw new ArgumentOutOfRangeException(nameof(resource), resource, null),
    };

    private static IReadOnlyList<Invalidation> Refetched(HubEvent e, bool lines) => e.Type switch
    {
        CampaignEventTypes.CharacterUpdated => Characters(e.CharacterId, lines),
        CampaignEventTypes.RestRequestUpdated => [new(Resource.RestRequests), .. Characters(e.CharacterId, lines)],
        CampaignEventTypes.ChangeRequestUpdated => [new(Resource.ChangeRequests)],
        CampaignEventTypes.ChangeRequestResolved => [new(Resource.ChangeRequests), .. Characters(e.CharacterId, lines)],
        CampaignEventTypes.MessageReceived => [new(Resource.Messages), new(Resource.UnreadCount)],
        CampaignEventTypes.MessageRead => [new(Resource.Messages)],
        CampaignEventTypes.PartyStashUpdated => [new(Resource.Stash)],
        CampaignEventTypes.ShopUpdated => [new(Resource.Shops)],
        CampaignEventTypes.SessionUpdated => [new(Resource.MySessions)],
        CampaignEventTypes.ActivityLogged => [new(Resource.Activity)],
        CampaignEventTypes.CampaignUpdated => Characters(null, lines),
        Dnd5eEventTypes.PartyRest or Dnd5eEventTypes.PartyNewDay => Characters(null, lines),
        Dnd5eEventTypes.LevelUpGranted => Characters(e.CharacterId, lines),
        _ => [],
    };

    private static IReadOnlyList<Invalidation> Characters(Guid? characterId, bool lines) =>
    [
        new(Resource.CharacterDetail, characterId), new(Resource.Inventory, characterId),
        lines && characterId is not null ? new(Resource.CharacterLine, characterId) : new(Resource.CharacterList),
        new(Resource.Party),
    ];
}
