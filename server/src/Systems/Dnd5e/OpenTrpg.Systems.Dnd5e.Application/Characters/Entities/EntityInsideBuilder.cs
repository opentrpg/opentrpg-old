using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record InsideContext(CharacterEntityOccupant Seat, EntitySeatRule SeatRule, EntityView View, EntityRule Rule, EntityInside Inside, EntityBlock Block)
{
    public IReadOnlyList<InstalledWeapon> Installed { get; init; } = [];

    public string? ControlText { get; init; }

    public Func<string, string> PropertyName { get; init; } = property => property;

    public bool Pilots => Seat.Role == SeatRole.Pilot;

    public bool PoolIsEntity => Inside.Merge.HitPoints == EntityMergeValues.Entity;
}

public sealed class EntityInsideBuilder(
    EntityPlanner planner, ICharacterEntityRepository entities, ICreatureCatalog beasts, EntityInstalledItems installed, ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<InsideContext?> ForAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(character);
        var seat = await entities.GetOccupancyAsync(character.Id, cancellationToken);
        var entity = seat is null ? null : await entities.GetAsync(seat.EntityId, cancellationToken);
        if (seat is null || entity is null)
        {
            return null;
        }

        var owner = entity.CharacterId == character.Id ? character : await planner.OwnerAsync(entity, cancellationToken);
        var view = await planner.ViewAsync(entity, owner, cancellationToken);
        if (view.Rule is not { } rule || rule.Seat(seat.SeatKey) is not { } seatRule)
        {
            return null;
        }

        var resolved = await texts.GetAsync(cancellationToken);
        return new InsideContext(seat, seatRule, view, rule, EntityInside.For(rule, seatRule), await BlockAsync(view, rule, cancellationToken))
        {
            Installed = seat.Role == SeatRole.Pilot ? await installed.LoadAsync(entity, rule, owner, cancellationToken) : [],
            ControlText = rule.Control is { Text: { } text } control ? resolved.For(rule.TextSource, control.Localized).Text("text", text) : null,
            PropertyName = await EntityPropertyNames.LoadAsync(catalog, resolved, cancellationToken),
        };
    }

    private async Task<EntityBlock> BlockAsync(EntityView view, EntityRule rule, CancellationToken cancellationToken)
    {
        var entity = view.Entity;
        var stat = rule.StatBlock;
        var block = new EntityBlock(entity.Name)
        {
            ArmorClass = view.ArmorClass,
            ArmorClassParts = [.. rule.ArmorClassParts.Select(p => new BreakdownPart(BreakdownSources.Feature, p.Label, p.Value))],
            Size = stat.Size,
            Speeds = entity.Speeds(rule),
            Abilities = stat.Abilities,
            DamageResistances = stat.DamageResistances,
            DamageImmunities = stat.DamageImmunities,
            ConditionImmunities = stat.ConditionImmunities,
            Attacks = [.. stat.Attacks.Select(a => new EntityAttackLine(a.Name, a.Range, a.Damage))],
        };
        if (!entity.IsForm || entity.FormIndex is not { } index || await beasts.FindAsync(index, cancellationToken) is not { } creature)
        {
            return block;
        }

        return block with
        {
            ArmorClass = view.ArmorClass ?? creature.ArmorClass,
            Size = stat.Size ?? creature.Size,
            Speeds = stat.Speed.Count > 0 ? block.Speeds : creature.Speeds.ToDictionary(s => s.Key, s => s.Value.Value, StringComparer.Ordinal),
            Abilities = creature.Abilities.Concat(stat.Abilities).GroupBy(a => a.Key).ToDictionary(g => g.Key, g => g.Last().Value, StringComparer.Ordinal),
            SavingThrows = creature.SavingThrows,
            Skills = creature.Skills,
            DamageResistances = [.. creature.DamageResistances.Concat(stat.DamageResistances).Distinct(StringComparer.Ordinal)],
            DamageImmunities = [.. creature.DamageImmunities.Concat(stat.DamageImmunities).Distinct(StringComparer.Ordinal)],
            ConditionImmunities = [.. creature.ConditionImmunities.Concat(stat.ConditionImmunities).Distinct(StringComparer.Ordinal)],
            Attacks =
            [
                .. block.Attacks,
                .. creature.Actions.Where(a => a.AttackBonus is not null && !a.IsMultiattack)
                    .Select(a => new EntityAttackLine(a.Name, null, [.. a.Damage.Select(d => new EntityDamageRule(d.Dice, d.Type))]) { FixedBonus = a.AttackBonus }),
            ],
        };
    }
}
