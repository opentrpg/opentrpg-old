using System.Text.Json.Nodes;
using static OpenTrpg.Systems.Dnd5e.Domain.Items.ItemJson;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public sealed partial record Dnd5eItemOverrides
{
    public string? DamageDice { get; init; }

    public string? DamageType { get; init; }

    public string? VersatileDice { get; init; }

    public IReadOnlyList<string>? Properties { get; init; }

    public int? RangeNormal { get; init; }

    public int? RangeLong { get; init; }

    public int? ArmorClassBase { get; init; }

    public bool? AddDexModifier { get; init; }

    public int? MaxDexBonus { get; init; }

    public int? StrengthMinimum { get; init; }

    public bool? StealthDisadvantage { get; init; }

    public ItemRarity? Rarity { get; init; }

    public bool? RequiresAttunement { get; init; }

    public int? AttackBonus { get; init; }

    public int? DamageBonus { get; init; }

    public IReadOnlyList<string>? Effects { get; init; }

    public IReadOnlyList<ItemModifier>? Modifiers { get; init; }

    public static Dnd5eItemOverrides Parse(string? json) => Parse(ItemJson.Parse(json));

    public static Dnd5eItemOverrides Parse(JsonObject? system)
    {
        var damage = Object(system, "damage");
        var range = Object(system, "range");
        var armor = Object(system, "armor");
        return new Dnd5eItemOverrides
        {
            Rarity = Rarity(system),
            RequiresAttunement = Bool(system, "requiresAttunement"),
            DamageDice = Text(damage, "dice"),
            DamageType = Text(damage, "type"),
            VersatileDice = Text(damage, "versatile"),
            Properties = Texts(system, "properties"),
            RangeNormal = Int(range, "normal"),
            RangeLong = Int(range, "long"),
            ArmorClassBase = Int(armor, "base"),
            AddDexModifier = Bool(armor, "addDex"),
            MaxDexBonus = Int(armor, "maxDex"),
            StrengthMinimum = Int(armor, "strengthMinimum"),
            StealthDisadvantage = Bool(armor, "stealthDisadvantage"),
            AttackBonus = Int(system, "attackBonus"),
            DamageBonus = Int(system, "damageBonus"),
            Effects = Texts(system, "effects"),
            Modifiers = Modifiers(system),
        };
    }

    public JsonObject? ToJson()
    {
        var json = new JsonObject();
        Put(json, "rarity", Rarity?.ToString());
        Put(json, "requiresAttunement", RequiresAttunement);
        Put(json, "damage", Group(("dice", DamageDice), ("type", DamageType), ("versatile", VersatileDice)));
        Put(json, "properties", Properties is null ? null : Array(Properties));
        Put(json, "range", Group(("normal", RangeNormal), ("long", RangeLong)));
        Put(json, "armor", Group(
            ("base", ArmorClassBase),
            ("addDex", AddDexModifier),
            ("maxDex", MaxDexBonus),
            ("strengthMinimum", StrengthMinimum),
            ("stealthDisadvantage", StealthDisadvantage)));
        Put(json, "attackBonus", AttackBonus);
        Put(json, "damageBonus", DamageBonus);
        Put(json, "effects", Effects is null ? null : Array(Effects));
        Put(json, "modifiers", Modifiers is null ? null : Array(Modifiers));
        return json.Count == 0 ? null : json;
    }

    public string? ToJsonString() => ToJson()?.ToJsonString();

    private static JsonObject? Group(params (string Name, object? Value)[] values)
    {
        var json = new JsonObject();
        foreach (var (name, value) in values)
        {
            Put(json, name, value);
        }

        return json.Count == 0 ? null : json;
    }

    private static void Put(JsonObject json, string name, object? value)
    {
        switch (value)
        {
            case null:
                return;
            case JsonNode node:
                json[name] = node;
                break;
            case string text:
                json[name] = text;
                break;
            case int number:
                json[name] = number;
                break;
            case bool flag:
                json[name] = flag;
                break;
            default:
                throw new ArgumentOutOfRangeException(nameof(value));
        }
    }
}
