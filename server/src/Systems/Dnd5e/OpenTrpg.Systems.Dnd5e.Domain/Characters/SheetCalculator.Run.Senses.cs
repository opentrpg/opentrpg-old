using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class SheetCalculator
{
    public static string SenseKey(string sense) => $"sense.{sense}";

    private sealed partial class Run
    {
        private FeatureModifier? _attacksPerAction;
        private List<SenseValue> _senses = [];
        private List<SheetTrigger> _triggers = [];

        private void CalculateSenses()
        {
            foreach (var m in _featureModifiers.Where(m => m.Kind == ItemModifierKind.DamageResistance && m.Target is not null && FeatureApplies(m)))
            {
                if (_resistances.All(r => r.DamageType != m.Target))
                {
                    _resistances.Add(new ResistanceValue(m.Target!, BreakdownSources.Feature, m.Label));
                }
            }

            _senses = [];
            foreach (var sense in ModifierTargets.Senses)
            {
                if (_featureModifiers.Where(m => m.Kind == ItemModifierKind.Sense && m.Target == sense && FeatureApplies(m)).MaxBy(m => m.Value) is { Value: > 0 } best)
                {
                    var key = SenseKey(sense);
                    _senses.Add(new SenseValue(sense, Record(key, new BreakdownBuilder().AddAll(best.ValueParts)), key));
                }
            }

            _attacksPerAction = _featureModifiers
                .Where(m => m.Kind == ItemModifierKind.AttacksPerAction && m.Value >= 1 && FeatureApplies(m))
                .MaxBy(m => m.Value);
        }

        private void CalculateTriggers()
        {
            _triggers = [];
            foreach (var trigger in _choices.Triggers)
            {
                if (trigger.Rule.Split() is not var (atom, rest) || !rest.All(c => ConditionEvaluator.Holds(c, _conditions)))
                {
                    continue;
                }

                var variables = Variables(trigger.ClassIndex);
                List<SheetTriggerEffect> effects = [.. trigger.Rule.Effects.Select(e => Effect(e, variables)).OfType<SheetTriggerEffect>()];
                if (atom.Atom == ConditionAtoms.SlotSpentKey && SlotSpentValue.Of(atom.Value) is { } spent)
                {
                    if (effects.Count > 0)
                    {
                        _triggers.Add(new SheetTrigger(trigger.Label, ConditionText.Describe(trigger.Rule.When)!, null, null, null, effects)
                        {
                            Event = ConditionAtoms.SlotSpentKey,
                            MinSlotLevel = spent.MinLevel,
                        });
                    }

                    continue;
                }

                if (TargetRollValue.Of(atom.Value) is not { } value || value.MaxAt(variables) is not { } max)
                {
                    continue;
                }

                var resolved = value.Resolved(max);
                var when = rest.Count == 0 ? resolved : Condition.All([resolved, .. rest]);
                _triggers.Add(new SheetTrigger(trigger.Label, ConditionText.Describe(when)!, max, value.Roll, value.Against, effects));
            }
        }

        private SheetTriggerEffect? Effect(TriggerEffectRule effect, SheetVariables variables)
        {
            FormulaValue? Evaluate(string? text) =>
                text is not null && Formula.Parse(text, ResourceFormulas.Vocabulary).Formula is { } formula ? formula.Evaluate(variables) : null;
            var culture = System.Globalization.CultureInfo.CurrentCulture;
            var dice = Evaluate(effect.Dice)?.Text;
            switch (effect.Kind)
            {
                case TriggerEffectKind.RollTable:
                    var expr = Evaluate(effect.Expr);
                    return new SheetTriggerEffect(effect.Kind, string.Format(culture, Strings.SheetTriggerRollTable, effect.Table), null)
                    {
                        Table = effect.Table,
                        Expr = expr?.Text,
                        Min = expr?.Min,
                        Max = expr?.Max,
                        CompareOp = effect.Compare?.Op,
                        CompareValue = Evaluate(effect.Compare?.Value)?.Max,
                    };
                case TriggerEffectKind.RestoreResource:
                    var amount = effect.Amount ?? TriggerEffectRule.MinAmount;
                    return _choiceResources.FirstOrDefault(r => r.Key == effect.Resource) is { } held
                        ? new SheetTriggerEffect(effect.Kind, string.Format(culture, Strings.SheetTriggerRestoreResource, held.Name, amount), null) { Resource = held.Key, Amount = amount }
                        : null;
            }

            var label = effect.Kind switch
            {
                TriggerEffectKind.AutoFail => Strings.SheetTriggerAutoFail,
                TriggerEffectKind.AutoSucceed => Strings.SheetTriggerAutoSucceed,
                TriggerEffectKind.RepeatDamageDice => Strings.SheetTriggerRepeatDamageDice,
                _ => string.Format(culture, Strings.SheetTriggerExtraDamage, dice ?? effect.Dice),
            };
            return new SheetTriggerEffect(effect.Kind, label, dice);
        }
    }
}
