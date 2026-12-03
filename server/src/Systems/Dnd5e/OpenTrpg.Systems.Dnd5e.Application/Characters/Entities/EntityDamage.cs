using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed partial class EntityDamage(
    EntityAccess access,
    EntityPlanner planner,
    EntityNotifier notifier,
    ICharacterEntityRepository entities,
    IDnd5eCharacterRepository characters,
    CounterEvents counters,
    IDateTimeProvider clock)
{
    public async Task<EntityDamageResultDto> DamageAsync(Guid currentUserId, Guid ownerId, Guid entityId, EntityDamageRequest request, CancellationToken cancellationToken = default)
    {
        var context = await access.LoadAsync(currentUserId, ownerId, entityId, EntityActor.OwnerOccupantOrDm, cancellationToken);
        var entity = context.Entity;
        var now = clock.UtcNow;
        EntityDamageOutcomeDto outcome;
        if (entity.IsForm)
        {
            var result = await ApplyAsync(context.Owner, entity, request.Amount, now, cancellationToken);
            var form = result.Form!;
            outcome = new EntityDamageOutcomeDto(
                entity.Id, request.Amount, form.Absorbed, form.HitPointsCurrent, EntityViews.Name(entity.Status),
                [new EntityDamageShareDto(context.Owner.Id, form.Overflow, DamageOutcomeDto.From(context.Owner.Id, result))]);
        }
        else
        {
            var rule = await planner.RuleAsync(entity, cancellationToken);
            outcome = Vehicle(entity, rule, request.Amount, context.Occupants, now);
            await RaiseSharesAsync(outcome, context.Occupants, now, cancellationToken);
        }

        return new EntityDamageResultDto(await access.SaveAsync(context, cancellationToken), outcome);
    }

    public async Task<CharacterEntity?> SetPilotHitPointsAsync(Dnd5eCharacter character, int current, DateTimeOffset now, CancellationToken cancellationToken)
    {
        if (await PoolAsync(character, cancellationToken) is not { } pool)
        {
            return null;
        }

        pool.View.Entity.SetHitPoints(current, null, pool.View.HitPointsMax, now);
        return pool.View.Entity;
    }

    public Task NotifyAsync(CharacterEntity entity, Guid notified, CancellationToken cancellationToken) =>
        notifier.NotifyAsync(entity, [], notified, cancellationToken);

    public async Task<DamageResult> ApplyToCharacterAsync(Dnd5eCharacter character, int amount, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var seat = await entities.GetOccupancyAsync(character.Id, cancellationToken);
        var form = seat is null ? null : await entities.GetAsync(seat.EntityId, cancellationToken);
        if (form is { IsForm: true } && form.CharacterId == character.Id)
        {
            return await ApplyAsync(character, form, amount, now, cancellationToken);
        }

        var result = character.ApplyDamage(amount, now);
        await counters.RaiseAsync(character, CounterEventKind.DamageTaken, amount, now, cancellationToken);
        return result;
    }

    private async Task<DamageResult> ApplyAsync(Dnd5eCharacter character, CharacterEntity form, int amount, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var result = character.ApplyDamage(amount, now, form);
        await counters.RaiseAsync(character, CounterEventKind.DamageTaken, amount, now, cancellationToken);
        if (result.Form?.Reverted == true)
        {
            await notifier.RemoveFormAsync(form, cancellationToken);
        }

        return result;
    }

    private async Task RaiseSharesAsync(
        EntityDamageOutcomeDto outcome,
        IReadOnlyList<(CharacterEntityOccupant Occupant, Dnd5eCharacter Character)> occupants,
        DateTimeOffset now,
        CancellationToken cancellationToken)
    {
        foreach (var share in outcome.Shares.Where(s => s.Amount > 0))
        {
            if (occupants.FirstOrDefault(o => o.Character.Id == share.CharacterId).Character is { } character)
            {
                await counters.RaiseAsync(character, CounterEventKind.DamageTaken, share.Amount, now, cancellationToken);
            }
        }
    }
}
