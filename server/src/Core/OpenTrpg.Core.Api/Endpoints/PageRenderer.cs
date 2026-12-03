using System.Globalization;
using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.RegularExpressions;

namespace OpenTrpg.Core.Api.Endpoints;

internal static partial class PageRenderer
{
    private const string ScriptTexts = "/*texts*/{}";

    public static IResult Render(HttpContext context, IWebHostEnvironment environment, string fileName, IReadOnlyDictionary<string, string> texts)
    {
        var file = environment.WebRootFileProvider.GetFileInfo(fileName);
        if (!file.Exists)
        {
            return Results.NotFound();
        }

        string template;
        using (var reader = new StreamReader(file.CreateReadStream()))
        {
            template = reader.ReadToEnd();
        }

        var html = Placeholder().Replace(template, match => match.Groups[1].Value switch
        {
            "lang" => CultureInfo.CurrentUICulture.TwoLetterISOLanguageName,
            var name when texts.TryGetValue(name, out var text) => HtmlEncoder.Default.Encode(text),
            _ => match.Value,
        });
        html = html.Replace(ScriptTexts, JsonSerializer.Serialize(texts), StringComparison.Ordinal);

        context.Response.Headers.CacheControl = "no-store";
        context.Response.Headers["Referrer-Policy"] = "no-referrer";
        context.Response.Headers.Vary = "Accept-Language";
        return Results.Content(html, "text/html; charset=utf-8");
    }

    [GeneratedRegex(@"\{\{([A-Za-z]+)\}\}")]
    private static partial Regex Placeholder();
}
