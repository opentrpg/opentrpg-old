using System.Text.Json;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;


namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record BackgroundDto(
    string Index,
    string Name,
    string FeatureName,
    IReadOnlyList<string> FeatureDescription,
    IReadOnlyList<string> SkillProficiencies,
    string StartingEquipmentText,
    StartingEquipmentDto? StartingEquipment,
    string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public RaceChoicesDto? Choices { get; init; }

    public IReadOnlyList<string> ToolProficiencies { get; init; } = [];

    public BackgroundPersonalityDto? Personality { get; init; }

    public IReadOnlyList<BackgroundTableDto> OptionalTables { get; init; } = [];

    public static BackgroundDto From(BackgroundDefinition b, StartingEquipmentDto? startingEquipment) => new(
        b.Index, b.Name, b.FeatureName, b.FeatureDescription, b.SkillProficiencies, b.StartingEquipmentText, startingEquipment, b.Source)
    {
        Choices = RaceChoicesDto.From(b.Choices),
        ToolProficiencies = b.Choices.Tools is { From.Count: > 0 } tools && tools.Choose >= tools.From.Count
            ? tools.From.Select(o => o.Index).ToList()
            : [],
        Personality = b.Personality is { } p
            ? new BackgroundPersonalityDto(BackgroundTableEntryDto.From(p.Traits), BackgroundTableEntryDto.From(p.Ideals), BackgroundTableEntryDto.From(p.Bonds), BackgroundTableEntryDto.From(p.Flaws))
            : null,
        OptionalTables = b.OptionalTables.Select(t => new BackgroundTableDto(t.Key, t.Name, BackgroundTableEntryDto.From(t.Entries))).ToList(),
        Provenance = CatalogProvenance.Parse(b.ProvenanceJson),
    };
}

public sealed record BackgroundTableEntryDto(string Text, IReadOnlyDictionary<string, string> Tags)
{
    public static IReadOnlyList<BackgroundTableEntryDto> From(IReadOnlyList<BackgroundTableEntry> entries) =>
        entries.Select(e => new BackgroundTableEntryDto(e.Text, new SortedDictionary<string, string>(e.Tags.ToDictionary(), StringComparer.Ordinal))).ToList();
}

public sealed record BackgroundPersonalityDto(
    IReadOnlyList<BackgroundTableEntryDto> Traits,
    IReadOnlyList<BackgroundTableEntryDto> Ideals,
    IReadOnlyList<BackgroundTableEntryDto> Bonds,
    IReadOnlyList<BackgroundTableEntryDto> Flaws);

public sealed record BackgroundTableDto(string Key, string Name, IReadOnlyList<BackgroundTableEntryDto> Entries);
