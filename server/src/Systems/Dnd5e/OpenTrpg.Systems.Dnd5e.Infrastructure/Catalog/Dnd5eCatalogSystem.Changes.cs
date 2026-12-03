using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using ElementMap = System.Collections.Generic.Dictionary<string, System.Collections.Generic.Dictionary<string, OpenTrpg.Core.Domain.Catalog.ContentPackElement>>;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed record PackChanges(PackChangePlan Plan, ElementMap Previous, ElementMap Current);

internal sealed partial class Dnd5eCatalogSystem
{
    private async Task<PackChanges> ChangesAsync(ContentPackValidator validator, CancellationToken cancellationToken)
    {
        var installed = await db.ContentPacks.AsNoTracking()
            .Where(p => p.Id == validator.Id && !p.IsBase)
            .Select(p => new { p.Version, p.ElementsJson })
            .FirstOrDefaultAsync(cancellationToken);
        var previous = ContentPackElements.Parse(installed?.ElementsJson);
        var current = validator.Elements;
        var renames = validator.Renames.Where(r => ContentPackElements.Find(previous, r.Type, r.From) is not null).ToList();
        var diff = PackDiff.Compute(previous, current, renames);
        var affected = installed is null ? [] : await PackUsages.FindAsync(db, validator.Id, diff.Changes, cancellationToken);
        var plan = new PackChangePlan(validator.Id, validator.Version, installed?.Version)
        {
            Name = validator.Name,
            Added = diff.Added,
            Changed = diff.Changed,
            Removed = diff.Removed,
            Renamed = renames,
            Affected = affected,
        };
        return new PackChanges(plan, previous, current);
    }

    private async Task ApplyChangesAsync(string packId, PackChanges changes, DateTimeOffset now, CancellationToken cancellationToken)
    {
        await PackRenames.ApplyAsync(db, packId, changes.Plan.Renamed, cancellationToken);
        var added = changes.Plan.Affected.ToDictionary(a => a.Id, a => Snapshots(a, changes, now).ToList());
        await PackSnapshots.WriteAsync(db, added, changes.Current, cancellationToken);
    }

    private static IEnumerable<ContentSnapshot> Snapshots(PackAffectedCharacter character, PackChanges changes, DateTimeOffset now)
    {
        foreach (var use in character.Uses.Where(u => ContentSnapshot.Types.Contains(u.Type)))
        {
            if (ContentPackElements.Find(changes.Previous, use.Type, use.Index) is not { } before)
            {
                continue;
            }

            if (use.Change != PackContentChanges.Renamed)
            {
                yield return new ContentSnapshot(use.Type, use.Index, before.Hash, now);
            }
            else if (changes.Plan.Renamed.FirstOrDefault(r => r.Type == use.Type && r.From == use.Index) is { } rename
                && ContentPackElements.Find(changes.Current, use.Type, rename.To)?.Hash != before.Hash)
            {
                yield return new ContentSnapshot(use.Type, rename.To, before.Hash, now);
            }
        }
    }
}
