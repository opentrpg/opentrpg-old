using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal enum TextKind
{
    Plain,
    Rich,
}

internal sealed partial class ContentPackValidator
{
    private readonly List<(string Path, string Type, string Index)> _textLinks = [];

    private readonly Dictionary<string, TextKind> _textKinds = new(StringComparer.Ordinal);

    [GeneratedRegex(@"\[\d+\]|(?<=^|\.)localized\.[A-Za-z-]+\.")]
    private static partial Regex FieldKeyNoise();

    private void RememberKind(string path, TextKind kind) => _textKinds[FieldKeyNoise().Replace(path, string.Empty)] = kind;

    private TextKind KindOf(string path, TextFieldKind field) =>
        _textKinds.TryGetValue(FieldKeyNoise().Replace(path, string.Empty), out var kind) ? kind
        : field == TextFieldKind.Paragraphs ? TextKind.Rich : TextKind.Plain;

    public void CheckText(string path, string text, TextKind kind)
    {
        RememberKind(path, kind);
        if (kind == TextKind.Rich)
        {
            Report(RichText.ScanDocument(text), _ => path);
        }
        else if (RichText.HasPlainMarkup(text))
        {
            AddError(path, Strings.PackTextPlainOnly);
        }
    }

    public void CheckTexts(IReadOnlyList<(string Path, string Text)> entries, TextKind kind)
    {
        foreach (var (path, _) in entries)
        {
            RememberKind(path, kind);
        }

        if (kind == TextKind.Rich)
        {
            Report(RichText.ScanEntries(entries.Select(e => e.Text).ToList()), i => entries[i].Path);
            return;
        }

        foreach (var (path, text) in entries)
        {
            CheckText(path, text, kind);
        }
    }

    private void Report(RichTextScan scan, Func<int, string> path)
    {
        foreach (var issue in scan.Issues)
        {
            AddError(path(issue.Entry), Message(issue));
        }

        foreach (var link in scan.Links)
        {
            _textLinks.Add((path(link.Entry), link.Type, link.Index));
        }
    }

    private static string Message(RichTextIssue issue) => issue.Kind switch
    {
        RichTextIssueKind.Heading => Strings.PackTextHeading,
        RichTextIssueKind.Html => Strings.PackTextHtml,
        RichTextIssueKind.Image => Strings.PackTextImage,
        RichTextIssueKind.WebLink => Strings.PackTextWebLink,
        RichTextIssueKind.Code => Strings.PackTextCode,
        RichTextIssueKind.TableSeparator => Strings.PackTextTableSeparator,
        RichTextIssueKind.TableColumns => string.Format(Strings.PackTextTableColumns, issue.Expected, issue.Actual),
        RichTextIssueKind.ListNesting => Strings.PackTextListNesting,
        RichTextIssueKind.LinkTypeUnknown => string.Format(Strings.PackLinkTypeUnknown, issue.Detail, string.Join(", ", CatalogLinks.Types)),
        RichTextIssueKind.PlainMarkup => Strings.PackTextPlainOnly,
        _ => Strings.PackLinkMalformed,
    };

    private void CheckTextLinkReferences(ContentPackRows rows)
    {
        var own = PackLinkTargets.Of(rows);
        var reach = _context.LinkTargets ?? PackLinkTargets.Empty;
        foreach (var (path, type, index) in _textLinks)
        {
            if (!PackLinkTargets.Contains(own, type, index) && !PackLinkTargets.Contains(reach, type, index))
            {
                AddError(path, string.Format(Strings.PackLinkTargetUnknown, type, index));
            }
        }
    }
}
