using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public enum EntityActor
{
    Dm,

    OwnerOrDm,

    OwnerOccupantOrDm,
}

public sealed record EntityContext(
    Dnd5eCharacter Owner,
    CharacterEntity Entity,
    IReadOnlyList<(CharacterEntityOccupant Occupant, Dnd5eCharacter Character)> Occupants,
    bool IsDm);

public sealed class EntityAccess(
    Dnd5eCharacterLoader loader,
    EntityPlanner planner,
    EntityViews views,
    EntityNotifier notifier,
    ICharacterEntityRepository entities,
    IDnd5eCharacterRepository characters,
    IUnitOfWork unitOfWork)
{
    public async Task<EntityContext> LoadAsync(Guid currentUserId, Guid ownerId, Guid entityId, EntityActor actor, CancellationToken cancellationToken)
    {
        var loaded = await loader.LoadAsync(ownerId, currentUserId, cancellationToken);
        var entity = await planner.RequireOwnedAsync(loaded.Character.Id, entityId, cancellationToken);
        var occupants = new List<(CharacterEntityOccupant, Dnd5eCharacter)>();
        foreach (var occupant in await entities.ListOccupantsAsync([entity.Id], cancellationToken))
        {
            if (await characters.GetWithDetailsAsync(occupant.CharacterId, cancellationToken) is { } character)
            {
                occupants.Add((occupant, character));
            }
        }

        var owner = loaded.Character.IsOwnedBy(currentUserId);
        var allowed = loaded.IsDm || actor switch
        {
            EntityActor.OwnerOrDm => owner,
            EntityActor.OwnerOccupantOrDm => owner || occupants.Any(o => o.Item2.IsOwnedBy(currentUserId)),
            _ => false,
        };
        if (!allowed)
        {
            throw AppException.Forbidden(actor == EntityActor.Dm ? Strings.CharEntityDmOnly : Strings.CharEntityOwnerOnly);
        }

        return new EntityContext(loaded.Character, entity, occupants, loaded.IsDm);
    }

    public async Task<CharacterEntityDto> SaveAsync(EntityContext context, CancellationToken cancellationToken, IEnumerable<Guid>? extra = null)
    {
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.NotifyAsync(context.Entity, (extra ?? []).Concat(context.Occupants.Select(o => o.Character.Id)), null, cancellationToken);
        return await views.BuildAsync(await planner.ViewAsync(context.Entity, context.Owner, cancellationToken), cancellationToken);
    }
}
