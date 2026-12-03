using OpenTrpg.Core.Application.Abstractions;

namespace OpenTrpg.Core.Api.Realtime;

public sealed record HubEvent(string Type, Guid CampaignId, Guid? CharacterId, Guid? EntityId, DateTimeOffset At, long Seq, long? Prev)
{
    public const string SyncGap = "sync.gap";

    public static HubEvent From(CampaignEvent e, long seq, long? prev) =>
        new(e.Type, e.CampaignId, e.CharacterId, e.EntityId, e.At, seq, prev);

    public static HubEvent Gap(Guid campaignId, long seq, DateTimeOffset at) =>
        new(SyncGap, campaignId, null, null, at, seq, null);
}
