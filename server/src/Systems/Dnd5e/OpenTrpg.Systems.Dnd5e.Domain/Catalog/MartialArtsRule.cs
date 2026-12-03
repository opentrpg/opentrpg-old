using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record MartialArtsRule(IReadOnlyDictionary<int, int> DieByLevel, IReadOnlyList<string> Weapons, bool SimpleMelee)
{
    public string? Scale { get; init; }

    public int? DieAt(IFormulaVariables variables) =>
        new ScaledTable<int>(DieByLevel, Scale).At(variables, ScaleVariables.ClassLevel)?.Value;

    public bool Equals(MartialArtsRule? other) =>
        other is not null
        && SimpleMelee == other.SimpleMelee
        && Scale == other.Scale
        && DieByLevel.OrderBy(e => e.Key).SequenceEqual(other.DieByLevel.OrderBy(e => e.Key))
        && Weapons.SequenceEqual(other.Weapons, StringComparer.Ordinal);

    public override int GetHashCode() => HashCode.Combine(SimpleMelee, DieByLevel.Count, Weapons.Count);
}
