using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdCreatures
{
    private static CreatureUsageDto? Usage(JsonElement e)
    {
        if (e.ValueKind != JsonValueKind.Object || !e.TryGetProperty("usage", out var usage) || usage.ValueKind != JsonValueKind.Object)
        {
            return null;
        }

        return Text(usage, "type") switch
        {
            "recharge on roll" => new CreatureUsageDto(null, null, new CreatureRechargeRollDto(Text(usage, "dice")!, (int)Number(usage, "min_value")!)),
            "per day" => new CreatureUsageDto((int)Number(usage, "times")!, "Day", null),
            "recharge after rest" => new CreatureUsageDto(1, Names(usage, "rest_types").Contains("short") ? "ShortRest" : "LongRest", null),
            var type => throw new InvalidOperationException($"Creature usage '{type}' has no mapping."),
        };
    }
}
