using OpenTrpg.Core.Api.Realtime;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public enum MeasurementMode
{
    Refetch,
}

public enum Resource
{
    CharacterList,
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
        MeasurementMode.Refetch => Refetched(e),
        _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, null),
    };

    public static IReadOnlyList<Invalidation> FullRefresh { get; } =
    [
        .. Characters(null),
        new(Resource.RestRequests), new(Resource.Shops), new(Resource.Stash), new(Resource.ChangeRequests),
        new(Resource.Messages), new(Resource.UnreadCount), new(Resource.MySessions),
    ];

    public static string Path(Resource resource, Guid campaignId, Guid? characterId) => resource switch
    {
        Resource.CharacterList => $"/api/v1/campaigns/{campaignId}/characters",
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

    private static IReadOnlyList<Invalidation> Refetched(HubEvent e) => e.Type switch
    {
        CampaignEventTypes.CharacterUpdated => Characters(e.CharacterId),
        CampaignEventTypes.RestRequestUpdated => [new(Resource.RestRequests), .. Characters(e.CharacterId)],
        CampaignEventTypes.ChangeRequestUpdated => [new(Resource.ChangeRequests)],
        CampaignEventTypes.ChangeRequestResolved => [new(Resource.ChangeRequests), .. Characters(e.CharacterId)],
        CampaignEventTypes.MessageReceived => [new(Resource.Messages), new(Resource.UnreadCount)],
        CampaignEventTypes.PartyStashUpdated => [new(Resource.Stash)],
        CampaignEventTypes.ShopUpdated => [new(Resource.Shops)],
        CampaignEventTypes.SessionUpdated => [new(Resource.MySessions)],
        CampaignEventTypes.ActivityLogged => [new(Resource.Activity)],
        CampaignEventTypes.CampaignUpdated => Characters(null),
        Dnd5eEventTypes.PartyRest or Dnd5eEventTypes.PartyNewDay => Characters(null),
        Dnd5eEventTypes.LevelUpGranted => Characters(e.CharacterId),
        _ => [],
    };

    private static IReadOnlyList<Invalidation> Characters(Guid? characterId) =>
    [
        new(Resource.CharacterDetail, characterId), new(Resource.Inventory, characterId),
        new(Resource.CharacterList), new(Resource.Party),
    ];
}
