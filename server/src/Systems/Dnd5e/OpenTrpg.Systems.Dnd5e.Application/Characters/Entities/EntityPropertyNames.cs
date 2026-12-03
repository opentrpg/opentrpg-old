using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public static class EntityPropertyNames
{
    public static async Task<Func<string, string>> LoadAsync(ICatalogRepository catalog, ContentTexts texts, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(catalog);
        ArgumentNullException.ThrowIfNull(texts);
        var names = (await catalog.ListReferenceEntriesAsync(ReferenceEntry.WeaponProperties, cancellationToken))
            .GroupBy(e => e.Index, StringComparer.OrdinalIgnoreCase)
            .ToDictionary(g => g.Key, g => texts.For(g.First().Source, g.First().LocalizedJson).Text("name", g.First().Name), StringComparer.OrdinalIgnoreCase);
        return property => names.GetValueOrDefault(property, property);
    }
}
