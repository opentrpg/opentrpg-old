using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string? Triggers(string path, List<PackTriggerJson?>? triggers)
    {
        if (triggers is null)
        {
            return null;
        }

        if (triggers.Count > TriggerRule.MaxTriggers)
        {
            AddError(path, string.Format(Strings.PackTriggersTooMany, TriggerRule.MaxTriggers));
            return null;
        }

        var rules = new List<TriggerRule>();
        ForEach(path, triggers, (triggerPath, trigger) =>
        {
            if (trigger.When is null)
            {
                AddError($"{triggerPath}.when", Strings.PackRequiredField);
            }
            else if (ConditionOf($"{triggerPath}.when", trigger.When, ConditionUse.Trigger, out var when) && when is not null)
            {
                if (new TriggerRule(when, []).Split() is null)
                {
                    AddError($"{triggerPath}.when", Strings.PackTriggerNeedsTargetRoll);
                }
                else if (TriggerEffects($"{triggerPath}.effects", trigger.Effects) is { } effects)
                {
                    rules.Add(new TriggerRule(when, effects));
                }
            }
        });
        return rules.Count == 0 ? null : TriggerRule.ToJson(rules);
    }

    private List<TriggerEffectRule>? TriggerEffects(string path, List<PackTriggerEffectJson?>? effects)
    {
        if (effects is not { Count: >= TriggerRule.MinEffects and <= TriggerRule.MaxEffects })
        {
            AddError(path, string.Format(Strings.PackTriggerEffectsCount, TriggerRule.MinEffects, TriggerRule.MaxEffects));
            return null;
        }

        var result = new List<TriggerEffectRule>();
        var valid = true;
        ForEach(path, effects, (effectPath, effect) =>
        {
            if (!EnumNames.TryParse<TriggerEffectKind>(effect.Kind?.Trim() ?? string.Empty, out var kind))
            {
                AddError($"{effectPath}.kind", string.Format(Strings.PackTriggerEffectKindUnknown, string.Join(", ", Enum.GetNames<TriggerEffectKind>())));
                valid = false;
                return;
            }

            string? dice = null;
            if (kind == TriggerEffectKind.ExtraDamage && effect.Dice is null)
            {
                AddError($"{effectPath}.dice", Strings.PackRequiredField);
                valid = false;
            }
            else if (kind != TriggerEffectKind.ExtraDamage && effect.Dice is not null)
            {
                AddError($"{effectPath}.dice", Strings.PackTriggerDiceOnlyExtraDamage);
                valid = false;
            }
            else if (effect.Dice is not null && (dice = ResourceExpression($"{effectPath}.dice", effect.Dice)) is null)
            {
                valid = false;
            }

            result.Add(new TriggerEffectRule(kind, dice));
        });
        return valid && result.Count == effects.Count ? result : null;
    }
}
