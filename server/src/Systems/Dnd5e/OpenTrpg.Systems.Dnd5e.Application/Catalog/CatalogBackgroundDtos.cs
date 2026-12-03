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
            ? new BackgroundPersonalityDto(p.Traits, p.Ideals.Select(i => new BackgroundIdealDto(i.Text, i.Alignment)).ToList(), p.Bonds, p.Flaws)
            : null,
        OptionalTables = b.OptionalTables.Select(t => new BackgroundTableDto(t.Key, t.Name, t.Entries)).ToList(),
        Provenance = CatalogProvenance.Parse(b.ProvenanceJson),
    };
}

public sealed record BackgroundIdealDto(string Text, string? Alignment);

public sealed record BackgroundPersonalityDto(
    IReadOnlyList<string> Traits,
    IReadOnlyList<BackgroundIdealDto> Ideals,
    IReadOnlyList<string> Bonds,
    IReadOnlyList<string> Flaws);

public sealed record BackgroundTableDto(string Key, string Name, IReadOnlyList<string> Entries);
