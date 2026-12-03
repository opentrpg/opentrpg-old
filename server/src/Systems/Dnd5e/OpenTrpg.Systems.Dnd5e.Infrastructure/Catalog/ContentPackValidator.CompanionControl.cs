using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private CompanionRule CompanionControlOf(string path, PackCompanionJson companion, CompanionRule rule) => rule with
    {
        Turn = Closed($"{path}.turn", companion.Turn, CompanionRule.Turns, required: false),
        Command = companion.Command is { } command
            ? Closed($"{path}.command.cost", command.Cost, CompanionRule.CommandCosts, required: true) is { } cost ? new CompanionCommand(cost, command.OncePerTurn == true) : null
            : null,
        SharedPerRound = CompanionSharedOf($"{path}.sharedPerRound", companion.SharedPerRound),
        WithoutOrders = companion.WithoutOrders is { } orders ? CompanionWithoutOrdersOf($"{path}.withoutOrders", orders) : null,
        SpellChannel = companion.SpellChannel is { } channel
            ? new CompanionSpellChannel(channel.ExcludeTouch == true, NullableText($"{path}.spellChannel.text", channel.Text, CompanionRule.FeatureTextMaxLength, TextKind.Rich))
            {
                Localized = Nested($"{path}.spellChannel", channel, channel.Localized),
            }
            : null,
    };

    private List<CompanionSharedCounter> CompanionSharedOf(string path, List<PackCompanionSharedJson?>? shared)
    {
        var counters = new List<CompanionSharedCounter>();
        if (shared?.Count > CompanionRule.MaxSharedCounters)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, CompanionRule.MaxSharedCounters));
        }

        ForEach(path, shared, (counterPath, counter) =>
        {
            var key = ModeKey($"{counterPath}.key", counter.Key);
            var label = RequiredText($"{counterPath}.label", counter.Label, ShortTextMaxLength);
            var count = counter.Count ?? 1;
            if (count is < 1 or > CompanionRule.MaxSharedCount)
            {
                AddError($"{counterPath}.count", string.Format(Strings.PackBetween, 1, CompanionRule.MaxSharedCount));
            }
            else if (key is not null && counters.Any(c => c.Key == key))
            {
                AddError($"{counterPath}.key", Strings.PackAllowsDuplicate);
            }
            else if (key is not null)
            {
                counters.Add(new CompanionSharedCounter(key, label, count) { Localized = Nested(counterPath, counter, counter.Localized) });
            }
        });
        return counters;
    }

    private CompanionWithoutOrders CompanionWithoutOrdersOf(string path, PackCompanionWithoutOrdersJson orders)
    {
        var when = new List<string>();
        if (orders.When is not { Count: > 0 })
        {
            AddError($"{path}.when", Strings.PackRequiredField);
        }

        ForEachText($"{path}.when", orders.When, (whenPath, value) =>
        {
            if (Closed(whenPath, value, CompanionRule.WithoutOrdersWhen, required: true) is not { } item)
            {
                return;
            }

            if (when.Contains(item))
            {
                AddError(whenPath, Strings.PackAllowsDuplicate);
            }
            else
            {
                when.Add(item);
            }
        });
        return new CompanionWithoutOrders(when, RequiredText($"{path}.text", orders.Text, CompanionRule.FeatureTextMaxLength, TextKind.Rich))
        {
            Localized = Nested(path, orders, orders.Localized),
        };
    }
}
