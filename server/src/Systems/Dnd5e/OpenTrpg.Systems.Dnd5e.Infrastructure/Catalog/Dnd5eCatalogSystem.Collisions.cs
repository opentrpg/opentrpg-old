using Microsoft.EntityFrameworkCore;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class Dnd5eCatalogSystem
{
    private Task CheckCollisionsAsync(ContentPackValidator validator, CancellationToken cancellationToken) =>
        ContentPackCollisions.CheckAsync(validator, async (table, keys) =>
        {
            IQueryable<IndexSource> query = table switch
            {
                "subclasses" => db.Set<SubclassDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "subclassLevels" => db.Set<SubclassLevel>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "features" => db.Set<FeatureDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "spells" => db.Set<SpellDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "races" => db.Set<RaceDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "subraces" => db.Set<SubraceDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "traits" => db.Set<TraitDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "backgrounds" => db.Set<BackgroundDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "items" => db.ItemTemplates.Where(x => x.Index != null).Select(x => new IndexSource { Index = x.Index!, Source = x.Source }),
                "optionSets" => db.Set<OptionSetDefinition>().Select(x => new IndexSource { Index = x.SetId, Source = x.Source }),
                "options" => db.Set<OptionDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "levelChoiceRules" => db.Set<LevelChoiceRule>().Select(x => new IndexSource { Index = x.Id, Source = x.Source }),
                "classes" => db.Set<ClassDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "creatures" => db.Set<CreatureDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "conditions" => db.Set<ConditionDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "rules" => db.Set<RuleDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                "sounds" => db.Set<SoundDefinition>().Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                _ when table.StartsWith(ReferencePrefix, StringComparison.Ordinal) => db.Set<ReferenceEntry>()
                    .Where(x => x.Kind == table.Substring(ReferencePrefix.Length))
                    .Select(x => new IndexSource { Index = x.Index, Source = x.Source }),
                _ => Enumerable.Empty<IndexSource>().AsQueryable(),
            };
            var filtered = query.Where(x => keys.Contains(x.Index));
            var rows = filtered is IAsyncEnumerable<IndexSource> ? await filtered.ToListAsync(cancellationToken) : filtered.ToList();
            return rows.Select(x => (x.Index, x.Source)).ToList();
        });

    private const string ReferencePrefix = "reference.";

    private sealed class IndexSource
    {
        public required string Index { get; init; }

        public required string Source { get; init; }
    }
}
