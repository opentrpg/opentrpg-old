using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly List<(string Path, string Resource, bool NeedsDice)> _panelResourceReferences = [];

    private void PanelResourceReference(string rowPath, PanelRow row)
    {
        if (row.Resource is { } resource)
        {
            _panelResourceReferences.Add(($"{rowPath}.resource", resource, row.Kind == PanelKinds.Die));
        }
    }

    private void CheckPanelResourceReferences(ContentPackRows rows)
    {
        if (_panelResourceReferences.Count == 0)
        {
            return;
        }

        var packResources = rows.Options.Select(o => o.Resource)
            .Concat(rows.Features.Select(f => f.Resource))
            .Concat(rows.Traits.Select(t => t.Resource))
            .Concat(rows.Classes.SelectMany(c => c.Resources))
            .OfType<OptionResource>()
            .ToLookup(r => r.Key, StringComparer.Ordinal);
        var known = packResources.Select(g => g.Key)
            .Concat((_context.ResourceKeys ?? []).Where(r => IsOtherSource(r.Source)).Select(r => r.Key))
            .ToHashSet(StringComparer.Ordinal);
        foreach (var (path, key, needsDice) in _panelResourceReferences)
        {
            if (!known.Contains(key))
            {
                AddError(path, string.Format(Strings.PackResourceUnknown, key, string.Join(", ", known.Order(StringComparer.Ordinal))));
            }
            else if (needsDice && packResources.Contains(key) && !packResources[key].Any(r => r.Dice is not null || r.DiceByLevel is not null || r.RollOnRest is not null))
            {
                AddError(path, string.Format(Strings.PackPanelDieWithoutDice, key));
            }
        }
    }
}
