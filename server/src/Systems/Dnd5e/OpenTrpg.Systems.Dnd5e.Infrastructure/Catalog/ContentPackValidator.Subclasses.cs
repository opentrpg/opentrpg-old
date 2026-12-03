using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void ClassExtension(string path, PackClassJson extension, ContentPackRows rows, Dictionary<string, string> packSubclasses)
    {
        var classIndex = extension.Extends?.Trim();
        string? flavor = null;
        if (string.IsNullOrEmpty(classIndex))
        {
            AddError($"{path}.extends", Strings.PackExtendsClassIndex);
            classIndex = null;
        }
        else if (!_classes.TryGetValue(classIndex, out flavor))
        {
            AddError($"{path}.extends", string.Format(Strings.PackExtendsClassNotFound, classIndex));
        }
        else if (_packClasses.Contains(classIndex))
        {
            AddError($"{path}.extends", string.Format(Strings.PackExtendsOwnClass, classIndex));
            flavor = null;
        }

        foreach (var (field, present) in new[]
                 {
                     ("index", extension.Index is not null),
                     ("name", extension.Name is not null),
                     ("localized", extension.Localized is not null),
                     ("hitDie", extension.HitDie is not null),
                     ("savingThrows", extension.SavingThrows is not null),
                     ("proficiencies", extension.Proficiencies is not null),
                     ("skillChoices", extension.SkillChoices is not null),
                     ("startingEquipment", extension.StartingEquipment is not null),
                     ("startingEquipmentText", extension.StartingEquipmentText is not null),
                     ("multiclassing", extension.Multiclassing is not null),
                     ("spellcasting", extension.Spellcasting is not null),
                     ("spellcastingAbility", extension.SpellcastingAbility is not null),
                     ("multiclassSpellcasting", extension.MulticlassSpellcasting is not null),
                     ("features", extension.Features is not null),
                     ("subclassFlavor", extension.SubclassFlavor is not null),
                     ("subclassLevel", extension.SubclassLevel is not null),
                     ("description", extension.Description is not null),
                     ("levels", extension.Levels is not null),
                     ("resources", extension.Resources is not null),
                     ("spellList", extension.SpellList is { ValueKind: not JsonValueKind.Null }),
                     ("auxiliary", extension.Auxiliary is not null),
                     ("prerequisites", extension.Prerequisites is not null),
                     ("prerequisitesText", extension.PrerequisitesText is not null),
                     ("countsAsCasterLevel", extension.CountsAsCasterLevel is not null),
                     ("saveDc", extension.SaveDc is not null),
                     ("color", extension.Color is not null),
                     ("provenance", extension.Provenance is not null),
                 })
        {
            if (present)
            {
                AddError($"{path}.{field}", Strings.PackNotAllowedWithExtends);
            }
        }

        if (classIndex is not null && flavor is not null)
        {
            ForEach($"{path}.levelChoices", extension.LevelChoices, (rulePath, rule) => LevelChoice(rulePath, rule, classIndex, null, rows));
        }

        Subclasses($"{path}.subclasses", extension.Subclasses, flavor is null ? null : classIndex, flavor ?? string.Empty, rows, packSubclasses);
    }

    private void Subclasses(string path, List<PackSubclassJson?>? subclasses, string? classIndex, string flavor, ContentPackRows rows, Dictionary<string, string> packSubclasses)
    {
        ForEach(path, subclasses, (subclassPath, subclass) =>
        {
            var index = Index($"{subclassPath}.index", "subclasses", subclass.Index);
            var name = RequiredText($"{subclassPath}.name", subclass.Name, NameMaxLength);
            var subclassFlavor = OptionalText($"{subclassPath}.flavor", subclass.Flavor, NameMaxLength);
            var description = Paragraphs($"{subclassPath}.description", subclass.Description);
            if (index is null || classIndex is null)
            {
                return;
            }

            packSubclasses[index] = classIndex;
            FeaturesWithLevel($"{subclassPath}.features", subclass.Features, classIndex, index, rows);
            var spellcasting = subclass.Spellcasting is not null
                ? SubclassSpellcasting($"{subclassPath}.spellcasting", subclass.Spellcasting, classIndex)
                : null;
            var expandedSpellList = subclass.ExpandedSpellList is not null
                ? ExpandedSpellList($"{subclassPath}.expandedSpellList", subclass.ExpandedSpellList)
                : null;
            ForEach($"{subclassPath}.levelChoices", subclass.LevelChoices, (rulePath, rule) => LevelChoice(rulePath, rule, classIndex, index, rows, spellcasting));

            rows.Subclasses.Add(new SubclassDefinition
            {
                Index = index,
                ClassIndex = classIndex,
                Name = name,
                LocalizedJson = Localized(subclassPath, subclass, subclass.Localized),
                Flavor = subclassFlavor.Length > 0 ? subclassFlavor : flavor,
                Description = description,
                SpellcastingJson = spellcasting?.ToJson(),
                ExpandedSpellListJson = expandedSpellList,
                PrerequisitesJson = Prerequisites($"{subclassPath}.prerequisites", subclass.Prerequisites),
                PrerequisitesText = PrerequisitesText($"{subclassPath}.prerequisitesText", subclass.PrerequisitesText, LevelChoiceRule.NoteMaxLength),
                PanelJson = Panel($"{subclassPath}.panel", subclass.Panel, ClassPanelRows(classIndex, rows)),
                ProvenanceJson = Provenance(subclassPath, subclass.Provenance),
                Source = _id,
            });

            var levels = new HashSet<int>();
            ForEach($"{subclassPath}.levels", subclass.Levels, (levelPath, level) =>
            {
                var number = RequiredInt($"{levelPath}.level", level.Level, 1, 20);
                if (number is { } n && !levels.Add(n))
                {
                    AddError($"{levelPath}.level", Strings.PackLevelDuplicateInSubclass);
                }

                var featureIndexes = Features($"{levelPath}.features", level.Features, classIndex, index, number, rows);
                var grants = level.Grants is not null ? Grants($"{levelPath}.grants", level.Grants) : null;
                if (number is { } levelNumber)
                {
                    var levelIndex = $"{index}-{levelNumber}";
                    Record("subclassLevels", levelIndex, levelPath);
                    rows.SubclassLevels.Add(new SubclassLevel
                    {
                        Index = levelIndex,
                        SubclassIndex = index,
                        Level = levelNumber,
                        FeatureIndexes = featureIndexes,
                        GrantsJson = grants,
                        Source = _id,
                    });
                }
            });
        });
    }

    private void FeaturesWithLevel(string path, List<PackFeatureJson?>? features, string classIndex, string? subclassIndex, ContentPackRows rows) =>
        Features(path, features, classIndex, subclassIndex, null, rows, unlisted: true);

    private List<string> Features(string path, List<PackFeatureJson?>? features, string classIndex, string? subclassIndex, int? levelNumber, ContentPackRows rows, bool unlisted = false)
    {
        var featureIndexes = new List<string>();
        ForEach(path, features, (featurePath, feature) =>
        {
            var level = levelNumber;
            var featureIndex = Index($"{featurePath}.index", "features", feature.Index);
            var featureName = RequiredText($"{featurePath}.name", feature.Name, NameMaxLength);
            var featureDescription = Paragraphs($"{featurePath}.description", feature.Description);
            var featureTrigger = Trigger($"{featurePath}.trigger", feature.Trigger);
            var featureResource = feature.Resource is not null ? Resource($"{featurePath}.resource", feature.Resource) : null;
            var featureCompanion = feature.Companion is not null ? Companion($"{featurePath}.companion", feature.Companion) : null;
            var featureModifiers = feature.Modifiers is not null ? ChoiceModifiers($"{featurePath}.modifiers", feature.Modifiers, Strings.PackOwnerFeature) : null;
            var featureEntity = Entity($"{featurePath}.entity", feature.Entity, featureName);
            var featureEnhancement = feature.ItemEnhancement is not null ? ItemEnhancement($"{featurePath}.itemEnhancement", feature.ItemEnhancement) : null;
            if (unlisted)
            {
                level = RequiredInt($"{featurePath}.level", feature.Level, 1, MaxLevels);
            }
            else if (feature.Level is not null)
            {
                AddError($"{featurePath}.level", Strings.PackOnlyLooseFeatures);
            }

            if (featureIndex is null || level is null)
            {
                return;
            }

            featureIndexes.Add(featureIndex);
            rows.Features.Add(new FeatureDefinition
            {
                Index = featureIndex,
                Name = featureName,
                LocalizedJson = Localized(featurePath, feature, feature.Localized),
                ClassIndex = classIndex,
                SubclassIndex = subclassIndex,
                Level = level.Value,
                Description = featureDescription,
                Trigger = featureTrigger,
                Sound = SoundReference($"{featurePath}.sound", feature.Sound),
                ResourceJson = featureResource,
                CompanionJson = featureCompanion,
                EntityJson = featureEntity,
                ModifiersJson = featureModifiers is null or "[]" ? null : featureModifiers,
                TriggersJson = Triggers($"{featurePath}.triggers", feature.Triggers),
                CountersJson = Counters(featurePath, feature.Counters, feature.CounterSources, feature.CounterActions),
                ItemEnhancementJson = featureEnhancement,
                ProvenanceJson = Provenance(featurePath, feature.Provenance),
                Source = _id,
            });
        });
        return featureIndexes;
    }
}
