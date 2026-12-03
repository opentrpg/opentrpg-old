using System.Globalization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial record ChoiceEffects
{
    public static (IReadOnlyList<CounterEffect> Counters, IReadOnlyList<CounterSourceEffect> Sources) FeatureCounters(
        Dnd5eCharacter character,
        IEnumerable<FeatureDefinition> features)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(features);
        var reached = ReachedFeatures(character, features).ToList();
        return (
            [.. reached.SelectMany(f => f.Counters.Counters.Select(c => new CounterEffect(Label(f.Name, f.Level), f.ClassIndex, c)))],
            [.. reached.SelectMany(f => f.Counters.Sources.Select(s => new CounterSourceEffect(Label(f.Name, f.Level), s)))]);
    }

    public ContentTexts Texts { get; init; } = ContentTexts.Originals;

    public static string CounterRowLabel(CounterRule counter, CounterThreshold row, ContentTexts texts)
    {
        ArgumentNullException.ThrowIfNull(counter);
        ArgumentNullException.ThrowIfNull(row);
        ArgumentNullException.ThrowIfNull(texts);
        var name = texts.Name(counter.TextSource, counter.Localized, counter.Name).Name;
        return row.Label is { } label
            ? string.Format(CultureInfo.CurrentCulture, Strings.SheetCounterRowLabel, name, texts.For(counter.TextSource, row.Localized).Text("label", label))
            : string.Format(CultureInfo.CurrentCulture, Strings.SheetCounterRowFrom, name, row.At);
    }

    public IReadOnlyList<CounterEffect> DistinctCounters => [.. Counters.DistinctBy(c => c.Rule.Key, StringComparer.Ordinal)];

    public ChoiceEffects WithCounterRows(Dnd5eCharacter character)
    {
        ArgumentNullException.ThrowIfNull(character);
        if (Counters.Count == 0)
        {
            return this;
        }

        var modifiers = new List<FeatureModifier>();
        var grants = new List<GrantEffect>();
        foreach (var counter in DistinctCounters)
        {
            var value = character.CounterValue(counter.Rule.Key);
            foreach (var row in counter.Rule.Thresholds.Where(t => t.AppliesAt(value)))
            {
                var label = CounterRowLabel(counter.Rule, row, Texts);
                modifiers.AddRange(row.Modifiers.Select(m => FeatureModifier.From(label, m, counter.ClassIndex)));
                if (row.Grants is { HasSheetEffects: true } rowGrants)
                {
                    grants.Add(new GrantEffect(label, BreakdownSources.Feature, rowGrants));
                }
            }
        }

        return modifiers.Count == 0 && grants.Count == 0 ? this : this with { Modifiers = [.. Modifiers, .. modifiers], Grants = [.. Grants, .. grants] };
    }
}
