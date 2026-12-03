using System.Text.Json;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Users;

public sealed partial class ImportUsersHandler
{
    private static List<JsonElement> Parse(ReadOnlyMemory<byte> content)
    {
        if (content.Length > UserArchiveFormat.MaxBytes)
        {
            throw AppException.PayloadTooLarge(Strings.UserArchiveTooLarge);
        }

        JsonDocument document;
        try
        {
            document = JsonDocument.Parse(content, new JsonDocumentOptions { MaxDepth = UserArchiveFormat.MaxDepth });
        }
        catch (JsonException)
        {
            throw AppException.Validation("file", Strings.UserArchiveNotJson);
        }

        using (document)
        {
            var root = document.RootElement;
            if (root.ValueKind != JsonValueKind.Object)
            {
                throw AppException.Validation("file", Strings.UserArchiveNotOpenTrpg);
            }

            if (ReadString(root, "format") != UserArchiveFormat.Format)
            {
                throw AppException.Validation("format", string.Format(Strings.UserArchiveFormatInvalid, UserArchiveFormat.Format));
            }

            if (!root.TryGetProperty("version", out var version) || version.ValueKind != JsonValueKind.Number
                || !version.TryGetInt32(out var number) || number != UserArchiveFormat.Version)
            {
                throw AppException.Validation("version", Strings.UserArchiveVersionUnsupported);
            }

            if (!root.TryGetProperty("users", out var list) || list.ValueKind != JsonValueKind.Array)
            {
                throw AppException.Validation("users", Strings.UserArchiveUsersMissing);
            }

            if (list.GetArrayLength() > UserArchiveFormat.MaxUsers)
            {
                throw AppException.Validation("users", string.Format(Strings.UserArchiveTooManyUsers, UserArchiveFormat.MaxUsers));
            }

            return list.EnumerateArray().Select(e => e.Clone()).ToList();
        }
    }

    private static string? ReadString(JsonElement element, string name) =>
        element.TryGetProperty(name, out var value) && value.ValueKind == JsonValueKind.String ? value.GetString() : null;

    private static bool TryReadBool(JsonElement element, string name, bool fallback, out bool value)
    {
        value = fallback;
        if (!element.TryGetProperty(name, out var property) || property.ValueKind == JsonValueKind.Null)
        {
            return true;
        }

        if (property.ValueKind is JsonValueKind.True or JsonValueKind.False)
        {
            value = property.GetBoolean();
            return true;
        }

        return false;
    }
}
