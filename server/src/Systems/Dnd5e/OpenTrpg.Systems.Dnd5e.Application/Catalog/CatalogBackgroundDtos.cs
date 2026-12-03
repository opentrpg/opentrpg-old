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
    string StartingEquipmentText,
    StartingEquipmentDto? StartingEquipment,
    string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public RaceChoicesDto? Choices { get; init; }

    public BackgroundPersonalityDto? Personality { get; init; }

    public IReadOnlyList<BackgroundTableDto> OptionalTables { get; init; } = [];

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static BackgroundDto From(BackgroundDefinition b, StartingEquipmentDto? startingEquipment, ContentTexts texts)
    {
        var t = texts.For(b.Source, b.LocalizedJson);
        return new(
            b.Index, t.Text("name", b.Name), t.Text("featureName", b.FeatureName), t.Paragraphs("featureDescription", b.FeatureDescription),
            t.Text("startingEquipmentText", b.StartingEquipmentText), startingEquipment, b.Source)
        {
            Choices = RaceChoicesDto.From(b.Choices),
            Personality = b.Personality is { } p
                ? new BackgroundPersonalityDto(BackgroundTableEntryDto.From(p.Traits), BackgroundTableEntryDto.From(p.Ideals), BackgroundTableEntryDto.From(p.Bonds), BackgroundTableEntryDto.From(p.Flaws))
                : null,
            OptionalTables = b.OptionalTables.Select(o => new BackgroundTableDto(o.Key, o.Name, BackgroundTableEntryDto.From(o.Entries))).ToList(),
            Provenance = CatalogProvenance.Parse(b.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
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
