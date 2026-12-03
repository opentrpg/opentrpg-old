using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public static class EntityCombat
{
    public const string Source = "entity";

    public static CombatSummaryDto Apply(CombatSummaryDto summary, InsideContext? inside, CharacterSheet pilotSheet)
    {
        ArgumentNullException.ThrowIfNull(summary);
        ArgumentNullException.ThrowIfNull(pilotSheet);
        if (inside is not { Pilots: true })
        {
            return summary;
        }

        var rule = inside.Rule;
        var choices = rule.Control?.AttackAbility?.Choose ?? [];
        var ability = choices.Count == 0 ? null : inside.Seat.AttackAbilityFor(rule, pilotSheet.AbilityModifiers);
        var active = inside.View.Entity.Status == EntityStatus.Active;
        var lines = active
            ? [.. inside.Block.Attacks.Select(a => Line(a, ability, pilotSheet, inside.Block.Label)), .. inside.Installed.Select(w => EntityInstalledLines.Line(w, ability, pilotSheet, inside.PropertyName))]
            : new List<AttackDto>();
        var attacks = inside.Inside.Merge.Attacks switch
        {
            EntityMergeValues.Entity => lines,
            EntityMergeValues.Both => [.. summary.Attacks, .. lines],
            _ => summary.Attacks,
        };
        var perAction = Math.Max(1, EntityFormulas.Evaluate(rule.Control?.Attacks, EntityFormulas.Vocabulary, inside.View.Variables) ?? pilotSheet.AttacksPerAction);
        var notes = new List<string>();
        if (rule.Control is { } control)
        {
            notes.Add(Strings.CharEntityTurnPilot);
            if (control.MoveWithoutAction)
            {
                notes.Add(Strings.CharEntityMoveWithoutAction);
            }

            if (control.Reaction is not null)
            {
                notes.Add(Strings.CharEntityReactionPilot);
            }

            if (inside.ControlText is { } text)
            {
                notes.Add(text);
            }
        }

        var entity = new EntityCombatDto(
            inside.View.Entity.Id,
            inside.View.Entity.Name,
            EntityViews.Name(inside.View.Entity.Kind),
            perAction,
            string.Format(Strings.CharEntityAttacksPerAction, perAction),
            ability,
            choices,
            [.. (rule.Control?.ConvertedActions ?? []).Select(a => new EntityLabelDto(a, ActionLabel(a)))],
            notes,
            inside.Inside.Merge.Spellcasting == EntityMergeValues.Suspend);
        return summary with { Attacks = attacks } with { Entity = entity };
    }

    private static AttackDto Line(EntityAttackLine attack, string? ability, CharacterSheet pilot, string label)
    {
        var main = attack.Damage.FirstOrDefault();
        var extra = attack.Damage.Skip(1).Select(d => d.Type is null ? d.Dice : $"{d.Dice} {d.Type}").ToList();
        var notes = extra.Count == 0 ? null : string.Format(Strings.CharEntityExtraDamage, string.Join(", ", extra));
        if (attack.FixedBonus is { } fixedBonus)
        {
            return new AttackDto(
                null, attack.Name, fixedBonus, main?.Dice ?? string.Empty, main?.Type, null, attack.Range, [], notes,
                Breakdown(new BreakdownPart(Source, label, fixedBonus)), Breakdown())
            {
                Source = Source,
            };
        }

        var modifier = ability is null ? 0 : pilot.Modifier(ability);
        var abilityParts = ability is null ? [] : new[] { new BreakdownPart(BreakdownSources.Ability, BreakdownLabels.Ability(ability), modifier) };
        var bonus = pilot.ProficiencyBonus + modifier;
        var dice = main?.Dice ?? string.Empty;
        var damage = modifier == 0 || dice.Length == 0 ? dice : $"{dice}{modifier:+0;-0}";
        return new AttackDto(
            null, attack.Name, bonus, damage, main?.Type, null, attack.Range, [], notes,
            Breakdown([new BreakdownPart(BreakdownSources.Proficiency, BreakdownLabels.Proficiency, pilot.ProficiencyBonus), .. abilityParts]),
            Breakdown(abilityParts))
        {
            Source = Source,
        };
    }

    private static ValueBreakdownDto Breakdown(params BreakdownPart[] parts) =>
        ValueBreakdownDto.From(new ValueBreakdown(parts.Sum(p => p.Value), parts));

    public static string ActionLabel(string action) => action switch
    {
        "attack" => Strings.CharEntityActionAttack,
        "dash" => Strings.CharEntityActionDash,
        "disengage" => Strings.CharEntityActionDisengage,
        "dodge" => Strings.CharEntityActionDodge,
        "hide" => Strings.CharEntityActionHide,
        "help" => Strings.CharEntityActionHelp,
        "search" => Strings.CharEntityActionSearch,
        "useObject" => Strings.CharEntityActionUseObject,
        "ready" => Strings.CharEntityActionReady,
        _ => action,
    };
}
