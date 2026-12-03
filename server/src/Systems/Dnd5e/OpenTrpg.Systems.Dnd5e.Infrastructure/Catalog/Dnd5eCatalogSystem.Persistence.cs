using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class Dnd5eCatalogSystem
{
    private async Task WriteAsync(string id, ContentPackRows rows, bool isBase, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var raceIndexes = rows.Races.Select(r => r.Index).ToList();
        var classIndexes = rows.Classes.Select(c => c.Index).ToList();
        await DeleteDefinitionsAsync(id, raceIndexes, classIndexes, cancellationToken);
        if (isBase)
        {
            await db.Set<SkillDefinition>().ExecuteDeleteAsync(cancellationToken);
        }

        var existingRaces = (await db.Set<RaceDefinition>().AsNoTracking().Where(x => x.Source == id).Select(x => x.Index).ToListAsync(cancellationToken))
            .ToHashSet(StringComparer.Ordinal);
        var existingClasses = (await db.Set<ClassDefinition>().AsNoTracking().Where(x => x.Source == id).Select(x => x.Index).ToListAsync(cancellationToken))
            .ToHashSet(StringComparer.Ordinal);

        db.Set<ClassDefinition>().UpdateRange(rows.Classes.Where(c => existingClasses.Contains(c.Index)));
        db.Set<ClassDefinition>().AddRange(rows.Classes.Where(c => !existingClasses.Contains(c.Index)));
        await db.SaveChangesAsync(cancellationToken);
        db.ChangeTracker.Clear();
        db.Set<ClassLevel>().AddRange(rows.ClassLevels);
        foreach (var row in rows.Spells.Concat<object>(rows.Creatures).Concat(rows.Rules))
        {
            searchIndex.Prepare(row);
        }


        db.Set<SubclassDefinition>().AddRange(rows.Subclasses);
        db.Set<SubclassLevel>().AddRange(rows.SubclassLevels);
        db.Set<FeatureDefinition>().AddRange(rows.Features);
        db.Set<RaceDefinition>().UpdateRange(rows.Races.Where(r => existingRaces.Contains(r.Index)));
        db.Set<RaceDefinition>().AddRange(rows.Races.Where(r => !existingRaces.Contains(r.Index)));
        db.Set<SubraceDefinition>().AddRange(rows.Subraces);
        db.Set<RaceExtensionDefinition>().AddRange(rows.RaceExtensions);
        db.Set<TraitDefinition>().AddRange(rows.Traits);
        db.Set<SpellDefinition>().AddRange(rows.Spells);
        db.Set<BackgroundDefinition>().AddRange(rows.Backgrounds);
        db.Set<OptionSetDefinition>().AddRange(rows.OptionSets);
        db.Set<OptionDefinition>().AddRange(rows.Options);
        db.Set<LevelChoiceRule>().AddRange(rows.LevelChoiceRules);
        db.Set<TrinketEntry>().AddRange(rows.Trinkets);
        db.Set<RollTable>().AddRange(rows.RollTables);
        db.Set<CreatureDefinition>().AddRange(rows.Creatures);
        db.Set<ConditionDefinition>().AddRange(rows.Conditions);
        db.Set<RuleDefinition>().AddRange(rows.Rules);
        db.Set<Domain.Rules.OptionalRuleDefinition>().AddRange(rows.OptionalRules);
        db.Set<Domain.Rules.AbilityScoreMethodDefinition>().AddRange(rows.AbilityScoreMethods);
        db.Set<Domain.Rules.HitPointModeDefinition>().AddRange(rows.HitPointModes);
        db.Set<Domain.Rules.NpcNameTable>().AddRange(rows.NpcNames);
        db.Set<ReferenceEntry>().AddRange(rows.ReferenceEntries);
        db.Set<EquipmentCategory>().AddRange(rows.EquipmentCategories);
        db.Set<SpellTag>().AddRange(rows.SpellTags);
        db.Set<SkillDefinition>().AddRange(rows.Skills);
        db.Set<SoundDefinition>().AddRange(rows.Sounds);
        db.Set<EventSoundDefinition>().AddRange(rows.EventSounds);
        await db.SaveChangesAsync(cancellationToken);
        db.ChangeTracker.Clear();

        await CatalogItems.UpsertAsync(db, id, rows.Items, now, cancellationToken);
        await CatalogItems.DeleteUnusedAsync(db, id, rows.Items.Select(i => i.Index).ToList(), cancellationToken);
        if (isBase)
        {
            await CatalogItemOverrides.RefreshOriginalsAsync(db, id, cancellationToken);
        }
        else
        {
            await CatalogItemOverrides.ReplaceAsync(db, id, rows.ItemOverrides, now, cancellationToken);
        }
    }

    public async Task DeletePackAsync(string packId, CancellationToken cancellationToken = default)
    {
        await CatalogItemOverrides.DeleteAsync(db, packId, cancellationToken);
        await DeleteDefinitionsAsync(packId, [], [], cancellationToken);
        var kept = await CatalogItems.DeleteUnusedAsync(db, packId, [], cancellationToken);
        logger.LogInformation("Content pack {PackId}: {KeptItems} items kept because they are in use", packId, kept);
    }

    private async Task DeleteDefinitionsAsync(string id, IReadOnlyCollection<string> keptRaces, IReadOnlyCollection<string> keptClasses, CancellationToken cancellationToken)
    {
        await db.Set<EventSoundDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<SoundDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<CreatureDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<ConditionDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<RuleDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<Domain.Rules.OptionalRuleDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<Domain.Rules.AbilityScoreMethodDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<Domain.Rules.HitPointModeDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<Domain.Rules.NpcNameTable>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<ReferenceEntry>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<EquipmentCategory>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<SpellTag>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<TrinketEntry>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<RollTable>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<LevelChoiceRule>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<OptionDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<OptionSetDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<FeatureDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<SubclassLevel>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<SubclassDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<SubraceDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<RaceExtensionDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<RaceDefinition>().Where(x => x.Source == id && !keptRaces.Contains(x.Index)).ExecuteDeleteAsync(cancellationToken);
        await db.Set<TraitDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<SpellDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<BackgroundDefinition>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<ClassLevel>().Where(x => x.Source == id).ExecuteDeleteAsync(cancellationToken);
        await db.Set<ClassDefinition>().Where(x => x.Source == id && !keptClasses.Contains(x.Index)).ExecuteDeleteAsync(cancellationToken);
    }
}
