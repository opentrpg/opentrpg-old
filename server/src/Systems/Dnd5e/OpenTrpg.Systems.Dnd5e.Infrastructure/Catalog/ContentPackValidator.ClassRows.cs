using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void Class(string path, PackClassJson definition, ContentPackRows rows, Dictionary<string, string> packSubclasses)
    {
        var index = Index($"{path}.index", "classes", definition.Index);
        var name = RequiredText($"{path}.name", definition.Name, NameMaxLength);
        var hitDie = RequiredInt($"{path}.hitDie", definition.HitDie, 4, 12);
        if (hitDie is { } die && !HitDice.Contains(die))
        {
            AddError($"{path}.hitDie", Strings.PackHitDieInvalid);
        }

        var savingThrows = new List<string>();
        ForEachText($"{path}.savingThrows", definition.SavingThrows, (savePath, value) =>
        {
            var ability = value.ToLowerInvariant();
            if (!Abilities.IsValid(ability))
            {
                AddError(savePath, Strings.PackAbilityUnknownHint);
            }
            else if (!savingThrows.Contains(ability))
            {
                savingThrows.Add(ability);
            }
        });

        var proficiencies = new List<string>();
        if (definition.Proficiencies is { } classProficiencies)
        {
            proficiencies.AddRange(TextList($"{path}.proficiencies.armor", classProficiencies.Armor, 50, ShortTextMaxLength));
            proficiencies.AddRange(TextList($"{path}.proficiencies.weapons", classProficiencies.Weapons, 50, ShortTextMaxLength));
            proficiencies.AddRange(TextList($"{path}.proficiencies.tools", classProficiencies.Tools, 50, ShortTextMaxLength));
        }

        var skillChoices = ClassSkillChoices($"{path}.skillChoices", definition.SkillChoices);
        var startingEquipment = definition.StartingEquipment is { } equipment
            ? ParseStartingEquipment($"{path}.startingEquipment", equipment, allowGold: true)
            : null;
        var multiclassing = Multiclassing($"{path}.multiclassing", definition.Multiclassing, required: definition.Auxiliary != true);
        var description = Paragraphs($"{path}.description", definition.Description);
        var flavor = OptionalText($"{path}.subclassFlavor", definition.SubclassFlavor, NameMaxLength);
        var subclassLevel = OptionalInt($"{path}.subclassLevel", definition.SubclassLevel, 1, MaxLevels);
        var spellcasting = definition.Spellcasting is { } casting ? ClassSpellcasting($"{path}.spellcasting", casting) : null;
        var table = SpellcastingTable(path, definition);

        var auxiliary = definition.Auxiliary == true;
        var (auxiliaryPrerequisites, auxiliaryText) = AuxiliaryFields(path, definition, auxiliary);

        if (index is null)
        {
            return;
        }

        var levels = new Dictionary<int, (string Path, PackClassLevelJson Level)>();
        ForEach($"{path}.levels", definition.Levels, (levelPath, level) =>
        {
            if (RequiredInt($"{levelPath}.level", level.Level, 1, MaxLevels) is not { } number)
            {
                return;
            }

            if (!levels.TryAdd(number, (levelPath, level)))
            {
                AddError($"{levelPath}.level", Strings.PackLevelDuplicateInClass);
            }
        });
        var missing = Enumerable.Range(1, auxiliary ? 1 : MaxLevels).Where(l => !levels.ContainsKey(l)).ToList();
        if (auxiliary && levels.Keys.Any(l => l > 1))
        {
            AddError($"{path}.levels", Strings.PackAuxiliaryOnlyLevelOne);
        }
        else if (missing.Count > 0)
        {
            AddError($"{path}.levels", auxiliary
                ? Strings.PackAuxiliaryNeedsLevelOne
                : string.Format(Strings.PackLevelsMissing, string.Join(", ", missing)));
        }

        var asiMarked = levels.Values.Any(l => l.Level.AbilityScoreImprovement is not null);
        var asiLevels = asiMarked
            ? levels.Where(l => l.Value.Level.AbilityScoreImprovement == true).Select(l => l.Key).ToHashSet()
            : StandardAsiLevels.ToHashSet();
        var classSpecific = new Dictionary<int, Dictionary<string, JsonElement>>();
        var tableCantripsByLevel = new Dictionary<int, int>();
        var tableSpellsByLevel = new Dictionary<int, int>();
        var asiSoFar = 0;
        foreach (var number in Enumerable.Range(1, MaxLevels))
        {
            if (!levels.TryGetValue(number, out var entry))
            {
                continue;
            }

            var (levelPath, level) = entry;
            var profBonus = OptionalInt($"{levelPath}.profBonus", level.ProfBonus, 2, 6) ?? StandardProficiencyBonus(number);
            var features = Features($"{levelPath}.features", level.Features, index, null, number, rows);
            var specific = ClassSpecific($"{levelPath}.classSpecific", level.ClassSpecific);
            classSpecific[number] = specific;
            if (asiLevels.Contains(number))
            {
                asiSoFar++;
            }

            var (tableSlots, tableCantrips, tableSpells) = LevelSpellcasting(levelPath, level, table is not null ? true : definition.SpellcastingAbility is null ? false : null);
            AddKnown(tableCantripsByLevel, number, tableCantrips);
            AddKnown(tableSpellsByLevel, number, tableSpells);
            rows.ClassLevels.Add(new ClassLevel
            {
                Index = $"{index}-{number}",
                ClassIndex = index,
                Level = number,
                ProfBonus = profBonus,
                AbilityScoreBonuses = asiSoFar,
                FeatureIndexes = features,
                ClassSpecificJson = JsonSerializer.Serialize(specific),
                CantripsKnown = spellcasting is null ? tableCantrips : Domain.Catalog.SubclassSpellcasting.At(spellcasting.Value.Cantrips, number),
                SpellsKnown = spellcasting is null ? tableSpells : Domain.Catalog.SubclassSpellcasting.At(spellcasting.Value.Spells, number),
                SpellSlots = spellcasting is null ? tableSlots : SlotsAt(spellcasting.Value, number),
                Source = _id,
            });
        }

        FeaturesWithLevel($"{path}.features", definition.Features, index, null, rows);

        var resources = ClassResources(path, definition, classSpecific);

        if (spellcasting?.Info.UsesResource is { } usesKey
            && !LevelChoiceJson.ParseResources($"[{string.Join(",", resources)}]").Any(r => r.Key == usesKey))
        {
            AddError($"{path}.spellcasting.usesResource", string.Format(Strings.PackClassResourceMissing, usesKey));
        }

        var spellList = ClassSpellListOf($"{path}.spellList", definition.SpellList);

        ForEach($"{path}.levelChoices", definition.LevelChoices, (rulePath, rule) => LevelChoice(rulePath, rule, index, null, rows));
        var hasSubclasses = definition.Subclasses is { Count: > 0 };
        GenerateLevelChoices(path, index, flavor.Length > 0 ? flavor : DefaultSubclassFlavor, subclassLevel ?? (hasSubclasses ? 3 : null), asiLevels,
            spellcasting is { } classCasting ? new KnownTables(classCasting.Cantrips, classCasting.Spells, classCasting.Info.Preparation == ClassSpellcastingInfo.Known)
            : table is { } tableInfo ? new KnownTables(tableCantripsByLevel, tableSpellsByLevel, tableInfo.Preparation == ClassSpellcastingInfo.Known)
            : null,
            rows);

        var saveDcs = SaveDcs(path, definition);

        rows.Classes.Add(new ClassDefinition
        {
            Index = index,
            Name = name,
            LocalizedJson = Localized(path, definition, definition.Localized),
            HitDie = hitDie ?? 8,
            SavingThrows = savingThrows,
            ProficiencyNames = proficiencies,
            SpellcastingAbility = spellcasting?.Ability ?? table?.Ability,
            IsSpellcaster = spellcasting is not null || table is not null,
            SpellcastingLevel = spellcasting is not null ? ClassSpellcastingInfo.SpellcastingLevelOf(spellcasting.Value.Info.Progression)
                : table is not null ? ClassSpellcastingInfo.SpellcastingLevelOf(table.Value.Multiclass) : 0,
            IsPactCaster = (spellcasting?.Info.Progression ?? table?.Multiclass) == ClassSpellcastingInfo.Pact,
            SpellPreparation = table?.Preparation,
            PanelJson = Panel($"{path}.panel", definition.Panel),
            Color = ClassColor($"{path}.color", definition.Color),
            SpellbookStartingSpells = SpellbookStartingSpells(path, definition, spellcasting is not null || table is not null),
            SubclassFlavor = flavor.Length > 0 ? flavor : DefaultSubclassFlavor,
            SkillChoicesJson = skillChoices,
            StartingEquipmentText = OptionalText($"{path}.startingEquipmentText", definition.StartingEquipmentText, LongTextMaxLength, TextKind.Rich),
            StartingEquipmentJson = startingEquipment,
            ProvenanceJson = Provenance(path, definition.Provenance),
            Source = _id,
            Description = description,
            SubclassLevel = subclassLevel ?? 0,
            SpellcastingJson = spellcasting?.Info.ToJson(),
            MulticlassJson = multiclassing?.ToJson(),
            ResourcesJson = resources.Count == 0 ? null : $"[{string.Join(",", resources)}]",
            SpellListJson = spellList?.ToJson(),
            IsAuxiliary = auxiliary,
            PrerequisitesJson = auxiliaryPrerequisites,
            PrerequisitesText = auxiliaryText,
            CountsAsCasterLevel = auxiliary && definition.CountsAsCasterLevel == true,
            SaveDcsJson = saveDcs.Count == 0 ? null : LevelChoiceJson.Serialize(saveDcs),
        });

        var added = rows.Classes[^1];
        if (added.MayGainSubclassSpellcasting && rows.ClassLevels.Where(l => l.ClassIndex == index).All(l => l.SpellSlots.All(s => s == 0)))
        {
            _cantripOnlyClasses.Add(index);
        }

        Subclasses($"{path}.subclasses", definition.Subclasses, index, flavor.Length > 0 ? flavor : DefaultSubclassFlavor, rows, packSubclasses);
    }
}
