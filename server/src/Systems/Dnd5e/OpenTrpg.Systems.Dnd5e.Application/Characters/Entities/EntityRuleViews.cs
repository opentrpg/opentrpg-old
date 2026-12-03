using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public static class EntityRuleViews
{
    public static CharacterEntityDto WithRule(CharacterEntityDto dto, CharacterEntity entity, EntityRule? rule, bool piloted, ContentTexts texts)
    {
        ArgumentNullException.ThrowIfNull(texts);
        ArgumentNullException.ThrowIfNull(dto);
        ArgumentNullException.ThrowIfNull(entity);
        if (rule is null)
        {
            return dto;
        }

        var stat = rule.StatBlock;
        var block = new EntityStatBlockDto(
            stat.Abilities, stat.DamageResistances, stat.DamageImmunities, stat.ConditionImmunities, stat.Senses,
            [.. stat.Attacks.Select(a => (Attack: a, Name: texts.Name(rule.TextSource, a.Localized, a.Name)))
                .Select(a => new EntityAttackInfoDto(a.Name.Name, a.Attack.Range, [.. a.Attack.Damage.Select(d => new EntityDamageInfoDto(d.Dice, d.Type))])
                {
                    OriginalName = a.Name.OriginalName,
                })]);
        var control = rule.Control is { } c
            ? new EntityControlInfoDto(
                c.MoveWithoutAction,
                [.. c.ConvertedActions.Select(a => new EntityLabelDto(a, EntityCombat.ActionLabel(a)))],
                c.Reaction is not null,
                c.Attacks,
                c.AttackAbility?.Choose ?? [],
                c.Text is null ? null : texts.For(rule.TextSource, c.Localized).Text("text", c.Text))
            : null;
        var order = rule.WithoutPilot is { } w
            ? new EntityOrderDto(
                [.. w.Orders.Select(o => new EntityLabelDto(o, OrderLabel(o)))],
                w.FollowMaxDistance,
                entity.Order,
                entity.OrderDistance,
                entity.Order is { } current ? OrderText(current, entity.OrderDistance) : null,
                !piloted && entity.Order is not null,
                w.Text is null ? null : texts.For(rule.TextSource, w.Localized).Text("text", w.Text))
            : null;
        return dto with { StatBlock = block, Control = control, Order = order };
    }

    public static string OrderLabel(string order) =>
        order == EntityControlValues.Follow ? Strings.CharEntityOrderFollow : Strings.CharEntityOrderWait;

    private static string OrderText(string order, int? distance) =>
        order == EntityControlValues.Follow ? string.Format(Strings.CharEntityOrderFollowText, distance ?? 0) : Strings.CharEntityOrderWaitText;
}
