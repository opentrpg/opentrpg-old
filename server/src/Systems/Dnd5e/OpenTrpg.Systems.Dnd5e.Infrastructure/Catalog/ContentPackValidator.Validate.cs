using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    public ContentPackRows Validate(PackJson pack)
    {
        var rows = new ContentPackRows();

        if (pack.FormatVersion is null)
        {
            AddError("formatVersion", string.Format(Strings.PackFormatVersionRequired, CurrentFormatVersion));
        }
        else if (pack.FormatVersion != CurrentFormatVersion)
        {
            AddError("formatVersion", string.Format(Strings.PackFormatVersionUnsupported, CurrentFormatVersion));
        }

        if (pack.System is { } system && system.Trim() != Dnd5eCatalogSources.SystemId)
        {
            AddError("system", string.Format(Strings.PackWrongSystem, Dnd5eCatalogSources.SystemId));
        }

        var id = pack.Id?.Trim();
        if (string.IsNullOrEmpty(id))
        {
            AddError("id", Strings.PackRequiredField);
        }
        else if (!PackIdPattern().IsMatch(id))
        {
            AddError("id", Strings.PackIdInvalid);
        }
        else if (_context.BaseId is { } baseId)
        {
            if (id == baseId)
            {
                _id = id;
            }
            else
            {
                AddError("id", string.Format(Strings.PackBaseIdMismatch, baseId));
            }
        }
        else if (Dnd5eCatalogSources.IsReserved(id))
        {
            AddError("id", string.Format(Strings.PackIdReserved, id));
        }
        else
        {
            _id = id;
        }

        PackLanguage(pack);
        Name = RequiredText("name", pack.Name, NameMaxLength);
        Version = RequiredText("version", pack.Version, VersionMaxLength);
        PackProvenance(pack);

        if (PackKind(pack) && _id.Length > 0)
        {
            Translation(pack);
            return rows;
        }

        if (_id.Length == 0)
        {
            return rows;
        }

        if (IsBasePack && pack.Requires is { Count: > 0 })
        {
            AddError("requires", Strings.PackBaseRequiresNothing);
        }
        else
        {
            RequiresOf(pack.Requires);
        }

        NullableText("attribution", pack.Attribution, LongTextMaxLength);
        LocalizedJson = Localized(string.Empty, pack, pack.Localized);
        foreach (var damageType in pack.Reference?.DamageTypes ?? [])
        {
            if (damageType?.Index?.Trim() is { Length: > 0 } damageIndex)
            {
                _packDamageTypes.Add(damageIndex);
            }
        }

        foreach (var tag in pack.Reference?.SpellTags ?? [])
        {
            if (tag?.Index?.Trim() is { Length: > 0 } tagIndex)
            {
                _packSpellTags.Add(tagIndex);
            }
        }

        foreach (var condition in pack.Conditions ?? [])
        {
            if (condition?.Index?.Trim() is { Length: > 0 } conditionIndex)
            {
                _packConditions.Add(conditionIndex);
            }
        }

        foreach (var category in pack.Reference?.EquipmentCategories ?? [])
        {
            if (category?.Index?.Trim() is { Length: > 0 } categoryIndex)
            {
                _equipmentCategories.Add(categoryIndex);
            }
        }

        foreach (var item in pack.Items ?? [])
        {
            if (item is { Index: { } itemIndex, Contents: { Count: > 0 } contents })
            {
                _itemContents[itemIndex.Trim()] = contents
                    .Where(c => c?.Item?.Trim() is { Length: > 0 })
                    .Select(c => new StartingItem(c!.Item!.Trim(), Math.Max(1, c.Quantity ?? 1), c.Name?.Trim() is { Length: > 0 } name ? name : null))
                    .ToList();
            }
        }

        foreach (var definition in pack.Classes ?? [])
        {
            if (definition is { Extends: null, Index: { } classIndex }
                && (IsBasePack || classIndex.Trim().StartsWith($"{_id}-", StringComparison.Ordinal)))
            {
                var trimmed = classIndex.Trim();
                _packClasses.Add(trimmed);
                _classes[trimmed] = definition.SubclassFlavor?.Trim() is { Length: > 0 } flavor ? flavor : DefaultSubclassFlavor;
                if (definition.Spellcasting is not null || definition.SpellcastingAbility is not null)
                {
                    _casterClasses.Add(trimmed);
                }
            }
        }

        Sounds(pack, rows);
        Skills(pack.Skills, rows);
        var packSubclasses = new Dictionary<string, string>(StringComparer.Ordinal);
        ForEach("optionSets", pack.OptionSets, (path, set) => OptionSet(path, set, rows));
        Feats(pack.Feats, rows);
        ForEach("classes", pack.Classes, (path, definition) =>
        {
            if (definition.Extends is not null)
            {
                ClassExtension(path, definition, rows, packSubclasses);
            }
            else
            {
                Class(path, definition, rows, packSubclasses);
            }
        });
        ForEach("items", pack.Items, (path, item) => Item(path, item, rows));
        ForEach("spells", pack.Spells, (path, spell) => Spell(path, spell, rows, packSubclasses));
        SharedTraits(pack.Traits, rows);
        ForEach("races", pack.Races, (path, race) => Race(path, race, rows));
        ForEach("backgrounds", pack.Backgrounds, (path, background) => Background(path, background, rows));
        Trinkets(pack.Trinkets, rows);
        ItemOverrides(pack.ItemOverrides, rows);
        RollTables(pack.RollTables, rows, packSubclasses);
        ForEach("creatures", pack.Creatures, (path, creature) => Creature(path, creature, rows));
        ForEach("conditions", pack.Conditions, (path, condition) => ConditionRow(path, condition, rows));
        ForEach("rules", pack.Rules, (path, rule) => Rule(path, rule, rows));
        ForEach("optionalRules", pack.OptionalRules, (path, rule) => OptionalRule(path, rule, rows));
        ForEach("abilityScoreMethods", pack.AbilityScoreMethods, (path, method) => AbilityScoreMethod(path, method, rows));
        ForEach("hitPointModes", pack.HitPointModes, (path, mode) => HitPointMode(path, mode, rows));
        ForEach("npcNames", pack.NpcNames, (path, table) => NpcNames(path, table, rows));
        Reference(pack.Reference, rows);
        CheckLevelChoiceReferences(rows);
        CheckClassSpellListReferences(rows);
        CheckCostReferences(rows);
        CheckPanelResourceReferences(rows);
        CheckConditionReferences(rows);
        CheckTriggerReferences(rows);
        CheckCounterReferences(rows);
        if (rows.Options.Any(o => o.Starter) && !rows.OptionalRules.Any(r => r.Kind == Domain.Rules.OptionalRuleKinds.StarterFeats))
        {
            AddError("feats", Strings.PackStarterFeatsNeedRule);
        }
        CheckAfterReferences(rows);
        CheckLinkReferences(rows);
        CheckLocalizedTexts(pack);
        CheckTextLinkReferences(rows);
        CheckExpandedSpellReferences(rows);
        CheckTaggedSpellReferences(rows);
        CheckCompanionCreatureReferences(rows);
        CheckEntityUpgradeReferences(rows);
        CheckStartingEquipmentReferences(rows);
        CheckSharedTraitReferences(rows);
        CheckSoundReferences();
        RenamesOf(pack);
        return rows;
    }
}
