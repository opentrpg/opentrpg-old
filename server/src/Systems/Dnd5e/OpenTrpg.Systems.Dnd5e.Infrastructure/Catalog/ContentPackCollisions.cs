using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal delegate Task<IReadOnlyList<(string Index, string Source)>> CatalogRowLookup(string table, List<string> keys);

internal static class ContentPackCollisions
{
    public static readonly IReadOnlyList<string> Tables =
    [
        "subclasses", "subclassLevels", "features", "spells", "races", "subraces", "traits", "backgrounds", "items",
        "optionSets", "options", "levelChoiceRules", "classes", "creatures", "conditions", "rules", "sounds",
        .. ReferenceEntry.Kinds.Select(kind => $"reference.{kind}"),
    ];

    public static async Task CheckAsync(ContentPackValidator validator, CatalogRowLookup lookup)
    {
        foreach (var table in Tables)
        {
            await CheckAsync(validator, table, table, lookup, otherPacksOnly: true);
        }

        await CheckAsync(validator, "subclasses", "classes", lookup, otherPacksOnly: false);
        await CheckAsync(validator, "classes", "subclasses", lookup, otherPacksOnly: false);
    }

    private static async Task CheckAsync(ContentPackValidator validator, string table, string against, CatalogRowLookup lookup, bool otherPacksOnly)
    {
        if (!validator.IndexPaths.TryGetValue(table, out var paths) || paths.Count == 0)
        {
            return;
        }

        foreach (var (index, source) in await lookup(against, paths.Keys.ToList()))
        {
            if (!otherPacksOnly || source != validator.Id)
            {
                validator.AddError(paths[index], string.Format(Strings.PackIndexExistsElsewhere, index, source));
            }
        }
    }
}
