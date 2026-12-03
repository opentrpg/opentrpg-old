namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed partial record PanelRow
{
    public static IReadOnlyList<PanelRow> Merge(IReadOnlyList<PanelRow> classRows, IReadOnlyList<PanelRow> subclassRows)
    {
        ArgumentNullException.ThrowIfNull(classRows);
        ArgumentNullException.ThrowIfNull(subclassRows);
        var result = classRows.ToList();
        foreach (var row in subclassRows)
        {
            var index = result.FindIndex(r => r.Id == row.Id);
            if (index < 0)
            {
                result.Add(row);
            }
            else
            {
                result[index] = result[index].MergeWith(row);
            }
        }

        return result;
    }

    private PanelRow MergeWith(PanelRow other) => this with
    {
        Feature = other.Feature ?? Feature,
        MinLevel = other.MinLevel ?? MinLevel,
        MaxLevel = other.MaxLevel ?? MaxLevel,
        ActionKind = other.ActionKind ?? ActionKind,
        Icon = other.Icon ?? Icon,
        Resource = other.Resource ?? Resource,
        Spend = other.Spend ?? Spend,
        Targets = other.Targets ?? Targets,
        ByLevel = other.ByLevel ?? ByLevel,
        Scale = other.ByLevel is null ? Scale : other.Scale,
        Bonus = other.Bonus ?? Bonus,
        Crit = other.Crit || Crit,
        Label = other.Label ?? Label,
        LocalizedLabel = other.LocalizedLabel ?? LocalizedLabel,
        Cost = other.Cost ?? Cost,
        Effects = other.Effects ?? Effects,
        Text = other.Text ?? Text,
        LocalizedText = other.LocalizedText ?? LocalizedText,
        Values = MergeMaps(Values, other.Values),
        Source = other.Source ?? Source,
        Filter = other.Filter ?? Filter,
        Labels = MergeMaps(Labels, other.Labels),
        LocalizedLabels = MergeLocalized(LocalizedLabels, other.LocalizedLabels),
    };

    private static IReadOnlyDictionary<string, T>? MergeMaps<T>(IReadOnlyDictionary<string, T>? first, IReadOnlyDictionary<string, T>? second)
    {
        if (first is null || second is null)
        {
            return second ?? first;
        }

        var merged = first.ToDictionary(StringComparer.Ordinal);
        foreach (var (key, value) in second)
        {
            merged[key] = value;
        }

        return merged;
    }

    private static IReadOnlyDictionary<string, IReadOnlyDictionary<string, string>>? MergeLocalized(
        IReadOnlyDictionary<string, IReadOnlyDictionary<string, string>>? first,
        IReadOnlyDictionary<string, IReadOnlyDictionary<string, string>>? second)
    {
        if (first is null || second is null)
        {
            return second ?? first;
        }

        var merged = first.ToDictionary(StringComparer.Ordinal);
        foreach (var (language, texts) in second)
        {
            merged[language] = MergeMaps(merged.GetValueOrDefault(language), texts)!;
        }

        return merged;
    }
}
