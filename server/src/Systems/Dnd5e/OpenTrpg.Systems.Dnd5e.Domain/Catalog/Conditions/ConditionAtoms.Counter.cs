using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static partial class ConditionAtoms
{
    public const string CounterKey = "counter";

    private static IEnumerable<ConditionAtom> CounterAtoms() =>
    [
        new(CounterKey, ConditionScope.Sheet)
        {
            Label = () => Strings.ConditionAtomCounter,
            Parse = ConditionRanges.Parse,
            Evaluate = (v, c) => ConditionRanges.Within(v, c.Sheet.Counters.GetValueOrDefault(ConditionRanges.Key(v))),
            Describe = (v, negated) => ConditionRanges.Describe(
                v, negated, Strings.ConditionTextCounterBetween, Strings.ConditionTextCounterAtLeast, Strings.ConditionTextCounterAtMost),
            Schema = ConditionRanges.Schema,
            References = v => [new ConditionReference(ConditionReferenceKinds.Counter, ConditionRanges.Key(v))],
        },
    ];
}
