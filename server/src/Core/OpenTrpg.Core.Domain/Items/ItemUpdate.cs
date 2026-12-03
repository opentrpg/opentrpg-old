namespace OpenTrpg.Core.Domain.Items;

public sealed record ItemUpdate
{
    public bool? Equipped { get; init; }

    public bool SetNotes { get; init; }

    public string? Notes { get; init; }

    public int? SortOrder { get; init; }

    public bool SetCharges { get; init; }

    public int? Charges { get; init; }
}

public sealed record ItemTraits(string? EquipProblem, Func<CharacterItem, string?> SlotOf);
