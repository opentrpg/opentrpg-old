using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record EntityStatBlockPatch
{
    public string? Size { get; init; }

    public IReadOnlyDictionary<string, int> Speed { get; init; } = new Dictionary<string, int>();

    public IReadOnlyDictionary<string, int> Abilities { get; init; } = new Dictionary<string, int>();

    public IReadOnlyDictionary<string, int> Senses { get; init; } = new Dictionary<string, int>();

    public IReadOnlyList<EntityAttackRule> Attacks { get; init; } = [];

    public IReadOnlyList<string> DamageResistances { get; init; } = [];
}

public sealed record EntityToggleRule
{
    public string Key { get; init; } = string.Empty;

    public string Name { get; init; } = string.Empty;

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public string? Size { get; init; }

    public IReadOnlyDictionary<string, int> Speed { get; init; } = new Dictionary<string, int>();

    public bool BlocksEntering { get; init; }
}

public sealed record EntityEnhancementRule
{
    public IReadOnlyList<ItemModifier> Modifiers { get; init; } = [];

    public IReadOnlyList<string> Properties { get; init; } = [];

    public string? Text { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public int Sum(ItemModifierKind kind) => Modifiers.Where(m => m.Kind == kind).Sum(m => m.Value);
}

public sealed record EntityUpgradeRule
{
    public const int TextMaxLength = 500;

    public static IReadOnlyList<ItemModifierKind> BlockKinds { get; } = [ItemModifierKind.ArmorClassBonus, ItemModifierKind.SpeedBonus];

    public static IReadOnlyList<ItemModifierKind> EnhancementKinds { get; } = [ItemModifierKind.AttackBonus, ItemModifierKind.DamageBonus];

    public string Entity { get; init; } = string.Empty;

    public EntityStatBlockPatch? StatBlock { get; init; }

    public IReadOnlyList<ChoiceModifier> Modifiers { get; init; } = [];

    public IReadOnlyList<EntitySeatRule> Seats { get; init; } = [];

    public IReadOnlyList<EntitySlotRule> Slots { get; init; } = [];

    public IReadOnlyList<EntityToggleRule> Toggles { get; init; } = [];

    public EntityEnhancementRule? InstalledEnhancement { get; init; }

    [System.Text.Json.Serialization.JsonIgnore]
    public string? TextSource { get; init; }

    public static EntityUpgradeRule? Parse(string? json) =>
        EntityRuleJson.ParseAs<EntityUpgradeRule>(json) is { Entity.Length: > 0 } rule ? rule : null;
}

public sealed record AppliedEntityUpgrade(string Index, string Name, int Level, EntityUpgradeRule Rule)
{
    public OptionResource? Resource { get; init; }

    public string Label => Characters.ChoiceEffects.Label(Name, Level);
}

public sealed record EntityLabelledModifier(string Label, ChoiceModifier Modifier);

public sealed record EntityArmorClassPart(string Label, int Value);
