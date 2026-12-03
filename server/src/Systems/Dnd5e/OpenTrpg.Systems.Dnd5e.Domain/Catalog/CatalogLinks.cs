using System.Text;
using System.Text.RegularExpressions;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record CatalogLinkTarget(string Type, string Index);

public sealed record CatalogLinkName(string Index, string Name, string Source, string LocalizedJson);

public static partial class CatalogLinks
{
    public const string Spell = "spell";

    public const string Item = "item";

    public const string Feat = "feat";

    public const string Option = "option";

    public const string Feature = "feature";

    public const string Condition = "condition";

    public const string Creature = "creature";

    public const string Class = "class";

    public const string Race = "race";

    public const string Background = "background";

    public const string Rule = "rule";

    public static readonly IReadOnlyList<string> Types =
        [Spell, Item, Feat, Option, Feature, Condition, Creature, Class, Race, Background, Rule];

    public static bool IsType(string type) => Types.Contains(type, StringComparer.Ordinal);

    [GeneratedRegex(@"\[\[(spell|item|feat|option|feature|condition|creature|class|race|background|rule):([a-z0-9-]+)\]\]")]
    private static partial Regex LabellessPattern();

    [GeneratedRegex(@"\[\[([a-z]+):([a-z0-9-]+)(?:\|[^\[\]\n|]+)?\]\]")]
    private static partial Regex AnyPattern();

    public static IEnumerable<CatalogLinkTarget> Labelless(string text) =>
        text.Contains("[[", StringComparison.Ordinal)
            ? LabellessPattern().Matches(text).Select(m => new CatalogLinkTarget(m.Groups[1].Value, m.Groups[2].Value))
            : [];

    public static string WithLabels(string text, Func<CatalogLinkTarget, string?> name) =>
        !text.Contains("[[", StringComparison.Ordinal)
            ? text
            : LabellessPattern().Replace(text, m =>
            {
                var target = new CatalogLinkTarget(m.Groups[1].Value, m.Groups[2].Value);
                return $"[[{target.Type}:{target.Index}|{Label(name(target)) ?? target.Index}]]";
            });

    public static string WithoutLinks(string text) => AnyPattern().Replace(text, "link");

    private static string? Label(string? name)
    {
        if (string.IsNullOrWhiteSpace(name))
        {
            return null;
        }

        var label = new StringBuilder(name.Length);
        foreach (var c in name.Where(c => c is not ('[' or ']' or '|' or '\n' or '\r')))
        {
            label.Append(c);
        }

        return label.Length == 0 ? null : label.ToString().Trim();
    }
}
