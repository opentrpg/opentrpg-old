using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using ElementMap = System.Collections.Generic.Dictionary<string, System.Collections.Generic.Dictionary<string, OpenTrpg.Core.Domain.Catalog.ContentPackElement>>;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed record PackDiff(
    IReadOnlyList<PackElementRef> Added,
    IReadOnlyList<PackElementRef> Changed,
    IReadOnlyList<PackElementRef> Removed,
    IReadOnlyDictionary<(string Type, string Index), PackContentUse> Changes)
{
    public static PackDiff Compute(ElementMap previous, ElementMap current, IReadOnlyList<PackRenameRef> renames)
    {
        var renamedFrom = renames.Select(r => (r.Type, r.From)).ToHashSet();
        var renamedTo = renames.Select(r => (r.Type, r.To)).ToHashSet();
        var added = Elements(current)
            .Where(e => ContentPackElements.Find(previous, e.Type, e.Index) is null && !renamedTo.Contains((e.Type, e.Index)))
            .Select(e => e.Ref)
            .ToList();
        var changed = Elements(current)
            .Where(e => ContentPackElements.Find(previous, e.Type, e.Index) is { } before && before.Hash != e.Element.Hash)
            .Select(e => e.Ref)
            .ToList();
        var removed = Elements(previous)
            .Where(e => ContentPackElements.Find(current, e.Type, e.Index) is null && !renamedFrom.Contains((e.Type, e.Index)))
            .Select(e => e.Ref)
            .ToList();

        var changes = new Dictionary<(string Type, string Index), PackContentUse>();
        foreach (var element in removed)
        {
            changes[(element.Type, element.Index)] = new(element.Type, element.Index, PackContentChanges.Removed, element.Name);
        }

        foreach (var element in changed)
        {
            changes[(element.Type, element.Index)] = new(element.Type, element.Index, PackContentChanges.Changed, element.Name);
        }

        foreach (var rename in renames)
        {
            var name = ContentPackElements.Find(previous, rename.Type, rename.From)?.LocalName ?? rename.From;
            changes[(rename.Type, rename.From)] = new(rename.Type, rename.From, PackContentChanges.Renamed, name);
        }

        return new PackDiff(added, changed, removed, changes);
    }

    private static IEnumerable<(string Type, string Index, ContentPackElement Element, PackElementRef Ref)> Elements(ElementMap map) =>
        map.OrderBy(t => t.Key, StringComparer.Ordinal)
            .SelectMany(t => t.Value
                .OrderBy(e => e.Key, StringComparer.Ordinal)
                .Select(e => (t.Key, e.Key, e.Value, new PackElementRef(t.Key, e.Key, e.Value.LocalName))));
}
