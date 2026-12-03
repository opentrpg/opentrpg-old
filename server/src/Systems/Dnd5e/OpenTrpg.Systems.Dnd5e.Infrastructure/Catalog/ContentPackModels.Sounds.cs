namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackSoundJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNameTextsJson?>? Localized { get; set; }

    public string? Data { get; set; }

    public string? Format { get; set; }

    public int? DurationMs { get; set; }

    public string? Attribution { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}
