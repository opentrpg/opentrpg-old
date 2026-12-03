using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public static class EntityRuleViews
{
    public static CharacterEntityDto WithRule(CharacterEntityDto dto, CharacterEntity entity, EntityRule? rule, bool piloted)
    {
        ArgumentNullException.ThrowIfNull(dto);
        ArgumentNullException.ThrowIfNull(entity);
        if (rule is null)
        {
            return dto;
        }

        var stat = rule.StatBlock;
        var block = new EntityStatBlockDto(
            stat.Abilities, stat.DamageResistances, stat.DamageImmunities, stat.ConditionImmunities, stat.Senses,
            [.. stat.Attacks.Select(a => new EntityAttackInfoDto(a.Name, a.Range, [.. a.Damage.Select(d => new EntityDamageInfoDto(d.Dice, d.Type))]))]);
        var control = rule.Control is { } c
            ? new EntityControlInfoDto(
                c.MoveWithoutAction,
                [.. c.ConvertedActions.Select(a => new EntityLabelDto(a, EntityCombat.ActionLabel(a)))],
                c.Reaction is not null,
                c.Attacks,
                c.AttackAbility?.Choose ?? [],
                c.Text)
            : null;
        var order = rule.WithoutPilot is { } w
            ? new EntityOrderDto(
                [.. w.Orders.Select(o => new EntityLabelDto(o, OrderLabel(o)))],
                w.FollowMaxDistance,
                entity.Order,
                entity.OrderDistance,
                entity.Order is { } current ? OrderText(current, entity.OrderDistance) : null,
                !piloted && entity.Order is not null,
                w.Text)
            : null;
        return dto with { StatBlock = block, Control = control, Order = order };
    }

    public static string OrderLabel(string order) =>
        order == EntityControlValues.Follow ? Strings.CharEntityOrderFollow : Strings.CharEntityOrderWait;

    private static string OrderText(string order, int? distance) =>
        order == EntityControlValues.Follow ? string.Format(Strings.CharEntityOrderFollowText, distance ?? 0) : Strings.CharEntityOrderWaitText;
}
