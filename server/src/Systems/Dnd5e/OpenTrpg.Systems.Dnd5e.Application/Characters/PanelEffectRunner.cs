using System.Globalization;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class PanelEffectRunner(
    Dnd5eCharacter character,
    CharacterSheet sheet,
    PanelExprContext context,
    string classIndex,
    PanelActionParams parameters,
    DateTimeOffset now)
{
    private int? _spent;

    public IReadOnlyList<PanelEffectResultDto> Pool(PanelRow row)
    {
        var amount = row.Spend is { } spend && spend != "slider" ? int.Parse(spend, CultureInfo.InvariantCulture)
            : parameters.Amount ?? throw AppException.Validation("params.amount", Strings.CharPanelAmountRequired);
        var target = parameters.Target ?? row.Targets?.FirstOrDefault() ?? "self";
        if (row.Targets?.Contains(target, StringComparer.Ordinal) != true)
        {
            throw AppException.Validation("params.target", Strings.CharPanelTargetNotAllowed);
        }

        character.SpendAutoResource(row.Resource!, amount, now);
        var healed = 0;
        if (target == "self")
        {
            var before = character.HitPointsCurrent;
            character.Heal(amount, sheet.HitPointsMax, now);
            healed = character.HitPointsCurrent - before;
        }

        return [new PanelEffectResultDto(PanelKinds.Pool) { Value = amount, Target = target, Success = healed > 0 || target != "self", TargetCharacterId = parameters.TargetCharacterId }];
    }

    public IReadOnlyList<PanelEffectResultDto> Die(PanelRow row)
    {
        var resource = row.Resource ?? throw AppException.Validation("row", string.Format(Strings.CharPanelNotRunnable, row.Id));
        character.SpendAutoResource(resource, 1, now);
        var dice = row.ByLevel is { } byLevel
            ? new PanelValue(byLevel, null).At(context.ClassLevel)
            : CharacterSheetService.AutoResourceTemplates(character, sheet).FirstOrDefault(t => t.Key == resource)?.Dice;
        return [new PanelEffectResultDto(PanelKinds.Die) { Value = 1, Dice = dice }];
    }

    public IReadOnlyList<PanelEffectResultDto> Action(PanelRow row)
    {
        var effects = row.Effects ?? [];
        if (parameters.End)
        {
            foreach (var state in effects.Where(e => e.Kind == PanelEffectKinds.State && e.Key is not null))
            {
                character.EndState(state.Key!, now);
            }

            return [new PanelEffectResultDto(PanelEffectKinds.State) { Success = false }];
        }

        if (row.Cost is { } cost)
        {
            character.SpendAutoResource(cost.Resource, cost.Amount, now);
        }

        return effects.Select(Run).ToList();
    }

    private PanelEffectResultDto Run(PanelEffect effect) => effect.Kind switch
    {
        PanelEffectKinds.Spend => Spend(effect),
        PanelEffectKinds.Heal => Heal(effect),
        PanelEffectKinds.Convert => Convert(effect),
        PanelEffectKinds.RecoverSlots => Recover(effect),
        PanelEffectKinds.Roll => Roll(effect),
        PanelEffectKinds.State => State(effect),
        PanelEffectKinds.Concentrate => Concentrate(effect),
        _ => SpendSlotForDice(effect),
    };

    private PanelEffectResultDto Spend(PanelEffect effect)
    {
        var amount = effect.Amount ?? parameters.Amount ?? throw AppException.Validation("params.amount", Strings.CharPanelAmountRequired);
        character.SpendAutoResource(effect.Resource!, amount, now);
        _spent = amount;
        return new PanelEffectResultDto(effect.Kind) { Value = amount };
    }

    private PanelEffectResultDto Heal(PanelEffect effect)
    {
        var amount = effect.Expr is null
            ? _spent ?? parameters.Amount ?? throw AppException.Validation("params.amount", Strings.CharPanelAmountRequired)
            : Rolled(effect.Expr);
        if (effect.Target == "self")
        {
            character.Heal(amount, sheet.HitPointsMax, now);
        }

        return new PanelEffectResultDto(effect.Kind) { Value = amount, Target = effect.Target, TargetCharacterId = effect.Target == "other" ? parameters.TargetCharacterId : null };
    }

    private int Rolled(string expr)
    {
        var value = PanelExpr.Evaluate(expr, context)!;
        if (value.IsFixed)
        {
            return value.Min;
        }

        return parameters.Value is { } rolled && rolled >= value.Min && rolled <= value.Max
            ? rolled
            : throw AppException.Validation("params.value", string.Format(Strings.CharPanelValueRequired, value.Min, value.Max));
    }

    private PanelEffectResultDto Convert(PanelEffect effect)
    {
        var level = parameters.SlotLevel ?? throw AppException.Validation("params.slotLevel", Strings.CharPanelSlotLevelRequired);
        if (effect.Table?.GetValueOrDefault(level) is not (> 0 and var points))
        {
            throw AppException.Validation("params.slotLevel", Strings.CharPanelConvertNotAllowed);
        }

        if (effect.From == PanelEffectKinds.Slot)
        {
            character.SpendSpellSlot(level, 1, sheet.SpellSlotMax(level), now);
            character.GainAutoResource(effect.To!, points, now);
        }
        else
        {
            character.SpendAutoResource(effect.From!, points, now);
            character.RegainSpellSlot(level, now);
        }

        return new PanelEffectResultDto(effect.Kind) { Value = points };
    }

    private PanelEffectResultDto Recover(PanelEffect effect)
    {
        var budget = PanelExpr.Evaluate(effect.Budget, context)!.Max;
        character.RecoverSpellSlots(effect.Label ?? effect.Kind, parameters.SlotLevels ?? [], budget, effect.MaxSlotLevel ?? 9, now);
        return new PanelEffectResultDto(effect.Kind) { Value = budget };
    }

    private PanelEffectResultDto Roll(PanelEffect effect)
    {
        var value = PanelExpr.Evaluate(effect.Expr, context)!;
        bool? success = null;
        if (effect.Compare is { } compare && parameters.Value is { } rolled)
        {
            var target = PanelExpr.Evaluate(compare.Value, context)!.Max;
            success = compare.Op switch
            {
                "<=" => rolled <= target,
                "<" => rolled < target,
                ">=" => rolled >= target,
                ">" => rolled > target,
                _ => rolled == target,
            };
        }

        return new PanelEffectResultDto(effect.Kind) { Dice = value.Text, Success = success };
    }

    private PanelEffectResultDto State(PanelEffect effect)
    {
        character.StartState(effect.Key!, classIndex, effect.Rounds, effect.Clears ?? [], now);
        return new PanelEffectResultDto(effect.Kind) { Success = true };
    }

    private PanelEffectResultDto Concentrate(PanelEffect effect)
    {
        character.SetConcentration(effect.Spell, now);
        return new PanelEffectResultDto(effect.Kind) { Success = true };
    }

    private PanelEffectResultDto SpendSlotForDice(PanelEffect effect)
    {
        var level = parameters.SlotLevel ?? throw AppException.Validation("params.slotLevel", Strings.CharPanelSlotLevelRequired);
        character.SpendSpellSlot(level, 1, sheet.SpellSlotMax(level), now);
        var baseDice = Dice(effect.BaseDice!);
        var perLevel = Dice(effect.DicePerLevel!);
        var count = Math.Min(effect.Cap ?? int.MaxValue, baseDice.Count + (perLevel.Count * (level - 1)));
        return new PanelEffectResultDto(effect.Kind) { Dice = $"{count}d{baseDice.Sides}", Value = count };
    }

    private static (int Count, int Sides) Dice(string text)
    {
        var parts = text.Split('d');
        return (int.Parse(parts[0], CultureInfo.InvariantCulture), int.Parse(parts[1], CultureInfo.InvariantCulture));
    }
}
