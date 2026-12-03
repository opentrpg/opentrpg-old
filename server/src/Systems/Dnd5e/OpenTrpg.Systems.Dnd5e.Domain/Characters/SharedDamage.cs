using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record EntityDamageShare(Guid CharacterId, int Amount, DamageResult Result);

public sealed record EntityDamageResult(Guid EntityId, int Damage, int Absorbed, int HitPointsCurrent, EntityStatus Status, IReadOnlyList<EntityDamageShare> Shares);

public static class SharedDamage
{
    public static EntityDamageResult Apply(
        CharacterEntity entity,
        EntityRule rule,
        int amount,
        IReadOnlyList<(CharacterEntityOccupant Occupant, Dnd5eCharacter Character)> occupants,
        DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(entity);
        ArgumentNullException.ThrowIfNull(rule);
        ArgumentNullException.ThrowIfNull(occupants);
        var hit = entity.TakeDamage(amount, now);
        var shares = new List<EntityDamageShare>();
        foreach (var (occupant, character) in occupants.OrderBy(o => o.Occupant.SeatKey, StringComparer.Ordinal).ThenBy(o => o.Occupant.SeatIndex))
        {
            var share = rule.SharedDamage.Where(s => s.Role == occupant.Role).Sum(s => s.ShareOf(amount));
            if (share > 0)
            {
                shares.Add(new EntityDamageShare(character.Id, share, character.ApplyDamage(share, now)));
            }
        }

        return new EntityDamageResult(entity.Id, amount, hit.Absorbed, entity.HitPointsCurrent, entity.Status, shares);
    }
}
