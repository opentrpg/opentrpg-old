using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly HashSet<string> _counterActionKeys = new(StringComparer.Ordinal);

    private List<CounterActionRule> CounterActions(string path, List<PackCounterActionJson?>? actions)
    {
        var result = new List<CounterActionRule>();
        if (actions is null)
        {
            return result;
        }

        if (actions.Count > CounterActionRule.MaxActions)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, CounterActionRule.MaxActions));
            return result;
        }

        ForEach(path, actions, (actionPath, action) =>
        {
            if (CounterAction(actionPath, action) is { } rule)
            {
                result.Add(rule);
            }
        });
        return result;
    }

    private CounterActionRule? CounterAction(string path, PackCounterActionJson action)
    {
        var key = Reference($"{path}.key", action.Key);
        if (key is null)
        {
            AddError($"{path}.key", Strings.PackRequiredField);
        }
        else if (!_counterActionKeys.Add(key))
        {
            AddError($"{path}.key", string.Format(Strings.PackCounterActionKeyTaken, key));
        }

        var name = RequiredText($"{path}.name", action.Name, CounterActionRule.NameMaxLength);
        var counter = Reference($"{path}.counter", action.Counter);
        if (counter is null)
        {
            AddError($"{path}.counter", Strings.PackRequiredField);
        }
        else
        {
            _counterReferences.Add(($"{path}.counter", counter));
        }

        string? add = null;
        if (action.Add is null)
        {
            AddError($"{path}.add", Strings.PackRequiredField);
        }
        else
        {
            add = FormulaText($"{path}.add", action.Add, CounterActionRule.Vocabulary)?.Text;
        }

        CounterActionTiming? timing = null;
        if (action.Timing is not null)
        {
            if (EnumNames.TryParse(action.Timing.Trim(), out CounterActionTiming parsed))
            {
                timing = parsed;
            }
            else
            {
                AddError($"{path}.timing", string.Format(Strings.PackAllowedValues, string.Join(", ", Enum.GetNames<CounterActionTiming>())));
            }
        }

        var uses = action.Uses is null ? null : CounterActionUsesOf($"{path}.uses", action.Uses);
        return key is null || counter is null || add is null || (action.Uses is not null && uses is null) || (action.Timing is not null && timing is null)
            ? null
            : new CounterActionRule(key, name, counter, add) { Timing = timing, Uses = uses, Localized = Nested(path, action, action.Localized) };
    }

    private CounterActionUses? CounterActionUsesOf(string path, PackCounterActionUsesJson uses)
    {
        var max = uses.Max is null ? null : uses.Max.Trim();
        if (max is null)
        {
            AddError($"{path}.max", Strings.PackRequiredField);
        }
        else if (!ResourceMaxFormula($"{path}.max", max, 1))
        {
            max = null;
        }

        var recharge = string.IsNullOrWhiteSpace(uses.Recharge) ? RechargeKind.LongRest : RechargeValue($"{path}.recharge", uses.Recharge);
        var text = RechargeText($"{path}.rechargeText", uses.RechargeText, recharge == RechargeKind.Custom);
        var regain = Regain($"{path}.regain", uses.Regain, diceOnly: false);
        var regainInvalid = uses.Regain is not null && regain is null;
        return max is null || recharge is null || regainInvalid || (recharge == RechargeKind.Custom && text is null)
            ? null
            : new CounterActionUses(max, recharge.Value) { RechargeText = text, Regain = regain, Localized = Nested(path, uses, uses.Localized) };
    }
}
