using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackJson
{
    [JsonPropertyName("$schema")]
    public string? Schema { get; set; }

    public int? FormatVersion { get; set; }

    public string? System { get; set; }

    public string? Id { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackPackTextsJson?>? Localized { get; set; }

    public string? Language { get; set; }

    public string? Kind { get; set; }

    public List<string?>? Translates { get; set; }

    public Dictionary<string, Dictionary<string, System.Text.Json.Nodes.JsonObject?>?>? Translations { get; set; }

    public string? Version { get; set; }

    public List<string?>? Requires { get; set; }

    public string? Attribution { get; set; }

    public string? Edition { get; set; }

    public string? ReleasedOn { get; set; }

    public PackProvenanceJson? DefaultProvenance { get; set; }

    public List<PackRenameJson?>? Renames { get; set; }

    public List<PackSkillJson?>? Skills { get; set; }

    public List<PackSharedTraitJson?>? Traits { get; set; }

    public List<PackClassJson?>? Classes { get; set; }

    public List<PackFeatJson?>? Feats { get; set; }

    public List<PackCreatureJson?>? Creatures { get; set; }

    public List<PackConditionDefinitionJson?>? Conditions { get; set; }

    public List<PackRuleJson?>? Rules { get; set; }

    public List<PackOptionalRuleJson?>? OptionalRules { get; set; }

    public List<PackAbilityScoreMethodJson?>? AbilityScoreMethods { get; set; }

    public List<PackHitPointModeJson?>? HitPointModes { get; set; }

    public List<PackNpcNamesJson?>? NpcNames { get; set; }

    public PackReferenceJson? Reference { get; set; }

    public List<PackItemJson?>? Items { get; set; }

    public List<PackSpellJson?>? Spells { get; set; }

    public List<PackRaceJson?>? Races { get; set; }

    public List<PackBackgroundJson?>? Backgrounds { get; set; }

    public List<PackOptionSetJson?>? OptionSets { get; set; }

    public List<PackTrinketJson?>? Trinkets { get; set; }

    public List<PackRollTableJson?>? RollTables { get; set; }

    public List<PackItemOverrideJson?>? ItemOverrides { get; set; }

    public List<PackSoundJson?>? Sounds { get; set; }

    public Dictionary<string, string?>? EventSounds { get; set; }
}

internal sealed class PackProvenanceJson
{
    public string? Book { get; set; }

    public string? Edition { get; set; }

    public string? Page { get; set; }
}

internal sealed class PackRenameJson
{
    public string? Type { get; set; }

    public string? From { get; set; }

    public string? To { get; set; }
}

internal sealed class PackItemOverrideJson
{
    public string? Item { get; set; }

    public List<string?>? Description { get; set; }
}

internal sealed class PackSkillJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNamedTextsJson?>? Localized { get; set; }

    public string? Ability { get; set; }

    public List<string?>? Description { get; set; }
}

internal sealed class PackSharedTraitJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNamedTextsJson?>? Localized { get; set; }

    public List<string?>? Description { get; set; }

    public List<string?>? Races { get; set; }

    public List<string?>? Subraces { get; set; }

    public PackResourceJson? Resource { get; set; }

    public List<PackTriggerJson?>? Triggers { get; set; }

    public List<PackCounterJson?>? Counters { get; set; }

    public List<PackCounterSourceRefJson?>? CounterSources { get; set; }

    public List<PackCounterActionJson?>? CounterActions { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackRollTableJson
{
    public string? Key { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNameTextsJson?>? Localized { get; set; }

    public string? Dice { get; set; }

    public List<PackRollTableEntryJson?>? Entries { get; set; }

    public string? ClassIndex { get; set; }

    public string? SubclassIndex { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackRollTableEntryJson
{
    public int? From { get; set; }

    public int? To { get; set; }

    public string? Text { get; set; }

    public Dictionary<string, PackRollEntryTextsJson?>? Localized { get; set; }
}

internal sealed class PackTrinketJson
{
    public int? Roll { get; set; }

    public string? Item { get; set; }
}
