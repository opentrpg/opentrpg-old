using System.Globalization;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed record MeasurementRow(
    string Key,
    int Deliveries,
    int Dropped,
    int HubMessages,
    long HubBytes,
    int Requests,
    long GzipBytes,
    long RawBytes,
    double LatencyMedianMs,
    double LatencyP95Ms,
    double LatencyMaxMs);

public sealed record MeasurementReport(
    string Mode,
    IReadOnlyList<MeasurementRow> Segments,
    IReadOnlyList<MeasurementRow> SessionByEventType,
    IReadOnlyList<MeasurementRow> SessionByAction,
    IReadOnlyList<MeasurementRow> SessionByResource,
    IReadOnlyList<MeasurementRow> ByClient,
    MeasurementRow InitialLoad,
    MeasurementRow HubOverhead,
    IReadOnlyList<string> Divergent)
{
    private static readonly Regex Id = new("[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}", RegexOptions.Compiled);

    private static readonly JsonSerializerOptions Json = new() { WriteIndented = true, PropertyNamingPolicy = JsonNamingPolicy.CamelCase };

    public static MeasurementReport Build(MeasurementLedger ledger, MeasurementMode mode, IReadOnlyList<string> divergent)
    {
        var events = ledger.Events;
        var hub = ledger.Hub.Where(h => h.Segment != MeasurementSegments.Setup).ToList();
        var http = ledger.Http;
        var live = http.Where(r => r.Segment != MeasurementSegments.Setup).ToList();
        var eventHub = hub.Where(h => h.Kind is not (CountingWebSocket.Ping or CountingWebSocket.Control)).ToList();
        string[] segments = [MeasurementSegments.Session, MeasurementSegments.Reconnect, MeasurementSegments.Gap];
        var session = events.Where(e => e.Segment == MeasurementSegments.Session).ToList();
        return new MeasurementReport(
            mode.ToString(),
            [
                .. segments.Select(p => Row(p, events.Where(e => e.Segment == p), eventHub.Where(h => h.Segment == p), live.Where(r => r.Segment == p))),
                Row("total", events, eventHub, live),
            ],
            [.. session.Select(e => e.Type).Distinct().Order().Select(type => Row(
                type,
                session.Where(e => e.Type == type),
                eventHub.Where(h => h.Segment == MeasurementSegments.Session && h.Kind == type),
                live.Where(r => r.Segment == MeasurementSegments.Session && r.Trigger == type)))],
            [.. session.Select(e => e.Action).Distinct().Order().Select(action => Row(
                action,
                session.Where(e => e.Action == action),
                eventHub.Where(h => h.Segment == MeasurementSegments.Session && h.Action == action),
                live.Where(r => r.Segment == MeasurementSegments.Session && r.Action == action)))],
            [.. live.Where(r => r.Segment == MeasurementSegments.Session).GroupBy(r => Id.Replace(r.Path, "{id}")).OrderBy(g => g.Key).Select(g => Row(g.Key, [], [], g))],
            [.. events.Select(e => e.Client).Distinct().Order().Select(client => Row(
                client,
                events.Where(e => e.Client == client),
                eventHub.Where(h => h.Client == client),
                live.Where(r => r.Client == client)))],
            Row("initial load", [], [], http.Where(r => r.Segment == MeasurementSegments.Setup)),
            Row("pings and control", [], hub.Where(h => h.Kind is CountingWebSocket.Ping or CountingWebSocket.Control), []),
            divergent);
    }

    public string ToJson() => JsonSerializer.Serialize(this, Json);

    public string ToMarkdown()
    {
        var text = new StringBuilder();
        text.AppendLine(CultureInfo.InvariantCulture, $"# Realtime measurement ({Mode})");
        Table(text, "Segments", Segments);
        Table(text, "Session by event type", SessionByEventType);
        Table(text, "Session by action", SessionByAction);
        Table(text, "Session requests by resource", SessionByResource);
        Table(text, "By client (all segments)", ByClient);
        Table(text, "Outside events", [InitialLoad, HubOverhead]);
        text.AppendLine();
        text.AppendLine(CultureInfo.InvariantCulture, $"Divergent resources after the session: {Divergent.Count}");
        foreach (var path in Divergent)
        {
            text.AppendLine(CultureInfo.InvariantCulture, $"- {path}");
        }

        return text.ToString();
    }

    private static void Table(StringBuilder text, string title, IEnumerable<MeasurementRow> rows)
    {
        text.AppendLine();
        text.AppendLine(CultureInfo.InvariantCulture, $"## {title}");
        text.AppendLine();
        text.AppendLine("| key | deliveries | dropped | hub msgs | hub bytes | requests | bytes gzip | bytes raw | p50 ms | p95 ms | max ms |");
        text.AppendLine("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|");
        foreach (var r in rows)
        {
            text.AppendLine(CultureInfo.InvariantCulture,
                $"| {r.Key} | {r.Deliveries} | {r.Dropped} | {r.HubMessages} | {r.HubBytes} | {r.Requests} | {r.GzipBytes} | {r.RawBytes} | {r.LatencyMedianMs:0.0} | {r.LatencyP95Ms:0.0} | {r.LatencyMaxMs:0.0} |");
        }
    }

    private static MeasurementRow Row(string key, IEnumerable<EventSample> events, IEnumerable<HubSample> hub, IEnumerable<HttpSample> http)
    {
        var delivered = events.Where(e => !e.Dropped).ToList();
        var latencies = delivered.Select(e => e.LatencyMs).Order().ToList();
        var requests = http.ToList();
        var messages = hub.ToList();
        return new MeasurementRow(
            key,
            delivered.Count,
            events.Count(e => e.Dropped),
            messages.Count,
            messages.Sum(h => h.Bytes),
            requests.Count,
            requests.Sum(r => r.WireBytes),
            requests.Sum(r => r.RawBytes),
            Math.Round(Percentile(latencies, 0.5), 1),
            Math.Round(Percentile(latencies, 0.95), 1),
            Math.Round(latencies.LastOrDefault(), 1));
    }

    private static double Percentile(IReadOnlyList<double> sorted, double p) =>
        sorted.Count == 0 ? 0 : sorted[Math.Max(0, (int)Math.Ceiling(p * sorted.Count) - 1)];
}
