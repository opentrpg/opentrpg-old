using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class ContentPackRows
{
    public List<ClassDefinition> Classes { get; } = [];

    public List<ClassLevel> ClassLevels { get; } = [];

    public List<CreatureDefinition> Creatures { get; } = [];

    public List<ConditionDefinition> Conditions { get; } = [];

    public List<RuleDefinition> Rules { get; } = [];

    public List<Domain.Rules.OptionalRuleDefinition> OptionalRules { get; } = [];

    public List<Domain.Rules.AbilityScoreMethodDefinition> AbilityScoreMethods { get; } = [];

    public List<Domain.Rules.HitPointModeDefinition> HitPointModes { get; } = [];

    public List<Domain.Rules.NpcNameTable> NpcNames { get; } = [];

    public List<ReferenceEntry> ReferenceEntries { get; } = [];

    public int Feats { get; set; }

    public List<SubclassDefinition> Subclasses { get; } = [];

    public List<SubclassLevel> SubclassLevels { get; } = [];

    public List<FeatureDefinition> Features { get; } = [];

    public List<RaceDefinition> Races { get; } = [];

    public List<SubraceDefinition> Subraces { get; } = [];

    public List<RaceExtensionDefinition> RaceExtensions { get; } = [];

    public List<TraitDefinition> Traits { get; } = [];

    public List<SpellDefinition> Spells { get; } = [];

    public List<BackgroundDefinition> Backgrounds { get; } = [];

    public List<(string Index, ItemTemplateData Data)> Items { get; } = [];

    public List<OptionSetDefinition> OptionSets { get; } = [];

    public List<OptionDefinition> Options { get; } = [];

    public List<LevelChoiceRule> LevelChoiceRules { get; } = [];

    public List<TrinketEntry> Trinkets { get; } = [];

    public List<RollTable> RollTables { get; } = [];

    public List<ItemDescriptionOverride> ItemOverrides { get; } = [];

    public List<SkillDefinition> Skills { get; } = [];

    public List<EquipmentCategory> EquipmentCategories { get; } = [];

    public List<SpellTag> SpellTags { get; } = [];

    public List<SoundDefinition> Sounds { get; } = [];

    public List<EventSoundDefinition> EventSounds { get; } = [];

    public Dictionary<string, int> Counts() => new()
    {
        ["classes"] = Classes.Count,
        ["feats"] = Feats,
        ["creatures"] = Creatures.Count,
        ["conditions"] = Conditions.Count,
        ["rules"] = Rules.Count,
        ["optionalRules"] = OptionalRules.Count,
        ["abilityScoreMethods"] = AbilityScoreMethods.Count,
        ["hitPointModes"] = HitPointModes.Count,
        ["npcNames"] = NpcNames.Count,
        ["reference"] = ReferenceEntries.Count,
        ["optionSets"] = OptionSets.Count,
        ["options"] = Options.Count,
        ["levelChoices"] = LevelChoiceRules.Count,
        ["subclasses"] = Subclasses.Count,
        ["features"] = Features.Count,
        ["items"] = Items.Count,
        ["spells"] = Spells.Count,
        ["races"] = Races.Count,
        ["subraces"] = Subraces.Count,
        ["raceExtensions"] = RaceExtensions.Count,
        ["traits"] = Traits.Count,
        ["backgrounds"] = Backgrounds.Count,
        ["trinkets"] = Trinkets.Count,
        ["rollTables"] = RollTables.Count,
        ["skills"] = Skills.Count,
        ["equipmentCategories"] = EquipmentCategories.Count,
        ["itemOverrides"] = ItemOverrides.Count,
        ["sounds"] = Sounds.Count,
    };
}
