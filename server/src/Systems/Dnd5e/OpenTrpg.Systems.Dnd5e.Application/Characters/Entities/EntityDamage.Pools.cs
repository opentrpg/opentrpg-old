using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record EntityPool(EntityView View, CharacterEntityOccupant Seat);

public sealed partial class EntityDamage
{
    public async Task<EntityPool?> PoolAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        var seat = await entities.GetOccupancyAsync(character.Id, cancellationToken);
        if (seat is null || await entities.GetAsync(seat.EntityId, cancellationToken) is not { } entity)
        {
            return null;
        }

        var owner = entity.CharacterId == character.Id ? character : await planner.OwnerAsync(entity, cancellationToken);
        var view = await planner.ViewAsync(entity, owner, cancellationToken);
        var seatRule = view.Rule?.Seat(seat.SeatKey);
        return view.Rule is { } rule && seatRule is not null && EntityInside.For(rule, seatRule).Merge.HitPoints == EntityMergeValues.Entity
            ? new EntityPool(view, seat)
            : null;
    }

    public async Task<EntityDamageOutcomeDto?> ChangeAsync(
        Dnd5eCharacter character,
        Guid entityId,
        int? delta,
        int? current,
        int? temporary,
        DateTimeOffset now,
        CancellationToken cancellationToken)
    {
        var seat = await entities.GetOccupancyAsync(character.Id, cancellationToken);
        var entity = seat?.EntityId == entityId ? await entities.GetAsync(entityId, cancellationToken) : null;
        if (entity is null)
        {
            throw AppException.Validation("entityId", Strings.CharEntityNotOccupied);
        }

        var owner = entity.CharacterId == character.Id ? character : await planner.OwnerAsync(entity, cancellationToken);
        var view = await planner.ViewAsync(entity, owner, cancellationToken);
        if (current is not null || temporary is not null)
        {
            entity.SetHitPoints(current is { } c ? Math.Min(c, view.HitPointsMax) : null, temporary, view.HitPointsMax, now);
        }

        EntityDamageOutcomeDto? outcome = null;
        switch (delta)
        {
            case > 0 and var healing:
                entity.Restore(healing, view.HitPointsMax, now);
                break;
            case < 0 and var taken when entity.IsForm:
                var result = await ApplyAsync(owner, entity, -taken, now, cancellationToken);
                outcome = new EntityDamageOutcomeDto(
                    entity.Id, -taken, result.Form!.Absorbed, result.Form.HitPointsCurrent, EntityViews.Name(entity.Status),
                    [new EntityDamageShareDto(owner.Id, result.Form.Overflow, DamageOutcomeDto.From(owner.Id, result))]);
                break;
            case < 0 and var taken:
                var occupants = await OccupantsAsync(entity, cancellationToken);
                outcome = Vehicle(entity, view.Rule, -taken, occupants, now);
                await RaiseSharesAsync(outcome, occupants, now, cancellationToken);
                break;
        }

        await notifier.NotifyAsync(entity, [], null, cancellationToken);
        return outcome;
    }

    public async Task<bool> HealPoolAsync(Dnd5eCharacter character, int amount, DateTimeOffset now, CancellationToken cancellationToken)
    {
        if (await PoolAsync(character, cancellationToken) is not { } pool)
        {
            return false;
        }

        pool.View.Entity.Restore(amount, pool.View.HitPointsMax, now);
        await notifier.NotifyAsync(pool.View.Entity, [], null, cancellationToken);
        return true;
    }

    private async Task<List<(CharacterEntityOccupant, Dnd5eCharacter)>> OccupantsAsync(CharacterEntity entity, CancellationToken cancellationToken)
    {
        var result = new List<(CharacterEntityOccupant, Dnd5eCharacter)>();
        foreach (var occupant in await entities.ListOccupantsAsync([entity.Id], cancellationToken))
        {
            if (await characters.GetWithDetailsAsync(occupant.CharacterId, cancellationToken) is { } character)
            {
                result.Add((occupant, character));
            }
        }

        return result;
    }

    private static EntityDamageOutcomeDto Vehicle(
        CharacterEntity entity,
        EntityRule? rule,
        int amount,
        IReadOnlyList<(CharacterEntityOccupant Occupant, Dnd5eCharacter Character)> occupants,
        DateTimeOffset now)
    {
        var result = rule is null
            ? new EntityDamageResult(entity.Id, amount, entity.TakeDamage(amount, now).Absorbed, entity.HitPointsCurrent, entity.Status, [])
            : SharedDamage.Apply(entity, rule, amount, occupants, now);
        return new EntityDamageOutcomeDto(
            result.EntityId, result.Damage, result.Absorbed, result.HitPointsCurrent, EntityViews.Name(result.Status),
            [.. result.Shares.Select(s => new EntityDamageShareDto(s.CharacterId, s.Amount, DamageOutcomeDto.From(s.CharacterId, s.Result)))]);
    }
}
