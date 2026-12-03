namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record ContentUse(string Type, string Index, string Name, bool Present, int Level = 0, string? ClassIndex = null);

public static partial class ChoiceValidity
{
    public const string ContentKind = "content";

    public static IReadOnlyList<InvalidChoice> ContentNotices(IReadOnlyList<ContentSnapshot> snapshots, IEnumerable<ContentUse> uses)
    {
        ArgumentNullException.ThrowIfNull(snapshots);
        ArgumentNullException.ThrowIfNull(uses);
        return
        [
            .. uses
                .Where(u => !ContentSnapshot.PickTypes.Contains(u.Type) && snapshots.Any(s => s.Matches(u.Type, u.Index)))
                .DistinctBy(u => (u.Type, u.Index))
                .Select(u => u.Present
                    ? Content(u, InvalidChoiceCodes.ContentUpdatedReason, InvalidChoiceCodes.ContentChanged)
                    : Content(u, InvalidChoiceCodes.ContentRemovedReason, InvalidChoiceCodes.ContentRemoved)),
        ];
    }

    public static bool IsRemoved(IReadOnlyList<InvalidChoice> notices, string type, string? index) =>
        index is not null && notices.Any(n => n.Kind == ContentKind && n.Code == InvalidChoiceCodes.ContentRemoved && n.SetId == type && n.Item.Index == index);

    private static InvalidChoice Content(ContentUse use, string reason, string code) =>
        new(use.ClassIndex, use.Index, use.Level, ContentKind, use.Type, new ChoiceItem(use.Index, use.Name), reason, code);
}
