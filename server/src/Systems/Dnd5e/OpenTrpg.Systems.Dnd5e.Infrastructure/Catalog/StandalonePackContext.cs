using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed record LoadedPack(string Id, bool IsBase, ContentPackRows Rows)
{
    public string Language { get; init; } = Core.Domain.Catalog.LocalizedText.DefaultLanguage;
}

internal static class StandalonePackContext
{
    public static ContentPackContext Build(IReadOnlyList<LoadedPack> packs, IReadOnlySet<string> reach, string ownId)
    {
        var all = packs.Select(p => p.Rows).ToList();
        bool In(string source) => reach.Contains(source);
        bool Other(string source) => reach.Contains(source) && source != ownId;
        var classRows = all.SelectMany(r => r.Classes).ToList();
        var subclassRows = all.SelectMany(r => r.Subclasses).ToList();
        var optionRows = all.SelectMany(r => r.Options).Where(x => In(x.Source)).ToList();
        var spellRows = all.SelectMany(r => r.Spells).Where(x => In(x.Source)).ToList();
        var casterClasses = classRows
            .Where(x => Other(x.Source) && (x.SpellcastingAbility != null || x.SpellcastingLevel > 0))
            .Select(x => x.Index)
            .ToHashSet(StringComparer.Ordinal);
        var slotlessIndexes = classRows
            .Where(x => casterClasses.Contains(x.Index) && x.SpellcastingLevel == 0 && !x.IsPactCaster && x.MayGainSubclassSpellcasting)
            .Select(x => x.Index)
            .ToList();
        var withSlots = all.SelectMany(r => r.ClassLevels)
            .Where(l => slotlessIndexes.Contains(l.ClassIndex) && l.SpellSlots.Any(s => s > 0))
            .Select(l => l.ClassIndex)
            .ToHashSet(StringComparer.Ordinal);
        var featureResources = all.SelectMany(r => r.Features).Where(x => x.ResourceJson != null && In(x.Source)).ToList();
        var resourceRows = optionRows.Where(x => x.ResourceJson != null).Select(x => (x.ResourceJson, x.Source))
            .Concat(featureResources.Select(x => (x.ResourceJson, x.Source)))
            .Concat(all.SelectMany(r => r.Traits).Where(x => x.ResourceJson != null && In(x.Source)).Select(x => (x.ResourceJson, x.Source)))
            .ToList();
        var classResources = classRows
            .Where(x => x.ResourcesJson != null && In(x.Source))
            .SelectMany(x => LevelChoiceJson.ParseResources(x.ResourcesJson).Select(r => (r.Key, ClassIndex: x.Index, x.Source)))
            .ToList();
        var ruleRows = all.SelectMany(r => r.LevelChoiceRules).Where(x => In(x.Source)).ToList();
        return new ContentPackContext(
            classRows.Where(x => Other(x.Source)).ToDictionary(x => x.Index, x => x.SubclassFlavor, StringComparer.Ordinal),
            subclassRows.Where(x => Other(x.Source)).ToDictionary(x => x.Index, x => x.ClassIndex, StringComparer.Ordinal),
            all.SelectMany(r => r.Skills).ToDictionary(x => x.Index, x => x.Name, StringComparer.Ordinal),
            all.SelectMany(r => r.OptionSets).Where(x => In(x.Source)).ToDictionary(x => x.SetId, x => x.Source, StringComparer.Ordinal),
            optionRows.ToDictionary(x => x.Index, x => (x.SetId, x.Source), StringComparer.Ordinal),
            spellRows.ToDictionary(x => x.Index, x => x.Source, StringComparer.Ordinal),
            packs.Where(p => Other(p.Id)).SelectMany(p => p.Rows.Items.Select(i => i.Index)).ToHashSet(StringComparer.Ordinal),
            all.SelectMany(r => r.EquipmentCategories).Select(x => x.Index).ToHashSet(StringComparer.Ordinal),
            subclassRows.Where(x => x.Source != Dnd5eCatalogSources.Srd).ToDictionary(x => x.Index, x => (x.ClassIndex, x.Source), StringComparer.Ordinal),
            all.SelectMany(r => r.Races).Where(x => In(x.Source)).ToDictionary(x => x.Index, x => x.Source, StringComparer.Ordinal),
            casterClasses,
            slotlessIndexes.Where(i => !withSlots.Contains(i)).ToHashSet(StringComparer.Ordinal),
            spellRows.ToDictionary(x => x.Index, x => x.Level, StringComparer.Ordinal),
            resourceRows.Select(x => (Key: LevelChoiceJson.ParseResource(x.ResourceJson)?.Key, x.Source))
                .Where(x => x.Key is not null)
                .Select(x => (x.Key!, x.Source))
                .Concat(classResources.Select(x => (x.Key, x.Source)))
                .ToList(),
            ruleRows.Where(x => x.SetId != null).Select(x => (x.SetId!, x.ClassIndex, x.Source)).ToList(),
            ruleRows.Select(x => (x.ClassIndex, x.Level, x.Key, x.Source)).ToList())
        {
            Packs = packs.Where(p => !p.IsBase).ToDictionary(p => p.Id, _ => Dnd5eCatalogSources.SystemId, StringComparer.Ordinal),
            Vocabularies = all.SelectMany(r => r.ReferenceEntries)
                .Where(x => Other(x.Source))
                .GroupBy(x => x.Kind, StringComparer.Ordinal)
                .ToDictionary(g => g.Key, g => (IReadOnlySet<string>)g.Select(x => x.Index).ToHashSet(StringComparer.Ordinal), StringComparer.Ordinal),
            ResourceOwners = featureResources
                .Select(x => (Key: LevelChoiceJson.ParseResource(x.ResourceJson)?.Key, x.ClassIndex, x.Source))
                .Where(x => x.Key is not null)
                .Select(x => (x.Key!, x.ClassIndex, x.Source))
                .Concat(classResources)
                .ToList(),
            Conditions = all.SelectMany(r => r.Conditions).Where(x => Other(x.Source)).Select(x => x.Index).ToHashSet(StringComparer.Ordinal),
            Creatures = all.SelectMany(r => r.Creatures).Where(x => Other(x.Source)).Select(x => x.Index).ToHashSet(StringComparer.Ordinal),
            Sounds = all.SelectMany(r => r.Sounds).Where(x => Other(x.Source)).Select(x => x.Index).ToHashSet(StringComparer.Ordinal),
            LinkTargets = PackLinkTargets.Of(packs.Where(p => Other(p.Id)).Select(p => p.Rows)),
            CounterKeys = ContentPackValidator.CounterKeysOf(optionRows.Where(x => x.Source != ownId).Select(x => x.CountersJson)
                .Concat(all.SelectMany(r => r.Features).Where(x => Other(x.Source)).Select(x => x.CountersJson))
                .Concat(all.SelectMany(r => r.Traits).Where(x => Other(x.Source)).Select(x => x.CountersJson))),
            PlayerRestoreKeys = resourceRows.Where(x => Other(x.Source)).Select(x => LevelChoiceJson.ParseResource(x.ResourceJson))
                .Concat(classRows.Where(x => x.ResourcesJson != null && Other(x.Source)).SelectMany(x => LevelChoiceJson.ParseResources(x.ResourcesJson)))
                .Where(r => r?.PlayerRestore == true)
                .Select(r => r!.Key)
                .ToHashSet(StringComparer.Ordinal),
            RollTableKeys = all.SelectMany(r => r.RollTables).Where(x => Other(x.Source)).Select(x => x.Key).ToHashSet(StringComparer.Ordinal),
            ItemModes = ContentPackValidator.ItemModeKeys(packs.Where(p => Other(p.Id)).SelectMany(p => p.Rows.Items.Select(i => i.Data.SystemJson)))
                .ToHashSet(StringComparer.Ordinal),
            PanelStates = ContentPackValidator.PanelStates(classRows.Where(x => Other(x.Source)).Select(x => x.PanelJson)
                    .Concat(subclassRows.Where(x => Other(x.Source)).Select(x => x.PanelJson)))
                .ToHashSet(StringComparer.Ordinal),
            ClassPanels = classRows.Where(x => x.PanelJson != null && Other(x.Source)).ToDictionary(x => x.Index, x => x.PanelJson!, StringComparer.Ordinal),
        };
    }

