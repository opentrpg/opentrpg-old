using System.IO.Compression;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed class CountingHandler(string client, MeasurementLedger ledger) : DelegatingHandler
{
    public static readonly HttpRequestOptionsKey<string> Trigger = new("measurement-trigger");

    protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
    {
        request.Headers.AcceptEncoding.ParseAdd("gzip");
        var response = await base.SendAsync(request, cancellationToken);
        var wire = await response.Content.ReadAsByteArrayAsync(cancellationToken);
        var gzip = response.Content.Headers.ContentEncoding.Contains("gzip");
        var raw = gzip ? Decompress(wire) : wire;
        var content = new ByteArrayContent(raw);
        foreach (var header in response.Content.Headers.Where(h => h.Key is not "Content-Encoding" and not "Content-Length"))
        {
            content.Headers.TryAddWithoutValidation(header.Key, header.Value);
        }

        response.Content = content;
        if (request.Options.TryGetValue(Trigger, out var trigger))
        {
            ledger.Add(new HttpSample(client, ledger.Clock.Segment, ledger.Clock.Action, trigger, request.RequestUri!.AbsolutePath, wire.Length, raw.Length));
        }

        return response;
    }

    private static byte[] Decompress(byte[] wire)
    {
        using var input = new GZipStream(new MemoryStream(wire), CompressionMode.Decompress);
        using var output = new MemoryStream();
        input.CopyTo(output);
        return output.ToArray();
    }
}
