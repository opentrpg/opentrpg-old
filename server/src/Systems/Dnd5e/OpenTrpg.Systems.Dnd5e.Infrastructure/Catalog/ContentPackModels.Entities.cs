namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackEntityJson
{
    public string? Key { get; set; }

    public string? Kind { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackShortNameTextsJson?>? Localized { get; set; }

    public List<string?>? Types { get; set; }

    public PackEntityStatBlockJson? StatBlock { get; set; }

    public List<PackEntitySeatJson?>? Seats { get; set; }

    public List<PackEntitySharedDamageJson?>? SharedDamage { get; set; }

    public PackEntityFormsJson? Forms { get; set; }

    public PackEntityInsideJson? WhileInside { get; set; }

    public PackEntityControlJson? Control { get; set; }

    public PackEntityWithoutPilotJson? WithoutPilot { get; set; }

    public string? OnZero { get; set; }

    public PackEntityRepairsJson? Repairs { get; set; }

    public PackEntityReplacementJson? Replacement { get; set; }

    public List<PackEntitySlotJson?>? Slots { get; set; }

    public List<PackEntitySlotLimitJson?>? SlotLimits { get; set; }

    public string? ChangeWindow { get; set; }
}

internal sealed class PackEntityStatBlockJson
{
    public string? Size { get; set; }

    public string? ArmorClass { get; set; }

    public string? HitPoints { get; set; }

    public Dictionary<string, int?>? Speed { get; set; }

    public Dictionary<string, int?>? Abilities { get; set; }

    public List<string?>? DamageResistances { get; set; }

    public List<string?>? DamageImmunities { get; set; }

    public List<string?>? ConditionImmunities { get; set; }

    public Dictionary<string, int?>? Senses { get; set; }

    public List<PackEntityAttackJson?>? Attacks { get; set; }
}

internal sealed class PackEntityAttackJson
{
    public string? Name { get; set; }

    public Dictionary<string, PackShortNameTextsJson?>? Localized { get; set; }

    public string? Range { get; set; }

    public List<PackEntityDamageJson?>? Damage { get; set; }
}

internal sealed class PackEntityDamageJson
{
    public string? Dice { get; set; }

    public string? Type { get; set; }
}

internal sealed class PackEntitySeatJson
{
    public string? Key { get; set; }

    public string? Role { get; set; }

    public int? Count { get; set; }

    public List<string?>? Sizes { get; set; }

    public int? FromLevel { get; set; }

    public PackEntityMoveJson? Enter { get; set; }

    public PackEntityMoveJson? Exit { get; set; }

    public string? Cover { get; set; }

    public PackEntityInsideJson? WhileInside { get; set; }
}

internal sealed class PackEntityMoveJson
{
    public string? Cost { get; set; }
}

internal sealed class PackEntitySharedDamageJson
{
    public string? Role { get; set; }

    public string? Fraction { get; set; }
}

internal sealed class PackEntityFormsJson
{
    public List<string?>? CreatureIndexes { get; set; }
}

internal sealed class PackEntityInsideJson
{
    public PackEntityMergeJson? Merge { get; set; }

    public PackEntitySuspendJson? Suspend { get; set; }

    public List<PackChoiceModifierJson?>? Modifiers { get; set; }
}

internal sealed class PackEntityMergeJson
{
    public string? ArmorClass { get; set; }

    public string? HitPoints { get; set; }

    public string? Speed { get; set; }

    public string? Size { get; set; }

    public Dictionary<string, string?>? Abilities { get; set; }

    public string? SavingThrows { get; set; }

    public string? Skills { get; set; }

    public string? Resistances { get; set; }

    public string? Attacks { get; set; }

    public string? Spellcasting { get; set; }
}

internal sealed class PackEntitySuspendJson
{
    public List<string?>? Features { get; set; }

    public List<string?>? ModifierKinds { get; set; }

    public bool? Armor { get; set; }
}
