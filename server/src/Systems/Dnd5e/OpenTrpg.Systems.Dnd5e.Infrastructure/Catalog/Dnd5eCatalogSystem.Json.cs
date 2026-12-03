using System.Text.Json;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Application.ContentPacks;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class Dnd5eCatalogSystem
{
    internal static ContentPackInvalidException Invalid(IReadOnlyList<string> errors) =>
        new(errors.Count <= MaxErrors
            ? errors
            : [.. errors.Take(MaxErrors), string.Format(Strings.PackMoreErrors, errors.Count - MaxErrors)]);

    internal static async Task<PackJson> DeserializeAsync(Stream json, CancellationToken cancellationToken)
    {
        try
        {
            return await JsonSerializer.DeserializeAsync<PackJson>(json, JsonOptions, cancellationToken)
                ?? throw Invalid([Strings.PackMustBeJsonObject]);
        }
        catch (JsonException exception)
        {
            throw Invalid([DescribeJsonError(exception)]);
        }
    }

    private static string DescribeJsonError(JsonException exception)
    {
        var path = NestedJsonException.FullPath(exception).TrimStart('$').TrimStart('.');
        var origin = NestedJsonException.Origin(exception);
        if (origin.Message.Contains("could not be mapped", StringComparison.Ordinal)
            && UnmappedPropertyPattern().Match(origin.Message) is { Success: true } match)
        {
            var property = match.Groups[1].Value;
            var propertyPath = path.Length == 0 ? property
                : path == property || path.EndsWith($".{property}", StringComparison.Ordinal) ? path
                : $"{path}.{property}";
            return string.Format(Strings.PackJsonUnknownProperty, propertyPath);
        }

        if (exception.LineNumber is { } line)
        {
            var location = string.Format(Strings.PackJsonLocation, line + 1, (exception.BytePositionInLine ?? 0) + 1);
            return origin.InnerException is null && origin.Message.Contains("could not be converted", StringComparison.Ordinal)
                ? string.Format(Strings.PackJsonInvalidValueType, (path.Length == 0 ? "$" : path), location)
                : string.Format(Strings.PackJsonInvalidAt, (path.Length == 0 ? "$" : path), location);
        }

        return string.Format(Strings.PackJsonInvalid, (path.Length == 0 ? "$" : path));
    }

    [GeneratedRegex("JSON property '([^']+)'")]
    private static partial Regex UnmappedPropertyPattern();
}
