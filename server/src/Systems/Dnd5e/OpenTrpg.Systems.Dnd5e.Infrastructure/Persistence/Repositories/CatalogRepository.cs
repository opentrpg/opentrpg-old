using OpenTrpg.Core.Application.ContentPacks;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Repositories;

internal sealed partial class CatalogRepository(AppDbContext db, CatalogScopeContext scope) : ICatalogRepository
{
    private IQueryable<T> Scoped<T>(IQueryable<T> query)
        where T : class
    {
        if (scope.Current is not { } current)
        {
            return query;
        }

        var sources = current.Sources.ToList();
        return query.Where(x => sources.Contains(EF.Property<string>(x, "Source")));
    }

    private bool InScope(string source) => scope.Allows(source);

    private async Task<List<SpellDefinition>> WithPackSpellListsAsync(List<SpellDefinition> spells, CancellationToken cancellationToken)
    {
        var lists = (await db.Set<ClassDefinition>().AsNoTracking()
                .Where(x => x.SpellListJson != null)
                .Select(x => new { x.Index, x.SpellListJson })
                .ToListAsync(cancellationToken))
            .Select(x => (x.Index, List: ClassSpellList.Parse(x.SpellListJson)))
            .Where(x => x.List is not null)
            .ToList();
        if (lists.Count == 0)
        {
            return spells;
        }

        return spells
            .Select(spell =>
            {
                var extra = lists
                    .Where(l => !spell.ClassIndexes.Contains(l.Index, StringComparer.Ordinal) && l.List!.Contains(spell.Index, spell.ClassIndexes))
                    .Select(l => l.Index)
                    .ToList();
                return extra.Count == 0 ? spell : spell.WithClassIndexes([.. spell.ClassIndexes, .. extra]);
            })
            .ToList();
    }

    private async Task<List<SpellDefinition>> WithTagsAsync(List<SpellDefinition> spells, CancellationToken cancellationToken)
    {
        if (spells.Count == 0)
        {
            return spells;
        }

        var tags = (await Scoped(db.Set<SpellTag>().AsNoTracking()).Select(x => new { x.SpellIndex, x.Tag }).ToListAsync(cancellationToken))
            .ToLookup(x => x.SpellIndex, x => x.Tag, StringComparer.Ordinal);
        return tags.Count == 0
            ? spells
            : spells.Select(s => tags[s.Index].Distinct(StringComparer.Ordinal).Order(StringComparer.Ordinal).ToList() is { Count: > 0 } list ? s.WithTags(list) : s).ToList();
    }

