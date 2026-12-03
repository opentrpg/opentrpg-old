using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed class EntitySeating(
    CharacterTracker tracker,
    EntityPlanner planner,
    EntityNotifier notifier,
    ICharacterEntityRepository entities,
    ICreatureCatalog beasts,
    IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> CreateAsync(Guid currentUserId, Guid characterId, CreateEntityRequest request, CancellationToken cancellationToken = default)
    {
        var owner = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var grant = await GrantAsync(owner, request.Key, EntityKind.Vehicle, cancellationToken);
        if ((await entities.ListByOwnersAsync([owner.Id], cancellationToken)).Any(e => e.EntityKey == grant.Rule.Key))
        {
            throw AppException.Conflict(Strings.CharEntityAlreadyCreated);
        }

        var max = planner.MaxHitPoints(grant.Rule, owner, await tracker.SheetAsync(owner, cancellationToken), grant.OwnerLevel);
        entities.Add(CharacterEntity.CreateVehicle(owner.CampaignId, owner.Id, grant.Rule, grant.SourceIndex, request.Name, max, clock.UtcNow));
        return await tracker.SaveAsync(owner, cancellationToken);
    }

    public async Task<SeatMoveResultDto> EnterFormAsync(Guid currentUserId, Guid characterId, string key, EnterFormRequest request, CancellationToken cancellationToken = default)
    {
        var owner = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var grant = await GrantAsync(owner, key, EntityKind.Form, cancellationToken);
        await EnsureOutsideAsync(owner.Id, cancellationToken);
        var creatures = grant.Rule.Forms?.CreatureIndexes ?? [];
        var index = request.FormIndex?.Trim().ToLowerInvariant();
        if (string.IsNullOrEmpty(index) && creatures.Count > 1)
        {
            throw AppException.Validation("formIndex", Strings.CharEntityFormRequired);
        }

        index = string.IsNullOrEmpty(index) && creatures.Count == 1 ? creatures[0] : index;
        var creature = string.IsNullOrEmpty(index) ? null : await beasts.FindAsync(index, cancellationToken);
        if ((index is { Length: > 0 } && (creature is null || (creatures.Count > 0 && !creatures.Contains(creature.Index))))
            || (creature is null && creatures.Count > 0))
        {
            throw AppException.Validation("formIndex", Strings.CharEntityFormUnknown);
        }

        var now = clock.UtcNow;
        var max = creature?.HitPoints ?? planner.MaxHitPoints(grant.Rule, owner, await tracker.SheetAsync(owner, cancellationToken), grant.OwnerLevel);
        var form = CharacterEntity.CreateForm(owner.CampaignId, owner.Id, grant.Rule, grant.SourceIndex, creature?.Index, request.Name ?? creature?.Name, max, now);
        entities.Add(form);
        entities.Add(CharacterEntityOccupant.Seat(form.Id, owner.Id, grant.Rule.Seat(EntityRule.SelfSeat)!, 0, now));
        return new SeatMoveResultDto(await tracker.SaveAsync(owner, cancellationToken), SeatCosts.None, EntityViews.CostLabel(SeatCosts.None));
    }

    public async Task<SeatMoveResultDto> EnterSeatAsync(Guid currentUserId, Guid characterId, Guid entityId, string seatKey, CancellationToken cancellationToken = default)
    {
        var occupant = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var entity = await entities.GetAsync(entityId, cancellationToken);
        if (entity is null || entity.CampaignId != occupant.CampaignId || entity.IsForm)
        {
            throw EntityPlanner.NoEntity();
        }

        if (entity.Status == EntityStatus.Lost)
        {
            throw AppException.Conflict(string.Format(Strings.CharEntityLostCannotEnter, await planner.ShownNameAsync(entity, await planner.RuleAsync(entity, cancellationToken), cancellationToken)));
        }

        await EnsureOutsideAsync(occupant.Id, cancellationToken);
        var view = await planner.ViewAsync(entity, await planner.OwnerAsync(entity, cancellationToken), cancellationToken);
        var seat = view.Rule?.Seat(seatKey) ?? throw AppException.NotFound(Strings.CharEntitySeatUnknown);
        if (view.Rule is { BlocksEntering: true })
        {
            throw AppException.Conflict(string.Format(Strings.CharEntityEnteringBlocked, await planner.ShownNameAsync(entity, view.Rule, cancellationToken)));
        }

        if (!seat.AvailableAt(view.OwnerLevel))
        {
            throw AppException.Conflict(string.Format(Strings.CharEntitySeatFromLevel, seat.FromLevel));
        }

        var free = CharacterEntityOccupant.FreeIndex(seat, await entities.ListOccupantsAsync([entity.Id], cancellationToken));
        if (free < 0)
        {
            throw AppException.Conflict(Strings.CharEntitySeatFull);
        }

        var size = (await tracker.SheetAsync(occupant, cancellationToken)).Size;
        if (!seat.AllowsSize(size))
        {
            throw AppException.Conflict(string.Format(Strings.CharEntitySeatSize, size));
        }

        entities.Add(CharacterEntityOccupant.Seat(entity.Id, occupant.Id, seat, free, clock.UtcNow));
        var detail = await tracker.SaveAsync(occupant, cancellationToken);
        await notifier.NotifyAsync(entity, [], occupant.Id, cancellationToken);
        return new SeatMoveResultDto(detail, seat.Enter.Cost, EntityViews.CostLabel(seat.Enter.Cost));
    }

    public async Task<SeatMoveResultDto> ExitAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var occupant = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var seat = await entities.GetOccupancyAsync(occupant.Id, cancellationToken) ?? throw AppException.Conflict(Strings.CharEntityNotInside);
        var entity = await entities.GetAsync(seat.EntityId, cancellationToken) ?? throw EntityPlanner.NoEntity();
        var cost = entity.IsForm ? SeatCosts.None : (await planner.RuleAsync(entity, cancellationToken))?.Seat(seat.SeatKey)?.Exit.Cost ?? SeatCosts.None;
        await RemoveAsync(entity, seat, cancellationToken);
        var detail = await tracker.SaveAsync(occupant, cancellationToken);
        await notifier.NotifyAsync(entity, [], occupant.Id, cancellationToken);
        return new SeatMoveResultDto(detail, cost, EntityViews.CostLabel(cost));
    }

    public async Task<CharacterDetailDto> UnseatAsync(Guid currentUserId, Guid characterId, Guid entityId, UnseatRequest request, CancellationToken cancellationToken = default)
    {
        var owner = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var entity = await planner.RequireOwnedAsync(owner.Id, entityId, cancellationToken);
        var seat = (await entities.ListOccupantsAsync([entity.Id], cancellationToken)).FirstOrDefault(o => o.CharacterId == request.CharacterId)
            ?? throw AppException.NotFound(Strings.CharEntityNotInside);
        await RemoveAsync(entity, seat, cancellationToken);
        var detail = await tracker.SaveAsync(owner, cancellationToken);
        await notifier.NotifyAsync(entity, [seat.CharacterId], owner.Id, cancellationToken);
        return detail;
    }

    private async Task RemoveAsync(CharacterEntity entity, CharacterEntityOccupant seat, CancellationToken cancellationToken)
    {
        if (entity.IsForm)
        {
            await notifier.RemoveFormAsync(entity, cancellationToken);
            return;
        }

        entities.Remove(seat);
    }

    private async Task EnsureOutsideAsync(Guid characterId, CancellationToken cancellationToken)
    {
        if (await entities.GetOccupancyAsync(characterId, cancellationToken) is not null)
        {
            throw AppException.Conflict(Strings.CharEntityAlreadyInside);
        }
    }

    private async Task<EntityGrant> GrantAsync(Dnd5eCharacter owner, string key, EntityKind kind, CancellationToken cancellationToken) =>
        (await planner.GrantsAsync(owner, cancellationToken)).FirstOrDefault(g => g.Rule.Key == key.Trim() && g.Rule.Kind == kind)
            ?? throw AppException.Conflict(string.Format(Strings.CharEntityNoGrant, key));
}
