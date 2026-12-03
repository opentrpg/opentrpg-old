using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using C = OpenTrpg.Systems.Dnd5e.Domain.Catalog.EntityControlValues;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private const int EntityMaxReplacement = 1_000_000;

    private EntityControlRule? EntityControl(string path, PackEntityControlJson? control)
    {
        if (control is null)
        {
            return null;
        }

        Pilot($"{path}.turn", control.Turn);
        Pilot($"{path}.reaction", control.Reaction);
        var actions = new List<string>();
        ForEachText($"{path}.convertedActions", control.ConvertedActions, (actionPath, value) =>
        {
            if (!C.ConvertedActions.Contains(value, StringComparer.Ordinal))
            {
                AddError(actionPath, OneOf([.. C.ConvertedActions]));
            }
            else if (!actions.Contains(value))
            {
                actions.Add(value);
            }
        });
        EntityAttackAbilityRule? ability = null;
        if (control.AttackAbility is { } attackAbility)
        {
            Pilot($"{path}.attackAbility.from", attackAbility.From);
            var choose = new List<string>();
            ForEachText($"{path}.attackAbility.choose", attackAbility.Choose, (abilityPath, value) =>
            {
                if (!Abilities.IsValid(value))
                {
                    AddError(abilityPath, Strings.PackAbilityUnknownHint);
                }
                else if (!choose.Contains(value))
                {
                    choose.Add(value);
                }
            });
            if (choose.Count == 0)
            {
                AddError($"{path}.attackAbility.choose", Strings.PackRequiredField);
            }

            ability = new EntityAttackAbilityRule { Choose = choose };
        }

        return new EntityControlRule
        {
            MoveWithoutAction = control.MoveWithoutAction ?? false,
            ConvertedActions = actions,
            Reaction = control.Reaction is null ? null : C.Pilot,
            Attacks = control.Attacks is null ? null : FormulaText($"{path}.attacks", control.Attacks, EntityFormulas.Vocabulary)?.Text,
            AttackAbility = ability,
            Text = NullableText($"{path}.text", control.Text, C.TextMaxLength),
            Localized = Nested(path, control, control.Localized),
        };
    }

    private void Pilot(string path, string? value)
    {
        if (value is not null && value.Trim() != C.Pilot)
        {
            AddError(path, OneOf(C.Pilot));
        }
    }

    private EntityWithoutPilotRule? EntityWithoutPilot(string path, PackEntityWithoutPilotJson? withoutPilot)
    {
        if (withoutPilot is null)
        {
            return null;
        }

        var orders = new List<string>();
        ForEachText($"{path}.orders", withoutPilot.Orders, (orderPath, value) =>
        {
            if (!C.Orders.Contains(value, StringComparer.Ordinal))
            {
                AddError(orderPath, OneOf([.. C.Orders]));
            }
            else if (!orders.Contains(value))
            {
                orders.Add(value);
            }
        });
        if (orders.Count == 0)
        {
            AddError($"{path}.orders", Strings.PackRequiredField);
        }

        return new EntityWithoutPilotRule
        {
            Orders = orders,
            FollowMaxDistance = OptionalInt($"{path}.followMaxDistance", withoutPilot.FollowMaxDistance, 0, C.MaxFollowDistance),
            Text = NullableText($"{path}.text", withoutPilot.Text, C.TextMaxLength),
            Localized = Nested(path, withoutPilot, withoutPilot.Localized),
        };
    }

    private EntityRepairsRule EntityRepairs(string path, PackEntityRepairsJson? repairs)
    {
        if (repairs is null)
        {
            return new EntityRepairsRule();
        }

        EntityQuickRepairRule? quick = null;
        if (repairs.Quick is { } quickJson)
        {
            quick = new EntityQuickRepairRule
            {
                Time = RequiredText($"{path}.quick.time", quickJson.Time, ShortTextMaxLength),
                SpeedFraction = Fraction($"{path}.quick.speedFraction", quickJson.SpeedFraction, required: false) ?? "1/2",
            };
        }

        EntityHitDiceRepairRule? shortRest = null;
        if (repairs.ShortRest is { } rest)
        {
            if (rest.HitDice is { } dice && dice.Trim() != "owner")
            {
                AddError($"{path}.shortRest.hitDice", OneOf("owner"));
            }

            var perDie = rest.PerDie is null ? null : FormulaText($"{path}.shortRest.perDie", rest.PerDie, EntityBlockVocabulary.WithNames(Domain.Catalog.Formulas.FormulaScope.Unscoped, EntityFormulas.Die))?.Text;
            shortRest = new EntityHitDiceRepairRule { PerDie = perDie ?? EntityFormulas.Die };
        }

        var longRest = repairs.LongRest?.Trim() ?? EntityRule.FullRestore;
        if (longRest is not (EntityRule.FullRestore or "none"))
        {
            AddError($"{path}.longRest", OneOf(EntityRule.FullRestore, "none"));
        }

        return new EntityRepairsRule { Quick = quick, ShortRest = shortRest, LongRest = longRest };
    }

    private EntityReplacementRule? EntityReplacement(string path, PackEntityReplacementJson? replacement)
    {
        if (replacement is null)
        {
            return null;
        }

        var codes = new Dnd5eCurrencySystem().Denominations.Select(d => d.Code).ToArray();
        var currency = replacement.Cost?.Currency?.Trim();
        if (currency is null)
        {
            AddError($"{path}.cost.currency", Strings.PackRequiredField);
        }
        else if (!codes.Contains(currency, StringComparer.Ordinal))
        {
            AddError($"{path}.cost.currency", OneOf(codes));
        }

        return new EntityReplacementRule
        {
            Cost = new EntityCost
            {
                Amount = RequiredInt($"{path}.cost.amount", replacement.Cost?.Amount, 1, EntityMaxReplacement) ?? 0,
                Currency = currency ?? string.Empty,
            },
            Text = NullableText($"{path}.text", replacement.Text, C.TextMaxLength),
            Localized = Nested(path, replacement, replacement.Localized),
        };
    }
}
