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

    public void CheckText(string path, string text, TextKind kind)
    {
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
