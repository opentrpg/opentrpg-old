using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum SpellCategory
{
    Utility,
    Healing,
    Damage,
    Control,
    Buff,
    Defense,
    Summoning,
}

public static class SpellCategories
{
    public const int MaxLength = 16;

    public static SpellCategory Derive(bool heals, bool dealsDamage, bool hasSavingThrow) =>
        heals ? SpellCategory.Healing
        : dealsDamage ? SpellCategory.Damage
        : hasSavingThrow ? SpellCategory.Control
        : SpellCategory.Utility;

    public static SpellCategory? TryParse(string? value) =>
        !string.IsNullOrWhiteSpace(value)
        && !int.TryParse(value, out _)
        && Enum.TryParse<SpellCategory>(value.Trim(), ignoreCase: true, out var category)
        && Enum.IsDefined(category)
            ? category
            : null;
}
