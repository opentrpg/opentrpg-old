using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record CharacterEntitiesDto(
    IReadOnlyList<CharacterEntityDto>? Entities,
    IReadOnlyList<EntityGrantDto>? Grants,
    EntityOccupancyDto? Occupancy);

public sealed class EntityViews(
    EntityPlanner planner,
    EntitySlotViews slotViews,
    EntityPermissions permissions,
    ICharacterEntityRepository entities,
    IDnd5eCharacterRepository characters,
    ICreatureCatalog creatures,
    IContentTextSource texts,
    Dnd5eSystem system)
{
    public async Task<CharacterEntitiesDto> ForCharacterAsync(Dnd5eCharacter character, CharacterSheet sheet, CancellationToken cancellationToken)
    {
        var grants = await planner.GrantsAsync(character, cancellationToken);
        var owned = await entities.ListByOwnersAsync([character.Id], cancellationToken);
        var dtos = new List<CharacterEntityDto>();
        foreach (var entity in owned)
        {
            dtos.Add(await BuildAsync(await planner.ViewAsync(entity, character, cancellationToken, sheet), cancellationToken));
        }

        EntityOccupancyDto? occupancy = null;
        if (await entities.GetOccupancyAsync(character.Id, cancellationToken) is { } seat)
        {
            var entity = await entities.GetAsync(seat.EntityId, cancellationToken);
            var dto = dtos.FirstOrDefault(d => d.Id == seat.EntityId)
                ?? (entity is null ? null : await BuildAsync(await planner.ViewAsync(entity, await planner.OwnerAsync(entity, cancellationToken), cancellationToken), cancellationToken));
            var cover = dto?.Seats.FirstOrDefault(s => s.Key == seat.SeatKey)?.CoverFromOutside ?? false;
            occupancy = dto is null ? null : new EntityOccupancyDto(
                dto.Id, dto.OwnerCharacterId, seat.SeatKey, seat.SeatIndex, Name(seat.Role), cover, cover ? Strings.CharEntityCoverText : null, dto)
            {
                AttackAbility = entity is not null && await planner.RuleAsync(entity, cancellationToken) is { } rule && seat.Role == SeatRole.Pilot
                    ? seat.AttackAbilityFor(rule, sheet.AbilityModifiers)
                    : null,
            };
        }

        var grantDtos = new List<EntityGrantDto>();
        var resolved = await texts.GetAsync(cancellationToken);
        foreach (var g in grants)
        {
            var name = resolved.Name(g.Rule.TextSource, g.Rule.Localized, g.Rule.Name);
            grantDtos.Add(new EntityGrantDto(g.Rule.Key, Name(g.Rule.Kind), name.Name, g.SourceIndex, owned.Any(e => e.EntityKey == g.Rule.Key))
            {
                OriginalName = name.OriginalName,
                Forms = await FormsAsync(g.Rule, cancellationToken),
            });
        }

        return new CharacterEntitiesDto(dtos.Count == 0 ? null : dtos, grantDtos.Count == 0 ? null : grantDtos, occupancy);
    }

    public async Task<CharacterEntityDto> BuildAsync(EntityView view, CancellationToken cancellationToken)
    {
        var entity = view.Entity;
        var rule = view.Rule;
        var resolved = await texts.GetAsync(cancellationToken);
        var name = rule is not null && entity.Name == rule.Name ? resolved.Name(rule.TextSource, rule.Localized, rule.Name) : new ResolvedName(entity.Name, null);
        var occupants = await entities.ListOccupantsAsync([entity.Id], cancellationToken);
        var names = new Dictionary<Guid, string>();
        foreach (var occupant in occupants)
        {
            names[occupant.CharacterId] = (await characters.GetWithDetailsAsync(occupant.CharacterId, cancellationToken))?.Name ?? string.Empty;
        }

        var seats = (rule?.SeatsOrSelf ?? []).Select(seat =>
        {
            var inSeat = occupants.Where(o => o.SeatKey == seat.Key).OrderBy(o => o.SeatIndex)
                .Select(o => new EntityOccupantDto(o.CharacterId, names[o.CharacterId], o.SeatKey, o.SeatIndex, Name(o.Role), seat.CoverFromOutside))
                .ToList();
            return new EntitySeatDto(
                seat.Key, Name(seat.Role), seat.Count, Math.Max(0, seat.Count - inSeat.Count), seat.Sizes, seat.FromLevel, seat.AvailableAt(view.OwnerLevel),
                seat.Enter.Cost, CostLabel(seat.Enter.Cost), seat.Exit.Cost, CostLabel(seat.Exit.Cost),
                seat.CoverFromOutside, seat.CoverFromOutside ? Strings.CharEntityCoverText : null, inSeat);
        }).ToList();
        var quick = rule?.Repairs.Quick;
        var replacement = rule?.Replacement is { } r
            && system.Currency.Denominations.FirstOrDefault(d => d.Code == r.Cost.Currency) is { } coin
            ? new EntityReplacementDto(r.Cost.Amount, r.Cost.Currency, r.Cost.Amount * coin.Value, system.Currency.Format(r.Cost.Amount * coin.Value), r.Text is null ? null : resolved.For(rule.TextSource, r.Localized).Text("text", r.Text))
            : null;
        var types = rule?.Types ?? [];
        var built = await slotViews.WithSlotsAsync(EntityRuleViews.WithRule(new CharacterEntityDto(
            entity.Id, entity.CharacterId, entity.EntityKey, Name(entity.Kind), name.Name, entity.SourceIndex, entity.FormIndex,
            entity.CurrentWithin(view.HitPointsMax), view.HitPointsMax, entity.TemporaryHitPoints, view.ArmorClass, rule?.StatBlock.Size,
            rule is null ? new Dictionary<string, int>() : entity.Speeds(rule), Name(entity.Status), entity.QuickRepair,
            StatusText(entity, quick), types, EntityRule.ExcludedFromHealing(types, null).Count > 0, seats,
            (rule?.SharedDamage ?? []).Select(s => new EntitySharedDamageDto(Name(s.Role), s.Fraction)).ToList(),
            new EntityRepairsDto(quick?.Time, quick?.SpeedFraction, quick is null ? null : string.Format(Strings.CharEntityQuickRepairLabel, quick.SpeedFraction),
                rule?.Repairs.ShortRest is not null, rule?.Repairs.ShortRest?.PerDie, rule?.Repairs.LongRest == EntityRule.FullRestore),
            replacement, rule is null), entity, rule, occupants.Any(o => o.Role == SeatRole.Pilot), resolved), entity, rule, cancellationToken);
        return built with
        {
            Permissions = await permissions.ForAsync(entity, rule, await planner.OwnerAsync(entity, cancellationToken), cancellationToken),
            OriginalName = name.OriginalName,
        };
    }

    public static string CostLabel(string cost) => cost switch
    {
        SeatCosts.HalfMovement => Strings.CharEntityCostHalfMovement,
        SeatCosts.Movement => Strings.CharEntityCostMovement,
        SeatCosts.Action => Strings.CharEntityCostAction,
        SeatCosts.Bonus => Strings.CharEntityCostBonus,
        SeatCosts.Reaction => Strings.CharEntityCostReaction,
        _ => Strings.CharEntityCostNone,
    };

    public static string Name<T>(T value)
        where T : struct, Enum
    {
        var text = value.ToString();
        return char.ToLowerInvariant(text[0]) + text[1..];
    }

    private async Task<IReadOnlyList<EntityFormChoiceDto>?> FormsAsync(EntityRule rule, CancellationToken cancellationToken)
    {
        if (rule.Kind != EntityKind.Form || rule.Forms is not { CreatureIndexes.Count: > 0 } forms)
        {
            return null;
        }

        var result = new List<EntityFormChoiceDto>();
        foreach (var index in forms.CreatureIndexes)
        {
            result.Add(new EntityFormChoiceDto(index, (await creatures.FindAsync(index, cancellationToken))?.Name ?? index));
        }

        return result;
    }

    private static string? StatusText(CharacterEntity entity, EntityQuickRepairRule? quick) => entity.Status switch
    {
        EntityStatus.Inactive when entity.QuickRepair && quick is not null => string.Format(Strings.CharEntityQuickRepairLabel, quick.SpeedFraction),
        EntityStatus.Inactive => Strings.CharEntityInactiveText,
        EntityStatus.Lost => Strings.CharEntityLostText,
        _ => null,
    };
}