    public async Task<IReadOnlyList<ClassDefinition>> ListClassesAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<ClassDefinition>().AsNoTracking()).OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public Task<ClassDefinition?> GetClassAsync(string index, CancellationToken cancellationToken = default) =>
        db.Set<ClassDefinition>().AsNoTracking().FirstOrDefaultAsync(x => x.Index == index, cancellationToken);

    public async Task<IReadOnlyList<ClassLevel>> ListClassLevelsAsync(string classIndex, CancellationToken cancellationToken = default) =>
        await db.Set<ClassLevel>().AsNoTracking().Where(x => x.ClassIndex == classIndex).OrderBy(x => x.Level).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<SubclassDefinition>> ListSubclassesAsync(string classIndex, CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<SubclassDefinition>().AsNoTracking()).Where(x => x.ClassIndex == classIndex).OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<SubclassLevel>> ListSubclassLevelsAsync(IReadOnlyCollection<string> subclassIndexes, CancellationToken cancellationToken = default) =>
        subclassIndexes.Count == 0
            ? []
            : await db.Set<SubclassLevel>().AsNoTracking()
                .Where(x => subclassIndexes.Contains(x.SubclassIndex))
                .OrderBy(x => x.SubclassIndex)
                .ThenBy(x => x.Level)
                .ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<FeatureDefinition>> ListFeaturesByClassAsync(string classIndex, CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<FeatureDefinition>().AsNoTracking()).Where(x => x.ClassIndex == classIndex).ToListAsync(cancellationToken);

    public Task<FeatureDefinition?> GetFeatureAsync(string index, CancellationToken cancellationToken = default) =>
        db.Set<FeatureDefinition>().AsNoTracking().FirstOrDefaultAsync(x => x.Index == index, cancellationToken);

    public async Task<IReadOnlyList<RaceDefinition>> ListRacesAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<RaceDefinition>().AsNoTracking()).OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public Task<RaceDefinition?> GetRaceAsync(string index, CancellationToken cancellationToken = default) =>
        db.Set<RaceDefinition>().AsNoTracking().FirstOrDefaultAsync(x => x.Index == index, cancellationToken);

    public async Task<IReadOnlyList<SubraceDefinition>> ListSubracesAsync(string raceIndex, CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<SubraceDefinition>().AsNoTracking()).Where(x => x.RaceIndex == raceIndex).OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<SubraceDefinition>> ListAllSubracesAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<SubraceDefinition>().AsNoTracking()).OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<RaceExtensionDefinition>> ListRaceExtensionsAsync(IReadOnlyCollection<string> raceIndexes, CancellationToken cancellationToken = default) =>
        raceIndexes.Count == 0
            ? []
            : await db.Set<RaceExtensionDefinition>().AsNoTracking().Where(x => raceIndexes.Contains(x.RaceIndex)).OrderBy(x => x.Source).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<TraitDefinition>> ListTraitsAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default) =>
        indexes.Count == 0
            ? []
            : await db.Set<TraitDefinition>().AsNoTracking().Where(x => indexes.Contains(x.Index)).ToListAsync(cancellationToken);

    public async Task<(IReadOnlyList<SpellDefinition> Items, int Total)> SearchSpellsAsync(SpellFilter filter, int skip, int take, CancellationToken cancellationToken = default)
    {
        var query = Scoped(db.Set<SpellDefinition>().AsNoTracking());
        if (filter.Search is { } search)
        {
            query = query.Where(x => x.Name.ToLower().Contains(search));
        }

        if (filter.Level is { } level)
        {
            query = query.Where(x => x.Level == level);
        }

        if (filter.School is { } school)
        {
            query = query.Where(x => x.School.ToLower() == school);
        }

        if (filter.Ritual is { } ritual)
        {
            query = ritual
                ? query.Where(x => x.Ritual || x.CastingTime.ToLower().Contains("ritual"))
                : query.Where(x => !x.Ritual && !x.CastingTime.ToLower().Contains("ritual"));
        }

        if (filter.Concentration is { } concentration)
        {
            query = concentration
                ? query.Where(x => x.Concentration || x.Duration.ToLower().StartsWith("concentration"))
                : query.Where(x => !x.Concentration && !x.Duration.ToLower().StartsWith("concentration"));
        }

        var ordered = query.OrderBy(x => x.Level).ThenBy(x => x.Name).ThenBy(x => x.Index);

        if (filter.ClassIndex is null && filter.Tag is null)
        {
            var total = await query.CountAsync(cancellationToken);
            var items = await ordered.Skip(skip).Take(take).ToListAsync(cancellationToken);
            return (await WithTagsAsync(items, cancellationToken), total);
        }

        var matching = (await WithTagsAsync(await WithPackSpellListsAsync(await ordered.ToListAsync(cancellationToken), cancellationToken), cancellationToken))
            .Where(x => filter.ClassIndex is not { } classIndex || x.ClassIndexes.Contains(classIndex, StringComparer.Ordinal))
            .Where(x => filter.Tag is not { } tag || x.Tags.Contains(tag, StringComparer.Ordinal))
            .ToList();
        return (matching.Skip(skip).Take(take).ToList(), matching.Count);
    }

    public async Task<SpellDefinition?> GetSpellAsync(string index, CancellationToken cancellationToken = default) =>
        await db.Set<SpellDefinition>().AsNoTracking().FirstOrDefaultAsync(x => x.Index == index, cancellationToken) is { } spell
            ? (await WithTagsAsync([spell], cancellationToken))[0]
            : null;
}
