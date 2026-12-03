using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed class EntityDamage(
    EntityAccess access,
    EntityPlanner planner,
    EntityNotifier notifier,
    ICharacterEntityRepository entities,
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
            var result = rule is null
                ? new EntityDamageResult(entity.Id, request.Amount, entity.TakeDamage(request.Amount, now).Absorbed, entity.HitPointsCurrent, entity.Status, [])
                : SharedDamage.Apply(entity, rule, request.Amount, context.Occupants, now);
            outcome = new EntityDamageOutcomeDto(
                result.EntityId, result.Damage, result.Absorbed, result.HitPointsCurrent, EntityViews.Name(result.Status),
                result.Shares.Select(s => new EntityDamageShareDto(s.CharacterId, s.Amount, DamageOutcomeDto.From(s.CharacterId, s.Result))).ToList());
        }

        return new EntityDamageResultDto(await access.SaveAsync(context, cancellationToken), outcome);
    }

    public async Task<CharacterEntity?> SetPilotHitPointsAsync(Dnd5eCharacter character, int current, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var seat = await entities.GetOccupancyAsync(character.Id, cancellationToken);
        if (seat is not { Role: SeatRole.Pilot } || await entities.GetAsync(seat.EntityId, cancellationToken) is not { } entity)
        {
            return null;
        }

        var owner = entity.CharacterId == character.Id ? character : await planner.OwnerAsync(entity, cancellationToken);
        entity.SetHitPoints(current, null, (await planner.ViewAsync(entity, owner, cancellationToken)).HitPointsMax, now);
        return entity;
    }

    public Task NotifyAsync(CharacterEntity entity, Guid notified, CancellationToken cancellationToken) =>
        notifier.NotifyAsync(entity, [], notified, cancellationToken);

    public async Task<DamageResult> ApplyToCharacterAsync(Dnd5eCharacter character, int amount, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var seat = await entities.GetOccupancyAsync(character.Id, cancellationToken);
        var form = seat is null ? null : await entities.GetAsync(seat.EntityId, cancellationToken);
        return form is { IsForm: true } && form.CharacterId == character.Id
            ? await ApplyAsync(character, form, amount, now, cancellationToken)
            : character.ApplyDamage(amount, now);
    }

    private async Task<DamageResult> ApplyAsync(Dnd5eCharacter character, CharacterEntity form, int amount, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var result = character.ApplyDamage(amount, now, form);
        if (result.Form?.Reverted == true)
        {
            await notifier.RemoveFormAsync(form, cancellationToken);
        }

        return result;
    }
}
