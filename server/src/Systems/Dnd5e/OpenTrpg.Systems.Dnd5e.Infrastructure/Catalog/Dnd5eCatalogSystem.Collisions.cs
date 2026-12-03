using Microsoft.EntityFrameworkCore;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class Dnd5eCatalogSystem
{
    private async Task CheckCollisionsAsync(ContentPackValidator validator, CancellationToken cancellationToken)
    {
        var id = validator.Id;

        async Task CheckAsync(string table, Func<List<string>, Task<List<(string Index, string Source)>>> query)
        {
            if (!validator.IndexPaths.TryGetValue(table, out var paths) || paths.Count == 0)
            {
                return;
            }

            foreach (var (index, source) in await query(paths.Keys.ToList()))
            {
                validator.AddError(paths[index], string.Format(Strings.PackIndexExistsElsewhere, index, source));
            }
        }

        static List<(string, string)> Pairs<T>(IEnumerable<T> rows, Func<T, (string, string)> map) => rows.Select(map).ToList();

        await CheckAsync("subclasses", async keys => Pairs(
            await db.Set<SubclassDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("subclassLevels", async keys => Pairs(
            await db.Set<SubclassLevel>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("features", async keys => Pairs(
            await db.Set<FeatureDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("spells", async keys => Pairs(
            await db.Set<SpellDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("races", async keys => Pairs(
            await db.Set<RaceDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("subraces", async keys => Pairs(
            await db.Set<SubraceDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("traits", async keys => Pairs(
            await db.Set<TraitDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("backgrounds", async keys => Pairs(
            await db.Set<BackgroundDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("items", async keys => Pairs(
            await db.ItemTemplates.AsNoTracking().Where(x => x.Source != id && x.Index != null && keys.Contains(x.Index)).Select(x => new { Index = x.Index!, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));

        await CheckAsync("optionSets", async keys => Pairs(
            await db.Set<OptionSetDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.SetId)).Select(x => new { x.SetId, x.Source }).ToListAsync(cancellationToken),
            x => (x.SetId, x.Source)));
        await CheckAsync("options", async keys => Pairs(
            await db.Set<OptionDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("levelChoiceRules", async keys => Pairs(
            await db.Set<LevelChoiceRule>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Id)).Select(x => new { x.Id, x.Source }).ToListAsync(cancellationToken),
            x => (x.Id, x.Source)));

        await CheckAsync("classes", async keys => Pairs(
            await db.Set<ClassDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("creatures", async keys => Pairs(
            await db.Set<CreatureDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("conditions", async keys => Pairs(
            await db.Set<ConditionDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("rules", async keys => Pairs(
            await db.Set<RuleDefinition>().AsNoTracking().Where(x => x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        foreach (var kind in ReferenceEntry.Kinds)
        {
            await CheckAsync($"reference.{kind}", async keys => Pairs(
                await db.Set<ReferenceEntry>().AsNoTracking().Where(x => x.Kind == kind && x.Source != id && keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
                x => (x.Index, x.Source)));
        }

        await CheckAsync("subclasses", async keys => Pairs(
            await db.Set<ClassDefinition>().AsNoTracking().Where(x => keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
        await CheckAsync("classes", async keys => Pairs(
            await db.Set<SubclassDefinition>().AsNoTracking().Where(x => keys.Contains(x.Index)).Select(x => new { x.Index, x.Source }).ToListAsync(cancellationToken),
            x => (x.Index, x.Source)));
    }
}
