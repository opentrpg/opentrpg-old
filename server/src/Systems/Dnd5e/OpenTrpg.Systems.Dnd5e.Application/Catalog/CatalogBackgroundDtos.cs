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

    public static BackgroundDto From(BackgroundDefinition b, StartingEquipmentDto? startingEquipment, ContentTexts texts, Func<string, OriginOption, string>? names = null)
    {
        var t = texts.For(b.Source, b.LocalizedJson);
        IReadOnlyList<BackgroundTableEntryDto> Entries(IReadOnlyList<BackgroundTableEntry> entries) => BackgroundTableEntryDto.From(entries, texts, b.Source);
        return new(
            b.Index, t.Text("name", b.Name), t.Text("featureName", b.FeatureName), t.Paragraphs("featureDescription", b.FeatureDescription),
            t.Text("startingEquipmentText", b.StartingEquipmentText), startingEquipment, b.Source)
        {
            Choices = RaceChoicesDto.From(b.Choices, texts, b.Source, names),
            Personality = b.Personality is { } p
                ? new BackgroundPersonalityDto(Entries(p.Traits), Entries(p.Ideals), Entries(p.Bonds), Entries(p.Flaws))
                : null,
            OptionalTables = [.. b.OptionalTables.Select(o => (Table: o, Name: texts.Name(b.Source, o.Localized, o.Name)))
                .Select(o => new BackgroundTableDto(o.Table.Key, o.Name.Name, Entries(o.Table.Entries)) { OriginalName = o.Name.OriginalName })],
            Provenance = CatalogProvenance.Parse(b.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
}

public sealed record BackgroundTableEntryDto(string Text, IReadOnlyDictionary<string, string> Tags)
{
    public static IReadOnlyList<BackgroundTableEntryDto> From(IReadOnlyList<BackgroundTableEntry> entries, ContentTexts texts, string? source) =>
        entries.Select(e => new BackgroundTableEntryDto(
            texts.For(source, e.Localized).Text("text", e.Text),
            new SortedDictionary<string, string>(e.Tags.ToDictionary(), StringComparer.Ordinal))).ToList();
}

public sealed record BackgroundPersonalityDto(
    IReadOnlyList<BackgroundTableEntryDto> Traits,
    IReadOnlyList<BackgroundTableEntryDto> Ideals,
    IReadOnlyList<BackgroundTableEntryDto> Bonds,
    IReadOnlyList<BackgroundTableEntryDto> Flaws);

public sealed record BackgroundTableDto(string Key, string Name, IReadOnlyList<BackgroundTableEntryDto> Entries)
{
    public string? OriginalName { get; init; }
}
