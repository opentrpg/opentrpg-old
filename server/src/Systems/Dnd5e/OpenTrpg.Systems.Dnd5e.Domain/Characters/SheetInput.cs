using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record SheetInput(
    Dnd5eCharacter Character,
    IReadOnlyList<ClassInfo> Classes,
    RaceInfo? Race,
    SubraceInfo? Subrace,
    IReadOnlyList<SkillInfo> Skills,
    EquippedGear? Gear = null,
    ChoiceEffects? Choices = null)
{
    public EntityOccupancyFacts? Occupancy { get; init; }
}

public sealed record ClassInfo
{
    private static readonly IReadOnlyList<int> NoSlots = new int[ClassLevel.SpellSlotLevels];

    public required string Index { get; init; }

    public string? Name { get; init; }

    public int HitDie { get; init; }

    public string? SpellcastingAbility { get; init; }

    public int SpellcastingLevel { get; init; }

    public bool IsPactCaster { get; init; }

    public bool PreparesSpells { get; init; }

    public IReadOnlyDictionary<int, IReadOnlyList<int>> SpellSlotsByLevel { get; init; } = new Dictionary<int, IReadOnlyList<int>>();

    public IReadOnlyDictionary<int, int> CantripsByLevel { get; init; } = new Dictionary<int, int>();

    public int SpellcastingFromLevel { get; init; } = 1;

    public SubclassSpellcasting? SubclassSpellcasting { get; init; }

    public ClassSpellcastingInfo? Casting { get; init; }

    public bool CountsAsCasterLevel { get; init; }

    public IReadOnlyList<ClassSaveDc> SaveDcs { get; init; } = [];

    public bool CastsAt(int classLevel) => SpellcastingAbility is not null && classLevel >= SpellcastingFromLevel;

    public bool HasSpellsAt(int classLevel) =>
        SpellcastingLevel > 0
        || IsPactCaster
        || SubclassSpellcasting is not null
        || Casting is { WithoutSlots: true }
        || Casting?.MaxSpellLevelAt(classLevel) > 0
        || CantripsByLevel.GetValueOrDefault(classLevel) > 0
        || SlotsByLevel(classLevel).Any(s => s > 0);

    public ClassInfo WithSubclassSpellcasting(SubclassSpellcasting? spellcasting)
    {
        if (spellcasting is null || SpellcastingLevel > 0 || IsPactCaster || SpellSlotsByLevel.Values.Any(row => row.Any(s => s > 0)))
        {
            return this;
        }

        var cantripCaster = SpellcastingAbility is not null;
        return this with
        {
            SpellcastingAbility = SpellcastingAbility ?? spellcasting.Ability,
            SpellcastingLevel = spellcasting.SpellcastingLevel,
            IsPactCaster = spellcasting.IsPact,
            SpellcastingFromLevel = cantripCaster ? SpellcastingFromLevel : spellcasting.FromLevel,
            SubclassSpellcasting = spellcasting,
            SpellSlotsByLevel = Enumerable.Range(1, 20).ToDictionary(l => l, spellcasting.SlotsAt),
        };
    }

    public int? CantripsKnownAt(int classLevel) =>
        SubclassSpellcasting?.CantripsKnownAt(classLevel) ?? (CantripsByLevel.TryGetValue(classLevel, out var cantrips) ? cantrips : null);

    public IReadOnlyList<int> SlotsByLevel(int level) =>
        SpellSlotsByLevel.TryGetValue(level, out var slots) ? slots : NoSlots;

    public static ClassInfo From(ClassDefinition definition, IEnumerable<ClassLevel> levels)
    {
        ArgumentNullException.ThrowIfNull(definition);
        ArgumentNullException.ThrowIfNull(levels);

        var own = levels.Where(l => l.ClassIndex == definition.Index).ToList();
        return new ClassInfo
        {
            Index = definition.Index,
            Name = definition.Name,
            HitDie = definition.HitDie,
            SpellcastingAbility = definition.SpellcastingAbility,
            SpellcastingLevel = definition.SpellcastingLevel,
            IsPactCaster = definition.IsPactCaster,
            PreparesSpells = definition.PreparesSpells,
            Casting = definition.Spellcasting,
            CountsAsCasterLevel = definition.IsAuxiliary && definition.CountsAsCasterLevel,
            SaveDcs = definition.SaveDcs,
            SpellcastingFromLevel = FirstCastingLevel(definition, own),
            SpellSlotsByLevel = own
                .GroupBy(l => l.Level)
                .ToDictionary(g => g.Key, g => g.First().SpellSlots),
            CantripsByLevel = levels
                .Where(l => l.ClassIndex == definition.Index && l.CantripsKnown > 0)
                .GroupBy(l => l.Level)
                .ToDictionary(g => g.Key, g => g.First().CantripsKnown ?? 0),
        };
    }