    public static IReadOnlyList<(string Index, string Source)> Rows(IReadOnlyList<LoadedPack> packs, string table, List<string> keys)
    {
        var all = packs.Select(p => p.Rows).ToList();
        IEnumerable<(string Index, string Source)> rows = table switch
        {
            "subclasses" => all.SelectMany(r => r.Subclasses).Select(x => (x.Index, x.Source)),
            "subclassLevels" => all.SelectMany(r => r.SubclassLevels).Select(x => (x.Index, x.Source)),
            "features" => all.SelectMany(r => r.Features).Select(x => (x.Index, x.Source)),
            "spells" => all.SelectMany(r => r.Spells).Select(x => (x.Index, x.Source)),
            "races" => all.SelectMany(r => r.Races).Select(x => (x.Index, x.Source)),
            "subraces" => all.SelectMany(r => r.Subraces).Select(x => (x.Index, x.Source)),
            "traits" => all.SelectMany(r => r.Traits).Select(x => (x.Index, x.Source)),
            "backgrounds" => all.SelectMany(r => r.Backgrounds).Select(x => (x.Index, x.Source)),
            "items" => packs.SelectMany(p => p.Rows.Items.Select(i => (i.Index, p.Id))),
            "optionSets" => all.SelectMany(r => r.OptionSets).Select(x => (x.SetId, x.Source)),
            "options" => all.SelectMany(r => r.Options).Select(x => (x.Index, x.Source)),
            "levelChoiceRules" => all.SelectMany(r => r.LevelChoiceRules).Select(x => (x.Id, x.Source)),
            "classes" => all.SelectMany(r => r.Classes).Select(x => (x.Index, x.Source)),
            "creatures" => all.SelectMany(r => r.Creatures).Select(x => (x.Index, x.Source)),
            "conditions" => all.SelectMany(r => r.Conditions).Select(x => (x.Index, x.Source)),
            "rules" => all.SelectMany(r => r.Rules).Select(x => (x.Index, x.Source)),
            "sounds" => all.SelectMany(r => r.Sounds).Select(x => (x.Index, x.Source)),
            _ when table.StartsWith("reference.", StringComparison.Ordinal) => all.SelectMany(r => r.ReferenceEntries)
                .Where(x => x.Kind == table["reference.".Length..])
                .Select(x => (x.Index, x.Source)),
            _ => [],
        };
        var wanted = keys.ToHashSet(StringComparer.Ordinal);
        return rows.Where(x => wanted.Contains(x.Index)).ToList();
    }
}
