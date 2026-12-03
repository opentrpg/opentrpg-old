using System.Collections;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal static class StandaloneTranslationTargets
{
    public static TranslationTargets Build(IReadOnlyList<LoadedPack> packs, PackJson pack)
    {
        var sources = TranslationTargets.Sources(pack).ToHashSet(StringComparer.Ordinal);
        var elements = new Dictionary<(string Type, string Index), TranslationTarget>();
        foreach (var loaded in packs.Where(p => sources.Contains(p.Id)))
        {
            foreach (var (type, indexes) in TranslationTargets.Requested(pack))
            {
                foreach (var (index, entity) in Rows(loaded.Rows, type).Where(r => indexes.Contains(r.Index)))
                {
                    elements.TryAdd((type.Name, index), new TranslationTarget(entity, loaded.Id));
                }
            }
        }

        return new TranslationTargets(packs.ToDictionary(p => p.Id, p => p.Language, StringComparer.Ordinal), elements);
    }

    private static IEnumerable<(string Index, object Entity)> Rows(ContentPackRows rows, TranslationType type)
    {
        if (type.Name == "items")
        {
            return rows.Items.Select(i => (i.Index, (object)i.Data));
        }

        var list = typeof(ContentPackRows).GetProperties()
            .FirstOrDefault(p => p.PropertyType.IsGenericType && p.PropertyType.GetGenericArguments()[0] == type.Entity)?
            .GetValue(rows) as IEnumerable;
        return (list?.Cast<object>() ?? [])
            .Select(e => (Index: type.Entity.GetProperty(type.Key)?.GetValue(e) as string ?? string.Empty, Entity: e));
    }
}
