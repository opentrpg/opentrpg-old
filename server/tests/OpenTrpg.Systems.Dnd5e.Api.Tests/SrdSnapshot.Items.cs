using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

internal static partial class SrdSnapshot
{
    private static void WithRuleColumns(JsonObject row, ItemTemplate item)
    {
        row.Remove(nameof(ItemTemplate.SystemJson));
        row["WeightLb"] = row[nameof(ItemTemplate.Weight)]?.DeepClone();
        row.Remove(nameof(ItemTemplate.Weight));
        var rules = Dnd5eItem.Parse(item.SystemJson);
        Put(row, "Rarity", rules.Rarity);
        Put(row, "RequiresAttunement", rules.RequiresAttunement);
        Put(row, "DamageDice", rules.DamageDice);
        Put(row, "DamageType", rules.DamageType);
        Put(row, "VersatileDice", rules.VersatileDice);
        Put(row, "Properties", rules.Properties);
        Put(row, "RangeNormal", rules.RangeNormal);
        Put(row, "RangeLong", rules.RangeLong);
        Put(row, "ArmorClassBase", rules.ArmorClassBase);
        Put(row, "AddDexModifier", rules.AddDexModifier);
        Put(row, "MaxDexBonus", rules.MaxDexBonus);
        Put(row, "StrengthMinimum", rules.StrengthMinimum);
        Put(row, "StealthDisadvantage", rules.StealthDisadvantage);
        Put(row, "Effects", rules.Effects);
        Put(row, "Modifiers", rules.Modifiers);
        row["SystemDataJson"] = rules.Extra.Count == 0 ? null : rules.Extra.DeepClone();
    }

    private static void Put<T>(JsonObject row, string name, T value) => row[name] = JsonSerializer.SerializeToNode(value, ValueOptions);
}
