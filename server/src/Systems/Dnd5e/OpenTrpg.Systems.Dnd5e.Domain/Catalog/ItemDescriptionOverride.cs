namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class ItemDescriptionOverride
{
    public required string Source { get; init; }

    public required string ItemIndex { get; init; }

    public required IReadOnlyList<string> Description { get; init; }

    public IReadOnlyList<string> OriginalDescription { get; set; } = [];

    public DateTimeOffset ImportedAt { get; set; }
}
