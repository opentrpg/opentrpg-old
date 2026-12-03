using System.Net.WebSockets;
using System.Text;
using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed class CountingWebSocket(WebSocket inner, string client, MeasurementLedger ledger) : WebSocket
{
    public const string Ping = "ping";
    public const string Control = "control";
    private const char Separator = '\u001e';
    private readonly MemoryStream _message = new();

    public override WebSocketCloseStatus? CloseStatus => inner.CloseStatus;

    public override string? CloseStatusDescription => inner.CloseStatusDescription;

    public override WebSocketState State => inner.State;

    public override string? SubProtocol => inner.SubProtocol;

    public override void Abort() => inner.Abort();

    public override Task CloseAsync(WebSocketCloseStatus closeStatus, string? statusDescription, CancellationToken cancellationToken) =>
        inner.CloseAsync(closeStatus, statusDescription, cancellationToken);

    public override Task CloseOutputAsync(WebSocketCloseStatus closeStatus, string? statusDescription, CancellationToken cancellationToken) =>
        inner.CloseOutputAsync(closeStatus, statusDescription, cancellationToken);

    public override void Dispose() => inner.Dispose();

    public override Task SendAsync(ArraySegment<byte> buffer, WebSocketMessageType messageType, bool endOfMessage, CancellationToken cancellationToken) =>
        inner.SendAsync(buffer, messageType, endOfMessage, cancellationToken);

    public override ValueTask SendAsync(ReadOnlyMemory<byte> buffer, WebSocketMessageType messageType, bool endOfMessage, CancellationToken cancellationToken) =>
        inner.SendAsync(buffer, messageType, endOfMessage, cancellationToken);

    public override async Task<WebSocketReceiveResult> ReceiveAsync(ArraySegment<byte> buffer, CancellationToken cancellationToken)
    {
        var result = await inner.ReceiveAsync(buffer, cancellationToken);
        Count(buffer.AsSpan(0, result.Count), result.EndOfMessage, result.MessageType);
        return result;
    }

    public override async ValueTask<ValueWebSocketReceiveResult> ReceiveAsync(Memory<byte> buffer, CancellationToken cancellationToken)
    {
        var result = await inner.ReceiveAsync(buffer, cancellationToken);
        Count(buffer.Span[..result.Count], result.EndOfMessage, result.MessageType);
        return result;
    }

    private void Count(ReadOnlySpan<byte> chunk, bool endOfMessage, WebSocketMessageType type)
    {
        if (type == WebSocketMessageType.Close)
        {
            return;
        }

        _message.Write(chunk);
        if (!endOfMessage)
        {
            return;
        }

        var payload = Encoding.UTF8.GetString(_message.ToArray());
        var header = _message.Length < 126 ? 2 : _message.Length < 65536 ? 4 : 10;
        _message.SetLength(0);
        foreach (var message in payload.Split(Separator, StringSplitOptions.RemoveEmptyEntries))
        {
            ledger.Add(new HubSample(client, ledger.Clock.Segment, ledger.Clock.Action, Kind(message), Encoding.UTF8.GetByteCount(message) + 1 + header));
            header = 0;
        }
    }

    private static string Kind(string message)
    {
        using var json = JsonDocument.Parse(message);
        var root = json.RootElement;
        if (!root.TryGetProperty("type", out var type))
        {
            return Control;
        }

        return type.GetInt32() switch
        {
            6 => Ping,
            1 when root.GetProperty("target").GetString() == "campaignEvent" =>
                root.GetProperty("arguments")[0].GetProperty("type").GetString() ?? Control,
            _ => Control,
        };
    }
}
