using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal static class PackLinkTargets
{
    public static readonly IReadOnlyDictionary<string, IReadOnlySet<string>> Empty = new Dictionary<string, IReadOnlySet<string>>();

    public static bool Contains(IReadOnlyDictionary<string, IReadOnlySet<string>> targets, string type, string index) =>
        targets.TryGetValue(type, out var indexes) && indexes.Contains(index);

    public static IReadOnlyDictionary<string, IReadOnlySet<string>> Of(ContentPackRows rows) => Build(
        rows.Spells.Select(x => x.Index),
        rows.Items.Select(x => x.Index),
        rows.Options.Select(x => (x.Index, x.SetId)),
        rows.Features.Select(x => x.Index),
        rows.Conditions.Select(x => x.Index),
        rows.Creatures.Select(x => x.Index),
        rows.Classes.Select(x => x.Index),
        rows.Races.Select(x => x.Index),
        rows.Backgrounds.Select(x => x.Index),
        rows.Rules.Select(x => x.Index));

    public static IReadOnlyDictionary<string, IReadOnlySet<string>> Of(IEnumerable<ContentPackRows> packs) =>
        packs.Select(Of)
            .SelectMany(p => p)
            .GroupBy(p => p.Key, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => (IReadOnlySet<string>)g.SelectMany(p => p.Value).ToHashSet(StringComparer.Ordinal), StringComparer.Ordinal);

    public static async Task<IReadOnlyDictionary<string, IReadOnlySet<string>>> LoadAsync(
        AppDbContext db, List<string> reach, string ownId, CancellationToken cancellationToken)
    {
        async Task<List<string>> Indexes<T>(Func<IQueryable<T>, IQueryable<string>> select)
            where T : class =>
            await select(db.Set<T>().AsNoTracking()
                    .Where(x => reach.Contains(EF.Property<string>(x, "Source")) && EF.Property<string>(x, "Source") != ownId))
                .ToListAsync(cancellationToken);

        var options = await db.Set<OptionDefinition>().AsNoTracking()
            .Where(x => reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => new { x.Index, x.SetId })
            .ToListAsync(cancellationToken);
        var items = await db.ItemTemplates.AsNoTracking()
            .Where(x => x.CampaignId == null && x.Index != null && reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => x.Index!)
            .ToListAsync(cancellationToken);
        return Build(
            await Indexes<SpellDefinition>(q => q.Select(x => x.Index)),
            items,
            options.Select(x => (x.Index, x.SetId)),
            await Indexes<FeatureDefinition>(q => q.Select(x => x.Index)),
            await Indexes<ConditionDefinition>(q => q.Select(x => x.Index)),
            await Indexes<CreatureDefinition>(q => q.Select(x => x.Index)),
            await Indexes<ClassDefinition>(q => q.Select(x => x.Index)),
            await Indexes<RaceDefinition>(q => q.Select(x => x.Index)),
            await Indexes<BackgroundDefinition>(q => q.Select(x => x.Index)),
            await Indexes<RuleDefinition>(q => q.Select(x => x.Index)));
    }

    private static Dictionary<string, IReadOnlySet<string>> Build(
        IEnumerable<string> spells,
        IEnumerable<string> items,
        IEnumerable<(string Index, string SetId)> options,
        IEnumerable<string> features,
        IEnumerable<string> conditions,
        IEnumerable<string> creatures,
        IEnumerable<string> classes,
        IEnumerable<string> races,
        IEnumerable<string> backgrounds,
        IEnumerable<string> rules)
    {
        static IReadOnlySet<string> Set(IEnumerable<string> indexes) => indexes.ToHashSet(StringComparer.Ordinal);
        var optionList = options.ToList();
        return new Dictionary<string, IReadOnlySet<string>>(StringComparer.Ordinal)
        {
            [CatalogLinks.Spell] = Set(spells),
            [CatalogLinks.Item] = Set(items),
            [CatalogLinks.Feat] = Set(optionList.Where(o => o.SetId == OptionSets.Feats).Select(o => o.Index)),
            [CatalogLinks.Option] = Set(optionList.Select(o => o.Index)),
            [CatalogLinks.Feature] = Set(features),
            [CatalogLinks.Condition] = Set(conditions),
            [CatalogLinks.Creature] = Set(creatures),
            [CatalogLinks.Class] = Set(classes),
            [CatalogLinks.Race] = Set(races),
            [CatalogLinks.Background] = Set(backgrounds),
            [CatalogLinks.Rule] = Set(rules),
        };
    }
}
