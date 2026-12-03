using System.Text;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public static class ToolProficiencies
{
    public static async Task<IReadOnlyList<string>> ResolveAsync(ICatalogRepository catalog, IReadOnlyList<string> proficiencyNames, CancellationToken cancellationToken)
    {
        var candidates = proficiencyNames
            .Select(name => (Name: name, Indexes: new[] { name.Trim(), IndexOf(name) }.Distinct(StringComparer.Ordinal).ToList()))
            .ToList();
        var known = (await catalog.ListCatalogItemsByIndexAsync(candidates.SelectMany(c => c.Indexes).Distinct(StringComparer.Ordinal).ToList(), cancellationToken))
            .Select(i => i.Index!)
            .ToHashSet(StringComparer.Ordinal);
        return candidates
            .Select(c => c.Indexes.FirstOrDefault(known.Contains))
            .OfType<string>()
            .Distinct(StringComparer.Ordinal)
            .ToList();
    }

    public static string IndexOf(string name)
    {
        var result = new StringBuilder(name.Length);
        foreach (var c in name.Trim().ToLowerInvariant())
        {
            if (char.IsLetterOrDigit(c))
            {
                result.Append(c);
            }
            else if (c is '\'' or '\u2019')
            {
                continue;
            }
            else if (result.Length > 0 && result[^1] != '-')
            {
                result.Append('-');
            }
        }

        return result.ToString().TrimEnd('-');
    }
}
