using System.Text.Json;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly HashSet<string> _counterKeys = new(StringComparer.Ordinal);
    private readonly List<(string Path, string Key)> _counterReferences = [];

    private static string EventNames => string.Join(", ", Enum.GetNames<CounterEventKind>());

    private string? Counters(string path, List<PackCounterJson?>? counters, List<PackCounterSourceRefJson?>? sources, List<PackCounterActionJson?>? actions)
    {
        if (counters is null && sources is null && actions is null)
        {
            return null;
        }

        var rules = new List<CounterRule>();
        var refs = new List<CounterSourceRule>();
        if (counters?.Count > CounterRule.MaxCounters || sources?.Count > CounterRule.MaxCounters)
        {
            AddError(counters?.Count > CounterRule.MaxCounters ? $"{path}.counters" : $"{path}.counterSources", string.Format(Strings.PackMaxEntries, CounterRule.MaxCounters));
            return null;
        }

        ForEach($"{path}.counters", counters, (counterPath, counter) =>
        {
            if (Counter(counterPath, counter) is { } rule)
            {
                rules.Add(rule);
            }
        });
        ForEach($"{path}.counterSources", sources, (sourcePath, source) =>
        {
            var key = Reference($"{sourcePath}.counter", source.Counter);
            if (key is null)
            {
                AddError($"{sourcePath}.counter", Strings.PackRequiredField);
            }

            if (EventOf($"{sourcePath}.on", source.On) is { } on && key is not null)
            {
                _counterReferences.Add(($"{sourcePath}.counter", key));
                refs.Add(new CounterSourceRule(key, on));
            }
        });
        var set = new CounterSet(rules, refs) { Actions = CounterActions($"{path}.counterActions", actions) };
        return set.IsEmpty ? null : set.ToJson();
    }

    private CounterRule? Counter(string path, PackCounterJson counter)
    {
        var key = Reference($"{path}.key", counter.Key);
        if (key is null)
        {
            AddError($"{path}.key", Strings.PackRequiredField);
        }
        else if (!_counterKeys.Add(key) || _context.CounterKeys?.Contains(key) == true)
        {
            AddError($"{path}.key", string.Format(Strings.PackCounterKeyTaken, key));
        }

        var name = RequiredText($"{path}.name", counter.Name, CounterRule.NameMaxLength);
        var max = counter.Max is null ? null : CounterMax($"{path}.max", counter.Max);
        var sources = CounterSources($"{path}.sources", counter.Sources);
        var reset = CounterResetOf($"{path}.reset", counter.Reset);
        var thresholds = CounterThresholds($"{path}.thresholds", counter.Thresholds);
        return key is null || sources is null || thresholds is null || (counter.Max is not null && max is null)
            ? null
            : new CounterRule(key, name, max, sources, reset, thresholds) { Localized = Nested(path, counter, counter.Localized) };
    }

    private string? CounterMax(string path, string text)
    {
        if (FormulaText(path, text, ResourceFormulas.Vocabulary) is not { } formula)
        {
            return null;
        }

        if (ResourceFormulas.HasDice(formula))
        {
            AddError(path, Strings.PackFormulaNoDice);
            return null;
        }

        if (ResourceFormulas.Constant(formula) is { } constant and (< 1 or > CounterRule.MaxValue))
        {
            AddError(path, string.Format(Strings.PackValueRange, 1, CounterRule.MaxValue));
            return null;
        }

        return formula.Text;
    }

    private List<CounterEventKind>? CounterSources(string path, List<PackCounterSourceJson?>? sources)
    {
        if (sources is not { Count: >= 1 and <= CounterRule.MaxSources })
        {
            AddError(path, string.Format(Strings.PackCounterSourcesRange, CounterRule.MaxSources));
            return null;
        }

        var result = new List<CounterEventKind>();
        ForEach(path, sources, (sourcePath, source) =>
        {
            if (EventOf($"{sourcePath}.on", source.On) is not { } on)
            {
                return;
            }

            if (result.Contains(on))
            {
                AddError($"{sourcePath}.on", Strings.PackAllowsDuplicate);
            }
            else
            {
                result.Add(on);
            }
        });
        return result.Count == sources.Count ? result : null;
    }

    private CounterEventKind? EventOf(string path, string? value)
    {
        if (EnumNames.TryParse(value?.Trim(), out CounterEventKind on))
        {
            return on;
        }

        AddError(path, string.Format(Strings.PackAllowedValues, EventNames));
        return null;
    }

    private CounterReset CounterResetOf(string path, PackCounterResetJson? reset)
    {
        if (reset is null)
        {
            return CounterReset.None;
        }

        var idle = OptionalInt($"{path}.idleRounds", reset.IdleRounds, 1, CounterRule.MaxIdleRounds);
        var allowed = Enum.GetValues<RechargeKind>().Where(k => k != RechargeKind.Custom).ToList();
        var on = new List<RechargeKind>();
        for (var i = 0; i < (reset.On?.Count ?? 0); i++)
        {
            if (!EnumNames.TryParse(reset.On![i]?.Trim(), out RechargeKind kind) || !allowed.Contains(kind))
            {
                AddError($"{path}.on[{i}]", string.Format(Strings.PackAllowedValues, string.Join(", ", allowed)));
            }
            else if (on.Contains(kind))
            {
                AddError($"{path}.on[{i}]", Strings.PackAllowsDuplicate);
            }
            else
            {
                on.Add(kind);
            }
        }

        return new CounterReset(idle, on);
    }
}
