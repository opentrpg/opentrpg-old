using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private List<CounterThreshold>? CounterThresholds(string path, List<PackCounterThresholdJson?>? rows)
    {
        if (rows is not { Count: >= 1 and <= CounterRule.MaxThresholds })
        {
            AddError(path, string.Format(Strings.PackCounterThresholdsRange, CounterRule.MaxThresholds));
            return null;
        }

        var result = new List<CounterThreshold>();
        var valid = true;
        int? previous = null;
        ForEach(path, rows, (rowPath, row) =>
        {
            var at = RequiredInt($"{rowPath}.at", row.At, 1, CounterRule.MaxValue);
            var until = OptionalInt($"{rowPath}.until", row.Until, 1, CounterRule.MaxValue);
            if (at is { } low && previous is { } before && low <= before)
            {
                AddError($"{rowPath}.at", Strings.PackCounterThresholdOrder);
                valid = false;
            }

            if (at is { } start && until is { } end && end <= start)
            {
                AddError($"{rowPath}.until", Strings.PackCounterUntilAfterAt);
                valid = false;
            }

            var label = row.Label is null ? null : RequiredText($"{rowPath}.label", row.Label, CounterRule.LabelMaxLength);
            var modifiers = row.Modifiers is null ? null : ChoiceModifiers($"{rowPath}.modifiers", row.Modifiers);
            var grants = new Dictionary<string, object?>();
            SheetGrants(rowPath, new PackGrantsJson { NaturalWeapons = row.NaturalWeapons }, grants);
            previous = at ?? previous;
            if (at is null)
            {
                valid = false;
                return;
            }

            result.Add(new CounterThreshold(
                at.Value,
                until,
                label,
                modifiers is null or "[]" ? null : modifiers,
                grants.Count == 0 ? null : LevelChoiceJson.Serialize(grants))
            {
                Localized = Nested(rowPath, row, row.Localized),
            });
        });
        return valid && result.Count == rows.Count ? result : null;
    }

    internal static IReadOnlySet<string> CounterKeysOf(IEnumerable<string?> json) =>
        json.SelectMany(j => CounterSet.Parse(j).Counters.Select(c => c.Key)).ToHashSet(StringComparer.Ordinal);

    private void CheckCounterReferences(ContentPackRows rows)
    {
        var known = _counterKeys.Concat(_context.CounterKeys ?? new HashSet<string>()).ToHashSet(StringComparer.Ordinal);
        var panelKeys = rows.Classes.Select(c => (Path: $"classes.{c.Index}.panel", c.PanelJson))
            .Concat(rows.Subclasses.Select(s => (Path: $"subclasses.{s.Index}.panel", s.PanelJson)))
            .SelectMany(p => PanelRow.ParseAll(p.PanelJson).SelectMany(r => r.Effects ?? [])
                .Where(e => e.Kind == PanelEffectKinds.Counter && e.Key is not null)
                .Select(e => (p.Path, Key: e.Key!)));
        var conditionKeys = _conditionReferences
            .Where(r => r.Reference.Kind == ConditionReferenceKinds.Counter)
            .Select(r => (r.Path, r.Reference.Key));
        foreach (var (path, key) in _counterReferences.Concat(panelKeys).Concat(conditionKeys))
        {
            if (!known.Contains(key))
            {
                AddError(path, string.Format(Strings.PackCounterUnknown, key, string.Join(", ", known.Order(StringComparer.Ordinal))));
            }
        }
    }
}
