using System.Text.RegularExpressions;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum RichTextIssueKind
{
    Heading,
    Html,
    Image,
    WebLink,
    Code,
    TableSeparator,
    TableColumns,
    ListNesting,
    LinkMalformed,
    LinkTypeUnknown,
    PlainMarkup,
}

public sealed record RichTextIssue(int Entry, RichTextIssueKind Kind, string Detail = "", int Expected = 0, int Actual = 0);

public sealed record RichTextLink(int Entry, string Type, string Index);

public sealed record RichTextScan(IReadOnlyList<RichTextIssue> Issues, IReadOnlyList<RichTextLink> Links);

public static partial class RichText
{
    private readonly record struct Line(int Entry, string Text, bool StartsBlock);

    private static readonly string[] PlainMarkup = ["**", "__", "[["];

    [GeneratedRegex(@"^\s*([-*]|\d{1,3}\.)\s+\S")]
    private static partial Regex ListItemPattern();

    public static bool IsTableRow(string entry) => entry.StartsWith('|');

    public static bool IsListItem(string entry) => ListItemPattern().IsMatch(entry);

    public static bool SameBlock(string previous, string next) =>
        (IsTableRow(LastLine(previous)) && IsTableRow(next)) || (IsListItem(LastLine(previous)) && IsListItem(next));

    public static string Join(IReadOnlyList<string> entries)
    {
        var parts = new List<string>();
        for (var i = 0; i < entries.Count; i++)
        {
            if (i > 0)
            {
                parts.Add(SameBlock(entries[i - 1], entries[i]) ? "\n" : "\n\n");
            }

            parts.Add(entries[i]);
        }

        return string.Concat(parts);
    }

    public static RichTextScan ScanEntries(IReadOnlyList<string> entries)
    {
        var lines = new List<Line>();
        for (var i = 0; i < entries.Count; i++)
        {
            AddLines(lines, i, entries[i], i == 0 || !SameBlock(entries[i - 1], entries[i]));
        }

        return Scan(lines);
    }

    public static RichTextScan ScanDocument(string text)
    {
        var lines = new List<Line>();
        AddLines(lines, 0, text, true);
        return Scan(lines);
    }

    public static bool HasPlainMarkup(string text) =>
        PlainMarkup.Any(m => text.Contains(m, StringComparison.Ordinal));

    private static void AddLines(List<Line> lines, int entry, string text, bool startsBlock)
    {
        var breakNext = startsBlock;
        foreach (var raw in text.Replace("\r", string.Empty, StringComparison.Ordinal).Split('\n'))
        {
            if (raw.Trim().Length == 0)
            {
                breakNext = true;
                continue;
            }

            lines.Add(new Line(entry, raw, breakNext));
            breakNext = false;
        }
    }

    private static string LastLine(string entry) => entry[(entry.LastIndexOf('\n') + 1)..];

    private static RichTextScan Scan(List<Line> lines)
    {
        var issues = new List<RichTextIssue>();
        var links = new List<RichTextLink>();
        var block = new List<Line>();
        foreach (var line in lines)
        {
            if (line.StartsBlock && block.Count > 0)
            {
                CheckBlock(block, issues);
                block = [];
            }

            block.Add(line);
            CheckLine(line, issues, links);
        }

        if (block.Count > 0)
        {
            CheckBlock(block, issues);
        }

        return new RichTextScan(
            issues.DistinctBy(i => (i.Entry, i.Kind, i.Detail)).ToList(),
            links);
    }
}
