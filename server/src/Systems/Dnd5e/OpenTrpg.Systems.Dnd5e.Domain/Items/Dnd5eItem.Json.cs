using System.Text.Json.Nodes;
using static OpenTrpg.Systems.Dnd5e.Domain.Items.ItemJson;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public sealed partial record Dnd5eItem
{
    private static readonly HashSet<string> RuleKeys = new(StringComparer.Ordinal)
    {
        "rarity", "requiresAttunement", "damage", "properties", "range", "armor", "attackBonus", "damageBonus", "effects", "modifiers",
    };

    public static Dnd5eItem Parse(string? json) => Parse(ItemJson.Parse(json));

    public static Dnd5eItem Parse(JsonObject? system)
    {
        if (system is null || system.Count == 0)
        {
            return None;
        }

        var damage = Object(system, "damage");
        var range = Object(system, "range");
        var armor = Object(system, "armor");
        var modifiers = (Modifiers(system) ?? []).ToList();
        if (Int(system, "attackBonus") is { } attack)
        {
            modifiers.Add(new ItemModifier(ItemModifierKind.AttackBonus, null, attack));
        }

        if (Int(system, "damageBonus") is { } damageBonus)
        {
            modifiers.Add(new ItemModifier(ItemModifierKind.DamageBonus, null, damageBonus));
        }

        return new Dnd5eItem
        {
            Rarity = Rarity(system),
            RequiresAttunement = Bool(system, "requiresAttunement") ?? false,
            DamageDice = Text(damage, "dice"),
            DamageType = Text(damage, "type"),
            VersatileDice = Text(damage, "versatile"),
            Properties = Texts(system, "properties") ?? [],
            RangeNormal = Int(range, "normal"),
            RangeLong = Int(range, "long"),
            ArmorClassBase = Int(armor, "base"),
            AddDexModifier = Bool(armor, "addDex") ?? false,
            MaxDexBonus = Int(armor, "maxDex"),
            StrengthMinimum = Int(armor, "strengthMinimum"),
            StealthDisadvantage = Bool(armor, "stealthDisadvantage") ?? false,
            Effects = Texts(system, "effects") ?? [],
            Modifiers = modifiers,
            Extra = new JsonObject(system.Where(p => !RuleKeys.Contains(p.Key)).Select(p => KeyValuePair.Create(p.Key, p.Value?.DeepClone()))),
        };
    }

    public JsonObject ToJson()
    {
        var json = new JsonObject
        {
            ["rarity"] = Rarity?.ToString(),
            ["requiresAttunement"] = RequiresAttunement,
            ["damage"] = DamageJson(),
            ["properties"] = Array(Properties),
            ["range"] = RangeJson(),
            ["armor"] = ArmorJson(),
            ["effects"] = Array(Effects),
            ["modifiers"] = Array(Modifiers),
        };
        foreach (var (key, value) in Extra.Where(p => !json.ContainsKey(p.Key)))
        {
            json[key] = value?.DeepClone();
        }

        return json;
    }

    public JsonObject ToEffectiveJson()
    {
        var json = new JsonObject
        {
            ["rarity"] = Rarity?.ToString(),
            ["requiresAttunement"] = RequiresAttunement,
            ["damage"] = DamageJson(),
            ["properties"] = Array(Properties),
            ["range"] = RangeJson(),
            ["armor"] = ArmorJson(),
            ["attackBonus"] = AttackBonus,
            ["damageBonus"] = DamageBonus,
            ["effects"] = Array(Effects),
            ["modifiers"] = Array(Modifiers),
        };
        foreach (var key in ItemModeSet.Keys.Where(Extra.ContainsKey))
        {
            json[key] = Extra[key]?.DeepClone();
        }

        return json;
    }

    public JsonObject ToSummaryJson() => new()
    {
        ["rarity"] = Rarity?.ToString(),
        ["requiresAttunement"] = RequiresAttunement,
    };

    private JsonObject? DamageJson() => DamageDice is { } dice
        ? new JsonObject { ["dice"] = dice, ["type"] = DamageType, ["versatile"] = VersatileDice }
        : null;

    private JsonObject? RangeJson() => RangeNormal is { } normal
        ? new JsonObject { ["normal"] = normal, ["long"] = RangeLong }
        : null;

    private JsonObject? ArmorJson() => ArmorClassBase is { } armorBase
        ? new JsonObject
        {
            ["base"] = armorBase,
            ["addDex"] = AddDexModifier,
            ["maxDex"] = MaxDexBonus,
            ["strengthMinimum"] = StrengthMinimum,
            ["stealthDisadvantage"] = StealthDisadvantage,
        }
        : null;
}