    private static int FirstCastingLevel(ClassDefinition definition, IReadOnlyList<ClassLevel> levels) =>
        levels
            .Where(l => l.SpellSlots.Any(s => s > 0) || l.CantripsKnown > 0 || l.SpellsKnown > 0 || definition.Spellcasting?.MaxSpellLevelAt(l.Level) > 0)
            .Select(l => l.Level)
            .DefaultIfEmpty(1)
            .Min();
}

public sealed record ActiveModifier(string ItemName, ItemModifier Modifier, bool FromWeapon);

public sealed record EquippedGear(int? ArmorClassBase, bool AddDexModifier, int? MaxDexBonus, bool HasShield)
{
    public static EquippedGear None { get; } = new(null, false, null, false);

    public bool WearsArmor => ArmorClassBase is not null;

    public int ShieldArmorClass { get; init; } = SheetCalculator.ShieldBonus;

    public IReadOnlyList<ActiveModifier> Modifiers { get; init; } = [];

    public string? ArmorName { get; init; }

    public string? ShieldName { get; init; }

    public string? ArmorSubcategory { get; init; }

    public string? ArmorIndex { get; init; }

    public int? ArmorStrengthMinimum { get; init; }

    public static EquippedGear From(ItemTemplate? armor, bool hasShield) => armor?.Dnd5e.ArmorClassBase is { } armorClass
        ? new EquippedGear(armorClass, armor.Dnd5e.AddDexModifier, armor.Dnd5e.MaxDexBonus, hasShield) { ArmorName = armor.Name, ArmorSubcategory = armor.Subcategory, ArmorIndex = armor.Index, ArmorStrengthMinimum = armor.Dnd5e.StrengthMinimum }
        : None with { HasShield = hasShield };

    public static EquippedGear From(EffectiveItem? armor, bool hasShield) => armor?.Dnd5e.ArmorClassBase is { } armorClass
        ? new EquippedGear(armorClass, armor.Dnd5e.AddDexModifier, armor.Dnd5e.MaxDexBonus, hasShield) { ArmorName = armor.Name, ArmorSubcategory = armor.Subcategory, ArmorStrengthMinimum = armor.Dnd5e.StrengthMinimum }
        : None with { HasShield = hasShield };

    public static EquippedGear FromEquipped(IEnumerable<EffectiveItem> equipped)
    {
        ArgumentNullException.ThrowIfNull(equipped);
        return FromEquipped(equipped.Select(i => (i, false)));
    }

    public static EquippedGear FromEquipped(IEnumerable<(EffectiveItem Item, bool Attuned)> equipped)
    {
        ArgumentNullException.ThrowIfNull(equipped);
        var items = equipped.ToList();
        var shield = items.Select(i => i.Item).FirstOrDefault(i => i.Kind == ItemCategory.Shield);
        return From(items.Select(i => i.Item).FirstOrDefault(i => i.Kind == ItemCategory.Armor), shield is not null) with
        {
            ShieldArmorClass = shield?.Dnd5e.ArmorClassBase ?? SheetCalculator.ShieldBonus,
            ShieldName = shield?.Name,
            Modifiers = items
                .Where(i => i.Item.Dnd5e.IsActive(equipped: true, i.Attuned))
                .SelectMany(i => i.Item.Dnd5e.Modifiers.Select(m => new ActiveModifier(i.Item.Name, m, i.Item.Kind == ItemCategory.Weapon)))
                .ToList(),
        };
    }
}

internal static class AbilityBonusJson
{
    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web);

    public static IReadOnlyList<AbilityBonus> Parse(string json)
    {
        try
        {
            return JsonSerializer.Deserialize<List<AbilityBonus>>(json, Options) ?? [];
        }
        catch (JsonException)
        {
            return [];
        }
    }
}
