using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class SheetCalculator
{
    private sealed partial class Run
    {
        private List<SheetCounter> _counters = [];
        private List<SheetCounterAction> _counterActions = [];

        private void CalculateCounters()
        {
            _counters = [];
            foreach (var counter in _choices.DistinctCounters)
            {
                var rule = counter.Rule;
                int? max = rule.Max is { } text && Formula.Parse(text, ResourceFormulas.Vocabulary).Formula is { } formula
                    && formula.Evaluate(Variables(counter.ClassIndex)) is { IsFixed: true } evaluated
                    ? Math.Clamp(evaluated.Min, 0, CounterRule.MaxValue)
                    : null;
                var value = _character.CounterValue(rule.Key);
                var sources = rule.Sources
                    .Concat(_choices.CounterSources.Where(s => s.Rule.Counter == rule.Key).Select(s => s.Rule.On))
                    .Distinct()
                    .Order()
                    .ToList();
                _counters.Add(new SheetCounter(
                    rule.Key,
                    rule.Name,
                    value,
                    max,
                    sources,
                    rule.Reset,
                    [.. rule.Thresholds.Select(t => new SheetCounterThreshold(t.At, t.Until, t.Label, t.AppliesAt(value)))])
                {
                    Rule = rule,
                });
            }

            _counterActions = [.. _choices.DistinctCounterActions
                .Where(a => _counters.Any(c => c.Key == a.Rule.Counter))
                .Select(a => new SheetCounterAction(
                    a.Rule.Key,
                    a.Rule.Name,
                    a.Rule.Counter,
                    a.Rule.Add,
                    a.Rule.Timing,
                    a.ClassIndex,
                    a.Rule.Uses is null ? null : a.Rule.ResourceKey)
                {
                    Rule = a.Rule,
                })];
        }
    }
}
