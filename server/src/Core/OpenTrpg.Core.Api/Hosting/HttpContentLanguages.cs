using System.Globalization;
using Microsoft.Net.Http.Headers;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Api.Hosting;

internal sealed class HttpContentLanguages(IHttpContextAccessor accessor) : IContentLanguages
{
    public IReadOnlyList<string> Current =>
        accessor.HttpContext?.Request.Headers.AcceptLanguage is { Count: > 0 } header ? Parse(header.ToString()) : [];

    public static IReadOnlyList<string> Parse(string header)
    {
        if (!StringWithQualityHeaderValue.TryParseList(header.Split(','), out var values))
        {
            return [];
        }

        var result = new List<string>();
        foreach (var value in values.Where(v => (v.Quality ?? 1) > 0).OrderByDescending(v => v.Quality ?? 1))
        {
            var parts = value.Value.ToString().Split('-', 2);
            var language = parts[0].ToLowerInvariant();
            var region = parts.Length == 2 ? $"{language}-{parts[1].ToUpperInvariant()}" : null;
            foreach (var code in new[] { region, language })
            {
                if (LocalizedText.IsLanguage(code) && !result.Contains(code!))
                {
                    result.Add(code!);
                }
            }
        }

        return result;
    }
}
