namespace OpenTrpg.Core.Domain.Items;

public sealed record ItemUpdate
{
    public bool? Equipped { get; init; }

    public bool? Attuned { get; init; }

    public Guid? ReplaceAttunedItemId { get; init; }

    public bool SetNotes { get; init; }

    public string? Notes { get; init; }

    public int? SortOrder { get; init; }

    public bool SetCharges { get; init; }

    public int? Charges { get; init; }
}

public sealed record ItemTraits(bool Equippable, bool RequiresAttunement);
