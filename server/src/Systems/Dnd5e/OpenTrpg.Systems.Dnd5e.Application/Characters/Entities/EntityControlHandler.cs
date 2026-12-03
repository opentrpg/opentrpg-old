using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record EntityAttackAbilityRequest(string Ability);

public sealed record EntityOrderRequest(string Order, int? Distance = null);

public sealed class EntityAttackAbilityRequestValidator : AbstractValidator<EntityAttackAbilityRequest>
{
    public EntityAttackAbilityRequestValidator() =>
        RuleFor(x => x.Ability).Must(a => a is not null && Abilities.IsValid(a)).WithMessage(_ => Strings.CharEntityAbilityInvalid);
}

public sealed class EntityOrderRequestValidator : AbstractValidator<EntityOrderRequest>
{
    public EntityOrderRequestValidator()
    {
        RuleFor(x => x.Order).Must(o => EntityControlValues.Orders.Contains(o))
            .WithMessage(_ => string.Format(Strings.CharEntityOrderInvalid, string.Join(", ", EntityControlValues.Orders)));
        RuleFor(x => x.Distance).InclusiveBetween(0, EntityControlValues.MaxFollowDistance)
            .WithMessage(_ => string.Format(Strings.CharEntityOrderDistanceRange, EntityControlValues.MaxFollowDistance));
    }
}

public sealed class EntityControlHandler(
    CharacterTracker tracker,
    EntityAccess access,
    EntityPlanner planner,
    EntityNotifier notifier,
    ICharacterEntityRepository entities,
    IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> AttackAbilityAsync(Guid currentUserId, Guid characterId, EntityAttackAbilityRequest request, CancellationToken cancellationToken = default)
    {
        var occupant = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var seat = await entities.GetOccupancyAsync(occupant.Id, cancellationToken) ?? throw AppException.Conflict(Strings.CharEntityNotInside);
        var entity = await entities.GetAsync(seat.EntityId, cancellationToken) ?? throw EntityPlanner.NoEntity();
        var rule = await planner.RuleAsync(entity, cancellationToken) ?? throw EntityPlanner.NoEntity();
        seat.ChooseAttackAbility(rule, request.Ability);
        var detail = await tracker.SaveAsync(occupant, cancellationToken);
        await notifier.NotifyAsync(entity, [], occupant.Id, cancellationToken);
        return detail;
    }

    public async Task<CharacterEntityDto> OrderAsync(Guid currentUserId, Guid ownerId, Guid entityId, EntityOrderRequest request, CancellationToken cancellationToken = default)
    {
        var context = await access.LoadAsync(currentUserId, ownerId, entityId, EntityActor.OwnerOrDm, cancellationToken);
        var rule = await planner.RuleAsync(context.Entity, cancellationToken) ?? throw EntityPlanner.NoEntity();
        context.Entity.SetOrder(rule, request.Order, request.Distance, clock.UtcNow);
        return await access.SaveAsync(context, cancellationToken);
    }
}
