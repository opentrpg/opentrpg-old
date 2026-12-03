using System.Text.Json;
using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackBackgroundJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackBackgroundTextsJson?>? Localized { get; set; }

    public string? FeatureName { get; set; }

    public List<string?>? FeatureDescription { get; set; }

    public string? StartingEquipmentText { get; set; }

    public PackStartingEquipmentJson? StartingEquipment { get; set; }

    public PackOriginChoicesJson? Choices { get; set; }

    public PackPersonalityJson? Personality { get; set; }

    public List<PackBackgroundTableJson?>? OptionalTables { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackPersonalityJson
{
    public List<PackTableEntryJson?>? Traits { get; set; }

    public List<PackTableEntryJson?>? Ideals { get; set; }

    public List<PackTableEntryJson?>? Bonds { get; set; }

    public List<PackTableEntryJson?>? Flaws { get; set; }
}

[JsonConverter(typeof(PackTableEntryConverter))]
internal sealed class PackTableEntryJson
{
    public string? Text { get; set; }

    public Dictionary<string, PackEntryTextsJson?>? Localized { get; set; }

    public Dictionary<string, string?>? Tags { get; set; }

    public bool IsObject { get; set; }
}

internal sealed class PackBackgroundTableJson
{
    public string? Key { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNameTextsJson?>? Localized { get; set; }

    public List<PackTableEntryJson?>? Entries { get; set; }
}

internal sealed class PackStartingEquipmentJson
{
    public List<PackStartingItemJson?>? Fixed { get; set; }

    public List<PackStartingChoiceJson?>? Choices { get; set; }

    public JsonElement? Gold { get; set; }

    public int? FixedGoldCp { get; set; }
}

internal sealed class PackStartingItemJson
{
    public string? Item { get; set; }

    public int? Quantity { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNameTextsJson?>? Localized { get; set; }
}

internal sealed class PackStartingChoiceJson
{
    public string? Description { get; set; }

    public Dictionary<string, PackStartingChoiceTextsJson?>? Localized { get; set; }

    public int? Choose { get; set; }

    public List<PackStartingOptionJson?>? Options { get; set; }
}

internal sealed class PackStartingOptionJson
{
    public string? Label { get; set; }

    public Dictionary<string, PackLabelTextsJson?>? Localized { get; set; }

    public List<PackStartingItemJson?>? Items { get; set; }

    public string? Category { get; set; }

    public int? CategoryChoose { get; set; }

    public bool? ProficientOnly { get; set; }

    public List<PackCategoryPickJson?>? Categories { get; set; }
}

internal sealed class PackCategoryPickJson
{
    public string? Category { get; set; }

    public int? Choose { get; set; }

    public bool? ProficientOnly { get; set; }
}
