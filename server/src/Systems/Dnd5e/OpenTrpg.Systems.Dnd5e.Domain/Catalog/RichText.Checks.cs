using System.Text.RegularExpressions;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static partial class RichText
{
    [GeneratedRegex(@"^ {0,3}#{1,6}(\s|$)")]
    private static partial Regex HeadingPattern();

    [GeneratedRegex(@"<[A-Za-z/!?]")]
    private static partial Regex HtmlPattern();

    [GeneratedRegex(@"\]\(|\]\[|^\s*\[[^\]]+\]:")]
    private static partial Regex WebLinkPattern();

    [GeneratedRegex(@"^\s*(```|~~~)")]
    private static partial Regex FencePattern();

    [GeneratedRegex(@"^\s*:?-+:?\s*$")]
    private static partial Regex SeparatorCellPattern();

    [GeneratedRegex(@"^([a-z]+):([a-z0-9-]+)$")]
    private static partial Regex TargetPattern();

    [GeneratedRegex(@"^([A-Za-z]+):")]
    private static partial Regex TypePrefixPattern();

    private static void CheckLine(Line line, List<RichTextIssue> issues, List<RichTextLink> links)
    {
        var text = line.Text;
        void Add(RichTextIssueKind kind, string detail = "") => issues.Add(new RichTextIssue(line.Entry, kind, detail));
        if (HeadingPattern().IsMatch(text))
        {
            Add(RichTextIssueKind.Heading);
        }

        if (FencePattern().IsMatch(text))
        {
            Add(RichTextIssueKind.Code);
        }

        if (HtmlPattern().IsMatch(text))
        {
            Add(RichTextIssueKind.Html);
        }

        if (text.Contains("![", StringComparison.Ordinal))
        {
            Add(RichTextIssueKind.Image);
        }

        if (WebLinkPattern().IsMatch(CatalogLinks.WithoutLinks(text)))
        {
            Add(RichTextIssueKind.WebLink);
        }

        for (var start = text.IndexOf("[[", StringComparison.Ordinal); start >= 0; start = text.IndexOf("[[", start + 2, StringComparison.Ordinal))
        {
            var end = text.IndexOf("]]", start + 2, StringComparison.Ordinal);
            var body = end < 0 ? null : text[(start + 2)..end];
            if (body is null || body.Contains('[', StringComparison.Ordinal) || body.Contains(']', StringComparison.Ordinal))
            {
                Add(RichTextIssueKind.LinkMalformed);
                continue;
            }

            var bar = body.IndexOf('|', StringComparison.Ordinal);
            var target = bar < 0 ? body : body[..bar];
            var label = bar < 0 ? null : body[(bar + 1)..];
            if (TypePrefixPattern().Match(target) is { Success: true } prefix && !CatalogLinks.IsType(prefix.Groups[1].Value))
            {
                Add(RichTextIssueKind.LinkTypeUnknown, prefix.Groups[1].Value);
            }
            else if (TargetPattern().Match(target) is not { Success: true } match
                || (label is not null && (label.Trim().Length == 0 || label.Contains('|', StringComparison.Ordinal))))
            {
                Add(RichTextIssueKind.LinkMalformed);
            }
            else
            {
                links.Add(new RichTextLink(line.Entry, match.Groups[1].Value, match.Groups[2].Value));
            }

            start = end;
        }
    }

    private static void CheckBlock(List<Line> block, List<RichTextIssue> issues)
    {
        var first = block[0].Text;
        if (first.StartsWith('\t') || first.StartsWith("    ", StringComparison.Ordinal))
        {
            issues.Add(new RichTextIssue(block[0].Entry, RichTextIssueKind.Code));
        }

        CheckNesting(block, issues);
        var table = new List<Line>();
        foreach (var line in block.Append(new Line(-1, string.Empty, true)))
        {
            if (line.Text.TrimStart().StartsWith('|'))
            {
                table.Add(line);
                continue;
            }

            if (table.Count > 0)
            {
                CheckTable(table, issues);
                table = [];
            }
        }
    }

    private static void CheckNesting(List<Line> block, List<RichTextIssue> issues)
    {
        int? baseIndent = null;
        int? nestedIndent = null;
        foreach (var line in block.Where(l => IsListItem(l.Text)))
        {
            var indent = line.Text.Length - line.Text.TrimStart().Length;
            if (baseIndent is null || indent <= baseIndent)
            {
                baseIndent ??= indent;
            }
            else if (nestedIndent is null || indent <= nestedIndent)
            {
                nestedIndent ??= indent;
            }
            else
            {
                issues.Add(new RichTextIssue(line.Entry, RichTextIssueKind.ListNesting));
            }
        }
    }

    private static void CheckTable(List<Line> table, List<RichTextIssue> issues)
    {
        var header = Cells(table[0].Text);
        if (table.Count < 2 || !IsSeparator(table[1].Text))
        {
            issues.Add(new RichTextIssue(table[0].Entry, RichTextIssueKind.TableSeparator));
            return;
        }

        foreach (var row in table.Skip(1))
        {
            var cells = Cells(row.Text);
            if (cells.Count != header.Count)
            {
                issues.Add(new RichTextIssue(row.Entry, RichTextIssueKind.TableColumns, string.Empty, header.Count, cells.Count));
            }
        }
    }

    private static bool IsSeparator(string row) => Cells(row) is { Count: > 0 } cells && cells.All(c => SeparatorCellPattern().IsMatch(c));

    private static List<string> Cells(string row)
    {
        var text = row.Trim();
        var cells = new List<string>();
        var start = text.StartsWith('|') ? 1 : 0;
        var depth = 0;
        for (var i = start; i < text.Length; i++)
        {
            if (text[i] == '\\')
            {
                i++;
            }
            else if (string.CompareOrdinal(text, i, "[[", 0, 2) == 0)
            {
                depth++;
                i++;
            }
            else if (depth > 0 && string.CompareOrdinal(text, i, "]]", 0, 2) == 0)
            {
                depth--;
                i++;
            }
            else if (text[i] == '|' && depth == 0)
            {
                cells.Add(text[start..i]);
                start = i + 1;
            }
        }

        if (start < text.Length)
        {
            cells.Add(text[start..]);
        }

        return cells;
    }
}
