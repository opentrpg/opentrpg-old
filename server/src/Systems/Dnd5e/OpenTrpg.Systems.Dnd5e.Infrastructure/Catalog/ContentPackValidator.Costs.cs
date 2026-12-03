using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly List<(string Path, string SetId, string Resource)> _costReferences = [];
    private readonly List<(string Path, string ClassIndex, string? SubclassIndex, int Level, string Key, string After)> _afterReferences = [];

    private string? Cost(string path, PackOptionCostJson? cost, string setId)
    {
        if (cost is null)
        {
            return null;
        }

        var resource = Reference($"{path}.resource", cost.Resource);
        if (resource is null && string.IsNullOrWhiteSpace(cost.Resource))
        {
            AddError($"{path}.resource", Strings.PackRequiredField);
        }

        var amount = RequiredInt($"{path}.amount", cost.Amount, OptionCost.MinAmount, OptionCost.MaxAmount);
        if (resource is null || amount is null)
        {
            return null;
        }

        _costReferences.Add(($"{path}.resource", setId, resource));
        return LevelChoiceJson.Serialize(new { resource, amount });
    }

    private void CheckCostReferences(ContentPackRows rows)
    {
        if (_costReferences.Count == 0)
        {
            return;
        }

        var setClasses = rows.LevelChoiceRules
            .Where(r => r.SetId is not null)
            .Select(r => (SetId: r.SetId!, r.ClassIndex))
            .Concat((_context.SetClasses ?? []).Where(x => IsOtherSource(x.Source)).Select(x => (x.SetId, x.ClassIndex)))
            .ToLookup(x => x.SetId, x => x.ClassIndex, StringComparer.Ordinal);
        var subclassClasses = rows.Subclasses.ToDictionary(s => s.Index, s => s.ClassIndex, StringComparer.Ordinal);
        var optionResources = rows.Options
            .Where(o => o.Resource is not null)
            .Select(o => (Key: o.Resource!.Key, o.SetId))
            .ToList();
        var featureResources = rows.Features
            .Where(f => f.Resource is not null)
            .Select(f => (Key: f.Resource!.Key, ClassIndex: f.SubclassIndex is { } subclass ? subclassClasses.GetValueOrDefault(subclass, f.ClassIndex) : f.ClassIndex))
            .ToList();
        var catalogResources = (_context.ResourceKeys ?? []).Where(r => IsOtherSource(r.Source)).Select(r => r.Key).ToHashSet(StringComparer.Ordinal);

        foreach (var (path, setId, key) in _costReferences)
        {
            var classes = setId == OptionSets.Feats ? [] : setClasses[setId].Distinct(StringComparer.Ordinal).ToList();
            var catalogOwners = _context.ResourceOwners
                .Where(r => r.Key == key && IsOtherSource(r.Source))
                .Select(r => r.ClassIndex)
                .Distinct(StringComparer.Ordinal)
                .ToList();
            var forClass = classes.Count == 0 ? "" : string.Format(Strings.PackChoiceSetClassesSuffix, setId, string.Join(", ", classes));
            if (catalogOwners.Count > 0)
            {
                if (classes.Count > 0 && !classes.Intersect(catalogOwners, StringComparer.Ordinal).Any())
                {
                    AddError(path, string.Format(Strings.PackResourceOwnedByOtherClass, key, string.Join(", ", catalogOwners), forClass));
                }

                continue;
            }

            if (optionResources.Any(r => r.Key == key))
            {
                continue;
            }

            var owners = featureResources.Where(r => r.Key == key).Select(r => r.ClassIndex).Distinct(StringComparer.Ordinal).ToList();
            if (owners.Count > 0)
            {
                if (classes.Count > 0 && !classes.Intersect(owners, StringComparer.Ordinal).Any())
                {
                    AddError(path, string.Format(Strings.PackResourceOwnedByFeature, key, string.Join(", ", owners), forClass));
                }

                continue;
            }

            if (!catalogResources.Contains(key))
            {
                AddError(path, string.Format(Strings.PackResourceUnknown, key, string.Join(", ", catalogResources.Order(StringComparer.Ordinal))));
            }
        }
    }

    private void CheckAfterReferences(ContentPackRows rows)
    {
        if (_afterReferences.Count == 0)
        {
            return;
        }

        var catalogKeys = (_context.LevelChoiceKeys ?? [])
            .Where(k => IsOtherSource(k.Source))
            .Select(k => (k.ClassIndex, k.Level, k.Key))
            .ToHashSet();
        foreach (var (path, classIndex, subclassIndex, level, key, after) in _afterReferences)
        {
            if (after == key)
            {
                AddError(path, Strings.PackChoiceAfterSelf);
                continue;
            }

            var inPack = rows.LevelChoiceRules.Any(r =>
                r.ClassIndex == classIndex && r.Level == level && r.Key == after && (r.SubclassIndex is null || r.SubclassIndex == subclassIndex));
            if (!inPack && !catalogKeys.Contains((classIndex, level, after)))
            {
                AddError(path, string.Format(Strings.PackChoiceAfterMissing, after, classIndex, level));
                continue;
            }

            var seen = new HashSet<string>(StringComparer.Ordinal) { key };
            var current = after;
            var currentSubclass = subclassIndex;
            while (current is not null)
            {
                if (!seen.Add(current))
                {
                    if (current == key)
                    {
                        AddError(path, string.Format(Strings.PackChoiceOrderCycle, level, key, after, key));
                    }

                    break;
                }

                var next = rows.LevelChoiceRules.FirstOrDefault(r =>
                    r.ClassIndex == classIndex && r.Level == level && r.Key == current && (r.SubclassIndex == currentSubclass || r.SubclassIndex is null));
                current = next?.After;
                currentSubclass = next?.SubclassIndex ?? currentSubclass;
            }
        }
    }
}
