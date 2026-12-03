using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using static OpenTrpg.Systems.Dnd5e.Domain.Items.ItemJson;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public static class Dnd5eItemUses
{
    public const string Key = "uses";

    public static GrantUses? Of(JsonObject? json)
    {
        var uses = Object(json, Key);
        return Int(uses, "max") is { } max and >= GrantUses.MinMax and <= GrantUses.MaxMax
            && Text(uses, "recharge") is { } name && Enum.GetNames<RechargeKind>().Contains(name, StringComparer.Ordinal)
            ? new GrantUses(max, Enum.Parse<RechargeKind>(name)) { RechargeText = Text(uses, "rechargeText"), Regain = Text(uses, "regain"), Localized = Object(uses, "localized")?.DeepClone() as JsonObject }
            : null;
    }

    public static JsonObject ToJson(GrantUses uses)
    {
        ArgumentNullException.ThrowIfNull(uses);
        var json = new JsonObject { ["max"] = uses.Max, ["recharge"] = uses.Recharge.ToString() };
        if (uses.RechargeText is { } text)
        {
            json["rechargeText"] = text;
        }

        if (uses.Regain is { } regain)
        {
            json["regain"] = regain;
        }

        if (uses.Localized is { } localized)
        {
            json["localized"] = localized.DeepClone();
        }

        return json;
    }

    extension(EffectiveItem item)
    {
        public GrantUses? Uses => Of(item.System);
    }

    extension(CharacterItem entry)
    {
        public GrantUses? Uses => Of(ItemJson.Parse(entry.SystemStateJson));

        public string WithUses(GrantUses uses)
        {
            var state = ItemJson.Parse(entry.SystemStateJson);
            state[Key] = ToJson(uses);
            return state.ToJsonString();
        }
    }
}
