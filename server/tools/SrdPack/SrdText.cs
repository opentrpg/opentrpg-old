using System.Text.Json.Nodes;
using System.Text.RegularExpressions;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdText
{
    [GeneratedRegex(@"^ {0,3}#{1,6}[ \t]+(.+?)[ \t#]*$", RegexOptions.Multiline)]
    private static partial Regex HeadingPattern();

    public static string BoldHeadings(string text) => HeadingPattern().Replace(text, m => $"**{m.Groups[1].Value}**");

    public static void BoldHeadings(JsonNode? node)
    {
        switch (node)
        {
            case JsonObject obj:
                foreach (var key in obj.Select(p => p.Key).ToList())
                {
                    if (Rewrite(obj[key]) is { } bold)
                    {
                        obj[key] = bold;
                    }
                }

                break;
            case JsonArray array:
                for (var i = 0; i < array.Count; i++)
                {
                    if (Rewrite(array[i]) is { } bold)
                    {
                        array[i] = bold;
                    }
                }

                break;
        }
    }

    private static JsonNode? Rewrite(JsonNode? node)
    {
        if (node is JsonValue value && value.TryGetValue<string>(out var text))
        {
            var bold = BoldHeadings(text);
            return bold == text ? null : JsonValue.Create(bold);
        }

        BoldHeadings(node);
        return null;
    }
}
