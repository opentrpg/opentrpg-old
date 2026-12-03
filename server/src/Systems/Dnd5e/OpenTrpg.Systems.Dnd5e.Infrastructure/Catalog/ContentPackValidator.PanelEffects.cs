using System.Globalization;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private List<PanelEffect>? PanelEffects(string path, List<PackPanelEffectJson?>? effects)
    {
        if (effects is not { Count: > 0 })
        {
            AddError(path, Strings.PackRequiredField);
            return null;
        }

        if (effects.Count > PanelMaxEffects)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, PanelMaxEffects));
            return null;
        }

        var result = new List<PanelEffect>();
        ForEach(path, effects, (effectPath, effect) =>
        {
            if (PanelEffectOf(effectPath, effect) is { } parsed)
            {
                result.Add(parsed);
            }
        });
        return result;
    }

    private PanelEffect? PanelEffectOf(string path, PackPanelEffectJson effect)
    {
        var kind = Closed($"{path}.kind", effect.Kind, PanelEffectKinds.All, required: true);
        if (kind is null)
        {
            return null;
        }

        var parsed = new PanelEffect { Kind = kind };
        return kind switch
        {
            PanelEffectKinds.Spend => parsed with
            {
                Resource = RequiredReference($"{path}.resource", effect.Resource),
                Amount = OptionalInt($"{path}.amount", effect.Amount, 1, 999),
            },
            PanelEffectKinds.Heal => parsed with
            {
                Expr = Expression($"{path}.expr", effect.Expr),
                Target = Closed($"{path}.target", effect.Target, PanelKinds.Targets, required: true),
                ResetDeathSaves = effect.ResetDeathSaves ?? false,
            },
            PanelEffectKinds.Convert => ConvertEffect(path, effect, parsed),
            PanelEffectKinds.RecoverSlots => parsed with
            {
                Budget = RequiredExpression($"{path}.budget", effect.Budget),
                MaxSlotLevel = RequiredInt($"{path}.maxSlotLevel", effect.MaxSlotLevel, 1, 9),
            },
            PanelEffectKinds.Roll => parsed with
            {
                Expr = RequiredExpression($"{path}.expr", effect.Expr),
                Label = effect.Label is null ? null : RequiredText($"{path}.label", effect.Label, PanelLabelMaxLength),
                Crit = effect.Crit ?? false,
                Compare = effect.Compare is { } compare
                    ? new PanelCompare(
                        Closed($"{path}.compare.op", compare.Op, PanelEffectKinds.CompareOps, required: true) ?? "<=",
                        RequiredExpression($"{path}.compare.value", compare.Value) ?? "0")
                    : null,
            },
            PanelEffectKinds.State => parsed with
            {
                Key = RequiredReference($"{path}.key", effect.Key),
                Rounds = OptionalInt($"{path}.rounds", effect.Rounds, 1, 100),
                Clears = effect.Clears is null ? null : TextList($"{path}.clears", effect.Clears, 10, IndexMaxLength),
                Modifiers = StateModifiers($"{path}.modifiers", effect.Modifiers),
            },
            PanelEffectKinds.Concentrate => parsed with
            {
                Spell = RequiredReference($"{path}.spell", effect.Spell),
                Dice = DiceOnly($"{path}.dice", effect.Dice, required: false),
            },
            _ => parsed with
            {
                BaseDice = DiceOnly($"{path}.baseDice", effect.BaseDice, required: true),
                DicePerLevel = DiceOnly($"{path}.dicePerLevel", effect.DicePerLevel, required: true),
                Cap = RequiredInt($"{path}.cap", effect.Cap, 1, 20),
                BonusVs = DiceOnly($"{path}.bonusVs", effect.BonusVs, required: false),
            },
        };
    }

    private PanelEffect ConvertEffect(string path, PackPanelEffectJson effect, PanelEffect parsed)
    {
        var from = RequiredReference($"{path}.from", effect.From);
        var to = RequiredReference($"{path}.to", effect.To);
        if (from is not null && to is not null && (from == PanelEffectKinds.Slot) == (to == PanelEffectKinds.Slot))
        {
            AddError(path, string.Format(Strings.PackPanelOneOf, "from: slot, to: slot"));
        }

        var table = new Dictionary<int, int>();
        if (effect.Table is not { Count: > 0 })
        {
            AddError($"{path}.table", Strings.PackRequiredField);
        }
        else
        {
            foreach (var (key, value) in effect.Table)
            {
                if (!int.TryParse(key, NumberStyles.None, CultureInfo.InvariantCulture, out var level) || level is < 1 or > 9)
                {
                    AddError($"{path}.table.{key}", string.Format(Strings.PackValueRange, 1, 9));
                }
                else if (RequiredInt($"{path}.table.{key}", value, 1, 99) is { } points)
                {
                    table[level] = points;
                }
            }
        }

        return parsed with { From = from, To = to, Table = table };
    }

    private string? RequiredExpression(string path, string? value)
    {
        if (value is null)
        {
            AddError(path, Strings.PackRequiredField);
            return null;
        }

        return Expression(path, value);
    }

    private string? DiceOnly(string path, string? value, bool required)
    {
        if (value is null)
        {
            if (required)
            {
                AddError(path, Strings.PackRequiredField);
            }

            return null;
        }

        var text = value.Trim();
        if (!PanelExpr.IsValid(text) || text.Contains('+', StringComparison.Ordinal) || !text.Contains('d', StringComparison.Ordinal))
        {
            AddError(path, Strings.PackExpressionInvalid);
            return null;
        }

        return text;
    }
}
