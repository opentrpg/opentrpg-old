using System.Collections.Concurrent;
using OpenTrpg.Core.Application.Abstractions;
using Microsoft.Extensions.Options;

namespace OpenTrpg.Core.Api.Realtime;

public sealed record LoggedEvent(long Seq, CampaignEvent Event, CampaignAudience Audience, DateTimeOffset LoggedAt);

public sealed class CampaignStream(long start)
{
    public SemaphoreSlim Gate { get; } = new(1, 1);

    public long Seq { get; set; } = start;

    public Queue<LoggedEvent> Ring { get; } = new();

    public Dictionary<string, long> Sent { get; set; } = [];
}

public sealed class CampaignEventLog(IOptions<RealtimeOptions> options, IDateTimeProvider clock)
{
    private readonly ConcurrentDictionary<Guid, CampaignStream> _streams = new();
    private readonly long _start = clock.UtcNow.ToUnixTimeMilliseconds() * 1000;

    public CampaignStream Stream(Guid campaignId) => _streams.GetOrAdd(campaignId, _ => new CampaignStream(_start));

    public long Append(CampaignStream stream, CampaignEvent e, CampaignAudience audience)
    {
        var now = clock.UtcNow;
        stream.Seq++;
        stream.Ring.Enqueue(new LoggedEvent(stream.Seq, e, audience, now));
        Trim(stream, now);
        return stream.Seq;
    }

    public IReadOnlyList<LoggedEvent>? Replay(CampaignStream stream, long lastSeq, Guid userId)
    {
        Trim(stream, clock.UtcNow);
        var first = stream.Ring.TryPeek(out var oldest) ? oldest.Seq : stream.Seq + 1;
        if (lastSeq > stream.Seq || lastSeq < first - 1)
        {
            return null;
        }

        return stream.Ring.Where(e => e.Seq > lastSeq && e.Audience.Reaches(userId)).ToList();
    }

    private void Trim(CampaignStream stream, DateTimeOffset now)
    {
        var limit = options.Value;
        var since = now.AddMinutes(-limit.ReplayMinutes);
        while (stream.Ring.TryPeek(out var oldest) && (stream.Ring.Count > limit.ReplayEvents || oldest.LoggedAt < since))
        {
            stream.Ring.Dequeue();
        }
    }
}
