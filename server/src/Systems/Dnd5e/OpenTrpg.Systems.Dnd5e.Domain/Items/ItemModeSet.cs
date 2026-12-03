using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using static OpenTrpg.Systems.Dnd5e.Domain.Items.ItemJson;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public enum SwitchCost
{
    None,
    ObjectInteraction,
    BonusAction,
    Action,
    Custom,
}

public sealed record ItemModeRef(string Key, string Name)
{
    public JsonObject? Localized { get; init; }
}

public sealed record ItemMode(string Key, string Name, JsonObject Weapon)
{
    public string? ProficiencyAs { get; init; }

    public IReadOnlyList<ItemModifier> Modifiers { get; init; } = [];

    public JsonObject? Localized { get; init; }

    public WeaponRules Rules => WeaponRules.Parse(Weapon.ToJsonString());
}

public sealed record ItemModeSet(IReadOnlyList<ItemMode> Modes, string DefaultMode, SwitchCost SwitchCost, string? SwitchText)
{
    public const string ModesKey = "modes";
    public const string DefaultModeKey = "defaultMode";
    public const string SwitchCostKey = "switchCost";
    public const string SwitchTextKey = "switchText";
    public const int MinModes = 2;
    public const int MaxModes = 6;
    public const int SwitchTextMaxLength = 200;

    public static IReadOnlyList<string> Keys { get; } = [ModesKey, DefaultModeKey, SwitchCostKey, SwitchTextKey];

    public IReadOnlyList<ItemModeRef> Refs => [.. Modes.Select(m => new ItemModeRef(m.Key, m.Name) { Localized = m.Localized })];

    public bool Has(string? key) => Modes.Any(m => m.Key == key);

    public ItemMode Active(string? key) =>
        Modes.FirstOrDefault(m => m.Key == key) ?? Modes.FirstOrDefault(m => m.Key == DefaultMode) ?? Modes[0];

    public static ItemModeSet? Of(JsonObject? system)
    {
        if (system?[ModesKey] is not JsonArray array)
        {
            return null;
        }

        var modes = array.OfType<JsonObject>()
            .Where(m => Text(m, "key") is not null && Object(m, "weapon") is not null)
            .Select(m => new ItemMode(Text(m, "key")!, Text(m, "name") ?? Text(m, "key")!, Object(m, "weapon")!)
            {
                ProficiencyAs = Text(m, "proficiencyAs"),
                Modifiers = ItemJson.Modifiers(m) ?? [],
                Localized = Object(m, "localized")?.DeepClone() as JsonObject,
            })
            .ToList();
        if (modes.Count == 0)
        {
            return null;
        }

        var cost = Text(system, SwitchCostKey) is { } text && Enum.TryParse<SwitchCost>(text, out var parsed) && Enum.IsDefined(parsed)
            ? parsed
            : SwitchCost.None;
        return new ItemModeSet(modes, Text(system, DefaultModeKey) ?? modes[0].Key, cost, Text(system, SwitchTextKey));
    }
}
