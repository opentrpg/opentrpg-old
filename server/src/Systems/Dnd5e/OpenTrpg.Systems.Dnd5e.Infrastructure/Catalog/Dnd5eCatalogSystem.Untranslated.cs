using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class Dnd5eCatalogSystem
{
    private const string FeatureType = "features";

    private const string ReferenceType = "reference";

    private const string OptionSetType = "optionSets";

    private async Task<PackChangePlan> WithUntranslatedAsync(PackChangePlan plan, ContentPackValidator validator, ContentPackRows rows, CancellationToken cancellationToken)
    {
        var removed = plan.Removed.Select(r => (r.Type, r.Index)).ToHashSet();
        var kept = rows.Features.Select(f => (FeatureType, f.Index))
            .Concat(rows.ReferenceEntries.Select(r => (ReferenceType, r.Index)))
            .Concat(rows.OptionSets.Select(o => (OptionSetType, o.SetId)))
            .ToHashSet();
        var untracked = new HashSet<string>(StringComparer.Ordinal) { FeatureType, ReferenceType, OptionSetType };
        var targeting = await translationStore.ListTargetingAsync(validator.Id, cancellationToken);
        var lost = targeting
            .Where(t => removed.Contains((t.ElementType, t.ElementIndex))
                || (untracked.Contains(t.ElementType) && !kept.Contains((t.ElementType, t.ElementIndex))))
            .Select(t => (t.ElementType, t.ElementIndex))
            .Distinct()
            .ToList();
        var names = await InstalledNamesAsync(validator.Id, lost, cancellationToken);
        var missing = lost
            .Select(t => new PackElementRef(t.ElementType, t.ElementIndex, names.GetValueOrDefault(t, t.ElementIndex)))
            .ToList();
        return plan with { Language = validator.Language, TranslationsWithoutTarget = missing };
    }

    private async Task<Dictionary<(string, string), string>> InstalledNamesAsync(string source, List<(string Type, string Index)> lost, CancellationToken cancellationToken)
    {
        var names = new Dictionary<(string, string), string>();
        var features = lost.Where(l => l.Type == FeatureType).Select(l => l.Index).ToList();
        var references = lost.Where(l => l.Type == ReferenceType).Select(l => l.Index).ToList();
        var sets = lost.Where(l => l.Type == OptionSetType).Select(l => l.Index).ToList();
        if (features.Count > 0)
        {
            foreach (var row in await db.Set<FeatureDefinition>().AsNoTracking().Where(x => x.Source == source && features.Contains(x.Index)).Select(x => new { x.Index, x.Name }).ToListAsync(cancellationToken))
            {
                names[(FeatureType, row.Index)] = row.Name;
            }
        }

        if (references.Count > 0)
        {
            foreach (var row in await db.Set<ReferenceEntry>().AsNoTracking().Where(x => x.Source == source && references.Contains(x.Index)).Select(x => new { x.Index, x.Name }).ToListAsync(cancellationToken))
            {
                names[(ReferenceType, row.Index)] = row.Name;
            }
        }

        if (sets.Count > 0)
        {
            foreach (var row in await db.Set<OptionSetDefinition>().AsNoTracking().Where(x => x.Source == source && sets.Contains(x.SetId)).Select(x => new { x.SetId, x.Name }).ToListAsync(cancellationToken))
            {
                names[(OptionSetType, row.SetId)] = row.Name;
            }
        }

        return names;
    }
}
