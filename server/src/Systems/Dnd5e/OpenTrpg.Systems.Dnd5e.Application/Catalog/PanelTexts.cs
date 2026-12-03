using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public static class PanelTexts
{
    public static IReadOnlyList<PanelRow> Resolve(IReadOnlyList<PanelRow> rows, ContentTexts texts, string? source) =>
        [.. rows.Select(r => Row(r, texts, source))];

    public static IReadOnlyList<PanelRow> Merged(ClassDefinition? owner, SubclassDefinition? subclass, ContentTexts texts) =>
        PanelRow.Merge(Resolve(owner?.Panel ?? [], texts, owner?.Source), Resolve(subclass?.Panel ?? [], texts, subclass?.Source));

    private static PanelRow Row(PanelRow row, ContentTexts texts, string? source)
    {
        var t = texts.For(source, row.Localized);
        return row with
        {
            Label = row.Label is null ? null : t.Text("label", row.Label),
            Text = row.Text is null ? null : t.Text("text", row.Text),
            Labels = row.Labels is null ? null : t.Map("labels", row.Labels),
            Effects = row.Effects?.Select(e => e with
            {
                Label = e.Label is null ? null : texts.For(source, e.Localized).Text("label", e.Label),
                Localized = null,
            }).ToList(),
            Localized = null,
        };
    }
}
