using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed class EntityRepairs(
    EntityAccess access,
    EntityPlanner planner,
    ICharacterEntityRepository entities,
    ITransactionRepository transactions,
    ICreatureCatalog beasts,
    Dnd5eSystem system,
    IDateTimeProvider clock)
{
    public async Task<CharacterEntityDto> HitPointsAsync(Guid currentUserId, Guid ownerId, Guid entityId, EntityHitPointsRequest request, CancellationToken cancellationToken = default)
    {
        var actor = request.Kind switch
        {
            EntityHitPointsKinds.Set => EntityActor.Dm,
            EntityHitPointsKinds.Repair => EntityActor.OwnerOrDm,
            _ => EntityActor.OwnerOccupantOrDm,
        };
        var context = await access.LoadAsync(currentUserId, ownerId, entityId, actor, cancellationToken);
        var view = await planner.ViewAsync(context.Entity, context.Owner, cancellationToken);
        var now = clock.UtcNow;
        if (request.Kind == EntityHitPointsKinds.Set)
        {
            context.Entity.SetHitPoints(request.Current, request.Temporary, view.HitPointsMax, now);
            return await access.SaveAsync(context, cancellationToken);
        }

        if (request.Kind == EntityHitPointsKinds.Heal)
        {
            var types = (view.Rule?.Types ?? []).ToList();
            if (context.Entity.FormIndex is { } index && await beasts.FindAsync(index, cancellationToken) is { } creature)
            {
                types.Add(creature.Type);
            }

            var excluded = EntityRule.ExcludedFromHealing(types, request.Affects);
            if (excluded.Count > 0)
            {
                throw AppException.Conflict(string.Format(Strings.CharEntityHealingExcluded, await planner.ShownNameAsync(context.Entity, view.Rule, cancellationToken), string.Join(", ", excluded)));
            }
        }

        context.Entity.Restore(request.Delta ?? 0, view.HitPointsMax, now);
        return await access.SaveAsync(context, cancellationToken);
    }

    public async Task<CharacterEntityDto> QuickRepairAsync(Guid currentUserId, Guid ownerId, Guid entityId, CancellationToken cancellationToken = default)
    {
        var context = await access.LoadAsync(currentUserId, ownerId, entityId, EntityActor.OwnerOrDm, cancellationToken);
        var rule = await planner.RuleAsync(context.Entity, cancellationToken) ?? throw EntityPlanner.NoEntity();
        context.Entity.StartQuickRepair(rule, clock.UtcNow);
        return await access.SaveAsync(context, cancellationToken);
    }

    public async Task<CharacterEntityDto> LostAsync(Guid currentUserId, Guid ownerId, Guid entityId, CancellationToken cancellationToken = default)
    {
        var context = await access.LoadAsync(currentUserId, ownerId, entityId, EntityActor.OwnerOrDm, cancellationToken);
        context.Entity.MarkLost(clock.UtcNow);
        foreach (var (occupant, _) in context.Occupants)
        {
            entities.Remove(occupant);
        }

        return await access.SaveAsync(context, cancellationToken);
    }

    public async Task<CharacterEntityDto> ReplaceAsync(Guid currentUserId, Guid ownerId, Guid entityId, CancellationToken cancellationToken = default)
    {
        var context = await access.LoadAsync(currentUserId, ownerId, entityId, EntityActor.OwnerOrDm, cancellationToken);
        var view = await planner.ViewAsync(context.Entity, context.Owner, cancellationToken);
        var shown = await planner.ShownNameAsync(context.Entity, view.Rule, cancellationToken);
        var cost = view.Rule?.Replacement?.Cost ?? throw AppException.Conflict(string.Format(Strings.CharEntityNoReplacement, shown));
        var coin = system.Currency.Denominations.FirstOrDefault(d => d.Code == cost.Currency)
            ?? throw AppException.Conflict(string.Format(Strings.CharEntityNoReplacement, shown));
        var total = cost.Amount * coin.Value;
        var now = clock.UtcNow;
        context.Entity.Replace(view.HitPointsMax, now);
        EntitySlots.Release(context.Owner, context.Entity.ClearInstalled(now).Select(i => i.ItemId), now);
        if (total > 0)
        {
            var owner = context.Owner.Character;
            if (total > owner.Money)
            {
                throw AppException.Conflict(string.Format(Strings.CharEntityReplacementMoney, system.Currency.Format(total)));
            }

            owner.AdjustMoney(-total, now);
            transactions.Add(Transaction.Record(owner.CampaignId, null, owner.Id, currentUserId, TransactionType.Purchase, context.Entity.Name, 1, total, now));
        }

        return await access.SaveAsync(context, cancellationToken);
    }
}
