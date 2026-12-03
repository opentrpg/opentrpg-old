namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record MartialArtsRule(IReadOnlyDictionary<int, int> DieByLevel, IReadOnlyList<string> Weapons, bool SimpleMelee)
{
    public int? DieAt(int classLevel) =>
        DieByLevel.Where(e => e.Key <= classLevel).OrderByDescending(e => e.Key).Select(e => (int?)e.Value).FirstOrDefault();

    public bool Equals(MartialArtsRule? other) =>
        other is not null
        && SimpleMelee == other.SimpleMelee
        && DieByLevel.OrderBy(e => e.Key).SequenceEqual(other.DieByLevel.OrderBy(e => e.Key))
        && Weapons.SequenceEqual(other.Weapons, StringComparer.Ordinal);

    public override int GetHashCode() => HashCode.Combine(SimpleMelee, DieByLevel.Count, Weapons.Count);
}
