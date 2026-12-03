using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed class CharacterEntityOccupant : EntityBase
{
    private CharacterEntityOccupant()
    {
    }

    public Guid EntityId { get; private set; }

    public Guid CharacterId { get; private set; }

    public string SeatKey { get; private set; } = string.Empty;

    public int SeatIndex { get; private set; }

    public SeatRole Role { get; private set; }

    public DateTimeOffset EnteredAt { get; private set; }

    public string? AttackAbility { get; private set; }

    public static string? DefaultAttackAbility(EntityRule rule, IReadOnlyDictionary<string, int> pilotModifiers)
    {
        ArgumentNullException.ThrowIfNull(rule);
        ArgumentNullException.ThrowIfNull(pilotModifiers);
        return (rule.Control?.AttackAbility?.Choose ?? [])
            .Select((ability, order) => (ability, order))
            .OrderByDescending(a => pilotModifiers.GetValueOrDefault(a.ability))
            .ThenBy(a => a.order)
            .Select(a => a.ability)
            .FirstOrDefault();
    }

    public string? AttackAbilityFor(EntityRule rule, IReadOnlyDictionary<string, int> pilotModifiers)
    {
        ArgumentNullException.ThrowIfNull(rule);
        return AttackAbility is { } chosen && (rule.Control?.AttackAbility?.Choose ?? []).Contains(chosen, StringComparer.Ordinal)
            ? chosen
            : DefaultAttackAbility(rule, pilotModifiers);
    }

    public void ChooseAttackAbility(EntityRule rule, string ability)
    {
        ArgumentNullException.ThrowIfNull(rule);
        var choices = rule.Control?.AttackAbility?.Choose ?? [];
        if (Role != SeatRole.Pilot)
        {
            throw DomainException.Conflict(Strings.SheetEntityNotPilot);
        }

        if (!choices.Contains(ability, StringComparer.Ordinal))
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetEntityAttackAbilityUnknown, string.Join(", ", choices)));
        }

        AttackAbility = ability;
    }

    public static CharacterEntityOccupant Seat(Guid entityId, Guid characterId, EntitySeatRule seat, int seatIndex, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(seat);
        return new CharacterEntityOccupant
        {
            Id = Guid.NewGuid(),
            EntityId = entityId,
            CharacterId = characterId,
            SeatKey = seat.Key,
            SeatIndex = seatIndex,
            Role = seat.Role,
            EnteredAt = now,
            CreatedAt = now,
        };
    }

    public static int FreeIndex(EntitySeatRule seat, IEnumerable<CharacterEntityOccupant> occupants)
    {
        ArgumentNullException.ThrowIfNull(seat);
        var taken = occupants.Where(o => o.SeatKey == seat.Key).Select(o => o.SeatIndex).ToHashSet();
        return Enumerable.Range(0, Math.Max(0, seat.Count)).Where(i => !taken.Contains(i)).DefaultIfEmpty(-1).First();
    }
}
