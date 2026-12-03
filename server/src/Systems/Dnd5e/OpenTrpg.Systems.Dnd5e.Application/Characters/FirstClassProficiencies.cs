using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static class FirstClassProficiencies
{
    public static async Task SyncAsync(ICatalogRepository catalog, Dnd5eCharacter character, string? previousClass, CancellationToken cancellationToken)
    {
        var first = character.OrderedClasses.FirstOrDefault()?.ClassIndex;
        if (previousClass is not null && previousClass != first)
        {
            foreach (var (type, key) in await OfAsync(catalog, previousClass, cancellationToken))
            {
                character.RemoveReplacedProficiency(type, key, ProficiencySource.Class);
            }
        }

        if (first is null)
        {
            return;
        }

        foreach (var (type, key) in await OfAsync(catalog, first, cancellationToken))
        {
            character.AddProficiency(type, key, ProficiencySource.Class);
        }
    }

    public static async Task<IReadOnlyList<(ProficiencyType Type, string Key)>> OfAsync(ICatalogRepository catalog, string classIndex, CancellationToken cancellationToken)
    {
        if (await catalog.GetClassAsync(classIndex, cancellationToken) is not { } definition)
        {
            return [];
        }

        var candidates = definition.ProficiencyNames.Select(n => (Name: n, Indexes: Candidates(n))).ToList();
        var items = (await catalog.ListCatalogItemsByIndexAsync(candidates.SelectMany(c => c.Indexes).Distinct(StringComparer.Ordinal).ToList(), cancellationToken))
            .Where(i => i.Index is not null)
            .GroupBy(i => i.Index!, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => g.First(), StringComparer.Ordinal);
        var result = new List<(ProficiencyType Type, string Key)>();
        foreach (var (name, indexes) in candidates)
        {
            var index = ToolProficiencies.IndexOf(name);
            if (ProficiencyKeys.NormalizeArmor(index) is { } armor)
            {
                result.Add((ProficiencyType.Armor, armor));
            }
            else if (ProficiencyKeys.Weapons.Contains(ProficiencyKeys.NormalizeWeapon(index)))
            {
                result.Add((ProficiencyType.Weapon, ProficiencyKeys.NormalizeWeapon(index)));
            }
            else if (indexes.Select(items.GetValueOrDefault).OfType<ItemTemplate>().FirstOrDefault() is { } item)
            {
                result.Add((item.Category == ItemCategory.Weapon.Key() ? ProficiencyType.Weapon : ProficiencyType.Tool, item.Index!));
            }
        }

        return result.Distinct().ToList();
    }

    private static List<string> Candidates(string name)
    {
        var index = ToolProficiencies.IndexOf(name);
        var segments = index.Split('-').Select(Singular).ToList();
        var candidates = new List<string> { name.Trim(), index, string.Join('-', segments) };
        if (segments.Count == 2)
        {
            candidates.Add($"{segments[1]}-{segments[0]}");
        }

        return candidates.Where(c => c.Length > 0).Distinct(StringComparer.Ordinal).ToList();
    }

    private static string Singular(string word) => word.Length > 3 && word.EndsWith('s') ? word[..^1] : word;
}
