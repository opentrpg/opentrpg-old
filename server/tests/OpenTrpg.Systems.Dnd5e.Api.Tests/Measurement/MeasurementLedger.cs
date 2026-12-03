using System.Diagnostics;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed record HttpSample(string Client, string Segment, string Action, string Trigger, string Path, long WireBytes, long RawBytes);

public sealed record HubSample(string Client, string Segment, string Action, string Kind, long Bytes);

public sealed record EventSample(string Client, string Segment, string Action, string Type, double LatencyMs, bool Dropped);

public sealed class SessionClock
{
    private readonly Stopwatch _watch = Stopwatch.StartNew();

    public double Now => _watch.Elapsed.TotalMilliseconds;

    public string Segment { get; set; } = MeasurementSegments.Setup;

    public string Action { get; private set; } = MeasurementSegments.Setup;

    public double ActionStart { get; private set; }

    public void StartAction(string action)
    {
        Action = action;
        ActionStart = Now;
    }
}

public static class MeasurementSegments
{
    public const string Setup = "setup";
    public const string Session = "session";
    public const string Reconnect = "reconnect";
    public const string Gap = "gap";
}

public sealed class MeasurementLedger
{
    private readonly List<HttpSample> _http = [];
    private readonly List<HubSample> _hub = [];
    private readonly List<EventSample> _events = [];

    public SessionClock Clock { get; } = new();

    public IReadOnlyList<HttpSample> Http => Snapshot(_http);

    public IReadOnlyList<HubSample> Hub => Snapshot(_hub);

    public IReadOnlyList<EventSample> Events => Snapshot(_events);

    public void Add(HttpSample sample) => Append(_http, sample);

    public void Add(HubSample sample) => Append(_hub, sample);

    public void Add(EventSample sample) => Append(_events, sample);

    private void Append<T>(List<T> list, T item)
    {
        lock (this)
        {
            list.Add(item);
        }
    }

    private IReadOnlyList<T> Snapshot<T>(List<T> list)
    {
        lock (this)
        {
            return [.. list];
        }
    }
}
