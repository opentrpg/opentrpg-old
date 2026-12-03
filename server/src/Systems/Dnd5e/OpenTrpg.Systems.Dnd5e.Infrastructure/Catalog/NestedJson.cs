using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class NestedJsonException(string message, string innerPath, Exception inner) : JsonException(message, inner)
{
    public string InnerPath { get; } = innerPath;

    public static string FullPath(JsonException exception) =>
        (exception.Path ?? string.Empty) + (exception as NestedJsonException)?.InnerPath;

    public static JsonException Origin(JsonException exception) =>
        exception is NestedJsonException { InnerException: JsonException inner } ? Origin(inner) : exception;
}

internal static class NestedJson
{
    public static T? Deserialize<T>(ref Utf8JsonReader reader, JsonSerializerOptions options)
    {
        try
        {
            return JsonSerializer.Deserialize<T>(ref reader, options);
        }
        catch (JsonException exception)
        {
            throw new NestedJsonException(exception.Message, NestedJsonException.FullPath(exception).TrimStart('$'), exception);
        }
    }
}
