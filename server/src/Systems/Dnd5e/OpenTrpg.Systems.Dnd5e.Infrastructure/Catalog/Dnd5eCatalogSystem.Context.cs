using Microsoft.EntityFrameworkCore;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class Dnd5eCatalogSystem
{
    private async Task<ContentPackContext> LoadContextAsync(IReadOnlySet<string> reachSet, string ownId, CancellationToken cancellationToken)
    {
        var reach = reachSet.ToList();
        var classes = await db.Set<ClassDefinition>().AsNoTracking()
            .Where(x => reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => new { x.Index, x.SubclassFlavor })
            .ToDictionaryAsync(x => x.Index, x => x.SubclassFlavor, StringComparer.Ordinal, cancellationToken);
        var subclasses = await db.Set<SubclassDefinition>().AsNoTracking()
            .Where(x => reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => new { x.Index, x.ClassIndex })
            .ToDictionaryAsync(x => x.Index, x => x.ClassIndex, StringComparer.Ordinal, cancellationToken);
        var packSubclasses = await db.Set<SubclassDefinition>().AsNoTracking()
            .Where(x => x.Source != Dnd5eCatalogSources.Srd)
            .Select(x => new { x.Index, x.ClassIndex, x.Source })
            .ToDictionaryAsync(x => x.Index, x => (x.ClassIndex, x.Source), StringComparer.Ordinal, cancellationToken);
        var skills = await db.Set<SkillDefinition>().AsNoTracking()
            .Select(x => new { x.Index, x.Name })
            .ToDictionaryAsync(x => x.Index, x => x.Name, StringComparer.Ordinal, cancellationToken);
        var optionSets = await db.Set<OptionSetDefinition>().AsNoTracking()
            .Where(x => reach.Contains(x.Source))
            .Select(x => new { x.SetId, x.Source })
            .ToDictionaryAsync(x => x.SetId, x => x.Source, StringComparer.Ordinal, cancellationToken);
        var options = await db.Set<OptionDefinition>().AsNoTracking()
            .Where(x => reach.Contains(x.Source))
            .Select(x => new { x.Index, x.SetId, x.Source })
            .ToDictionaryAsync(x => x.Index, x => (x.SetId, x.Source), StringComparer.Ordinal, cancellationToken);
        var spellRows = await db.Set<SpellDefinition>().AsNoTracking()
            .Where(x => reach.Contains(x.Source))
            .Select(x => new { x.Index, x.Source, x.Level })
            .ToListAsync(cancellationToken);
        var spells = spellRows.ToDictionary(x => x.Index, x => x.Source, StringComparer.Ordinal);
        var items = await db.ItemTemplates.AsNoTracking()
            .Where(x => x.CampaignId == null && reach.Contains(x.Source) && x.Source != ownId && x.Index != null)
            .Select(x => x.Index!)
            .ToListAsync(cancellationToken);
        var itemModes = await db.ItemTemplates.AsNoTracking()
            .Where(x => x.CampaignId == null && reach.Contains(x.Source) && x.Source != ownId && x.SystemJson.Contains("\"modes\""))
            .Select(x => x.SystemJson)
            .ToListAsync(cancellationToken);
        var categories = await db.Set<EquipmentCategory>().AsNoTracking().Select(x => x.Index).ToListAsync(cancellationToken);
        var casterClasses = await db.Set<ClassDefinition>().AsNoTracking()
            .Where(x => reach.Contains(x.Source) && x.Source != ownId && (x.SpellcastingAbility != null || x.SpellcastingLevel > 0))
            .Select(x => x.Index)
            .ToListAsync(cancellationToken);
        var slotless = await db.Set<ClassDefinition>().AsNoTracking()
            .Where(x => casterClasses.Contains(x.Index) && x.SpellcastingLevel == 0 && !x.IsPactCaster)
            .ToListAsync(cancellationToken);
        var slotlessIndexes = slotless.Where(c => c.MayGainSubclassSpellcasting).Select(c => c.Index).ToList();
        var withSlots = (await db.Set<ClassLevel>().AsNoTracking().Where(l => slotlessIndexes.Contains(l.ClassIndex)).ToListAsync(cancellationToken))
            .Where(l => l.SpellSlots.Any(s => s > 0))
            .Select(l => l.ClassIndex)
            .ToHashSet(StringComparer.Ordinal);
        var cantripOnlyClasses = slotlessIndexes.Where(i => !withSlots.Contains(i)).ToHashSet(StringComparer.Ordinal);
        var races = await db.Set<RaceDefinition>().AsNoTracking()
            .Where(x => reach.Contains(x.Source))
            .Select(x => new { x.Index, x.Source })
            .ToDictionaryAsync(x => x.Index, x => x.Source, StringComparer.Ordinal, cancellationToken);
        var resourceRows = await db.Set<OptionDefinition>().AsNoTracking()
            .Where(x => x.ResourceJson != null && reach.Contains(x.Source))
            .Select(x => new { x.ResourceJson, x.Source })
            .ToListAsync(cancellationToken);
        var featureResourceRows = await db.Set<FeatureDefinition>().AsNoTracking()
            .Where(x => x.ResourceJson != null && reach.Contains(x.Source))
            .Select(x => new { x.ResourceJson, x.Source, x.ClassIndex })
            .ToListAsync(cancellationToken);
        resourceRows.AddRange(featureResourceRows.Select(x => new { x.ResourceJson, x.Source }));
        resourceRows.AddRange(await db.Set<TraitDefinition>().AsNoTracking()
            .Where(x => x.ResourceJson != null && reach.Contains(x.Source))
            .Select(x => new { x.ResourceJson, x.Source })
            .ToListAsync(cancellationToken));
        var creatures = await db.Set<CreatureDefinition>().AsNoTracking()
            .Where(x => reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => x.Index)
            .ToListAsync(cancellationToken);
        var conditions = await db.Set<ConditionDefinition>().AsNoTracking()
            .Where(x => reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => x.Index)
            .ToListAsync(cancellationToken);
        var classResourceRows = await db.Set<ClassDefinition>().AsNoTracking()
            .Where(x => x.ResourcesJson != null && reach.Contains(x.Source))
            .Select(x => new { x.ResourcesJson, x.Source, x.Index })
            .ToListAsync(cancellationToken);
        var classResources = classResourceRows
            .SelectMany(x => LevelChoiceJson.ParseResources(x.ResourcesJson).Select(r => (r.Key, ClassIndex: x.Index, x.Source)))
            .ToList();
        var playerRestoreKeys = resourceRows.Where(x => x.Source != ownId).Select(x => LevelChoiceJson.ParseResource(x.ResourceJson))
            .Concat(classResourceRows.Where(x => x.Source != ownId).SelectMany(x => LevelChoiceJson.ParseResources(x.ResourcesJson)))
            .Where(r => r?.PlayerRestore == true)
            .Select(r => r!.Key)
            .ToHashSet(StringComparer.Ordinal);
        var rollTableKeys = await db.Set<RollTable>().AsNoTracking()
            .Where(x => reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => x.Key)
            .ToListAsync(cancellationToken);
        var resourceOwners = featureResourceRows
            .Select(x => (Key: LevelChoiceJson.ParseResource(x.ResourceJson)?.Key, x.ClassIndex, x.Source))
            .Where(x => x.Key is not null)
            .Select(x => (x.Key!, x.ClassIndex, x.Source))
            .Concat(classResources)
            .ToList();
        var ruleRows = await db.Set<LevelChoiceRule>().AsNoTracking()
            .Where(x => reach.Contains(x.Source))
            .Select(x => new { x.ClassIndex, x.Level, x.Key, x.SetId, x.Source })
            .ToListAsync(cancellationToken);
        var classPanels = await db.Set<ClassDefinition>().AsNoTracking()
            .Where(x => x.PanelJson != null && reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => new { x.Index, x.PanelJson })
            .ToListAsync(cancellationToken);
        var panels = classPanels.Select(x => x.PanelJson).ToList();
        panels.AddRange(await db.Set<SubclassDefinition>().AsNoTracking()
            .Where(x => x.PanelJson != null && reach.Contains(x.Source) && x.Source != ownId)
            .Select(x => x.PanelJson)
            .ToListAsync(cancellationToken));
        var packs = await db.ContentPacks.AsNoTracking()
            .Where(x => !x.IsBase)
            .Select(x => new { x.Id, x.SystemId })
            .ToDictionaryAsync(x => x.Id, x => x.SystemId, StringComparer.Ordinal, cancellationToken);
        var vocabularies = (await db.Set<ReferenceEntry>().AsNoTracking()
                .Where(x => reach.Contains(x.Source) && x.Source != ownId)
                .Select(x => new { x.Kind, x.Index })
                .ToListAsync(cancellationToken))
            .GroupBy(x => x.Kind, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => (IReadOnlySet<string>)g.Select(x => x.Index).ToHashSet(StringComparer.Ordinal), StringComparer.Ordinal);
        return new ContentPackContext(
            classes,
            subclasses,
            skills,
            optionSets,
            options,
            spells,
            items.ToHashSet(StringComparer.Ordinal),
            categories.ToHashSet(StringComparer.Ordinal),
            packSubclasses,
            races,
            casterClasses.ToHashSet(StringComparer.Ordinal),
            cantripOnlyClasses,
            spellRows.ToDictionary(x => x.Index, x => x.Level, StringComparer.Ordinal),
            resourceRows.Select(x => (Key: LevelChoiceJson.ParseResource(x.ResourceJson)?.Key, x.Source))
                .Where(x => x.Key is not null)
                .Select(x => (x.Key!, x.Source))
                .Concat(classResources.Select(x => (x.Key, x.Source)))
                .ToList(),
            ruleRows.Where(x => x.SetId != null).Select(x => (x.SetId!, x.ClassIndex, x.Source)).ToList(),
            ruleRows.Select(x => (x.ClassIndex, x.Level, x.Key, x.Source)).ToList())
        {
            Packs = packs,
            Vocabularies = vocabularies,
            ResourceOwners = resourceOwners,
            Conditions = conditions.ToHashSet(StringComparer.Ordinal),
            Creatures = creatures.ToHashSet(StringComparer.Ordinal),
            PanelStates = ContentPackValidator.PanelStates(panels).ToHashSet(StringComparer.Ordinal),
            ClassPanels = classPanels.ToDictionary(x => x.Index, x => x.PanelJson!, StringComparer.Ordinal),
            ItemModes = ContentPackValidator.ItemModeKeys(itemModes).ToHashSet(StringComparer.Ordinal),
            CounterKeys = await CounterKeysAsync(reach, ownId, cancellationToken),
            PlayerRestoreKeys = playerRestoreKeys,
            RollTableKeys = rollTableKeys.ToHashSet(StringComparer.Ordinal),
            LinkTargets = await PackLinkTargets.LoadAsync(db, reach, ownId, cancellationToken),
            Sounds = (await db.Set<SoundDefinition>().AsNoTracking().Where(x => reach.Contains(x.Source) && x.Source != ownId).Select(x => x.Index)
                .ToListAsync(cancellationToken)).ToHashSet(StringComparer.Ordinal),
        };
    }
}
