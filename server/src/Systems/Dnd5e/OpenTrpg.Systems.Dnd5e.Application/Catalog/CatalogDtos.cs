using OpenTrpg.Core.Application.Requirements;
using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record AttributionDto(string Ruleset, string License, string Text);

public sealed record AbilityBonusDto(string Ability, int Bonus);

public sealed record ClassSummaryDto(
    string Index,
    string Name,
    int HitDie,
    IReadOnlyList<string> SavingThrows,
    string? SpellcastingAbility,
    bool IsSpellcaster,
    int SpellcastingLevel,
    bool IsPactCaster,
    string SubclassFlavor,
    string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public bool Auxiliary { get; init; }

    public IReadOnlyDictionary<string, string>? LocalizedNames { get; init; }

    public static ClassSummaryDto From(ClassDefinition c) => new(
        c.Index, c.Name, c.HitDie, c.SavingThrows, c.SpellcastingAbility, c.IsSpellcaster, c.SpellcastingLevel, c.IsPactCaster, c.SubclassFlavor, c.Source)
    {
        Auxiliary = c.IsAuxiliary,
        LocalizedNames = CatalogLocalizedNames.Parse(c.LocalizedNamesJson),
        Provenance = CatalogProvenance.Parse(c.ProvenanceJson),
    };
}

public sealed record FeatureDto(
    string Index,
    string Name,
    string ClassIndex,
    string? SubclassIndex,
    int Level,
    IReadOnlyList<string> Description)
{
    public CatalogProvenance? Provenance { get; init; }

    public string? Trigger { get; init; }

    public static FeatureDto From(FeatureDefinition f) => new(f.Index, f.Name, f.ClassIndex, f.SubclassIndex, f.Level, f.Description)
    {
        Trigger = ElementConditions.Trigger(f.Trigger),
        Provenance = CatalogProvenance.Parse(f.ProvenanceJson),
    };
}

public sealed record ClassLevelDto(
    int Level,
    int ProfBonus,
    int AbilityScoreBonuses,
    int? CantripsKnown,
    int? SpellsKnown,
    IReadOnlyList<int> SpellSlots,
    JsonElement ClassSpecific,
    IReadOnlyList<FeatureDto> Features);

public sealed record SubclassLevelDto(int Level, IReadOnlyList<FeatureDto> Features);

public sealed record SubclassDto(
    string Index,
    string Name,
    string Flavor,
    IReadOnlyList<string> Description,
    IReadOnlyList<SubclassLevelDto> Levels,
    string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public string? PrerequisitesText { get; init; }

    public IReadOnlyDictionary<string, string>? LocalizedNames { get; init; }

    public IReadOnlyList<PanelRow> Panel { get; init; } = [];
}

public sealed record ClassDetailDto(
    string Index,
    string Name,
    int HitDie,
    IReadOnlyList<string> SavingThrows,
    IReadOnlyList<string> ProficiencyNames,
    string? SpellcastingAbility,
    bool IsSpellcaster,
    int SpellcastingLevel,
    bool IsPactCaster,
    string SubclassFlavor,
    string StartingEquipmentText,
    StartingEquipmentDto? StartingEquipment,
    SkillChoicesDto SkillChoices,
    IReadOnlyList<ClassLevelDto> Levels,
    IReadOnlyList<SubclassDto> Subclasses)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Source { get; init; } = "srd";

    public IReadOnlyDictionary<string, string>? LocalizedNames { get; init; }

    public IReadOnlyList<string> ToolProficiencies { get; init; } = [];

    public IReadOnlyList<string> Description { get; init; } = [];

    public int SubclassLevel { get; init; }

    public bool HasLevelOneChoices { get; init; }

    public ClassSpellcastingDto? Spellcasting { get; init; }

    public bool Auxiliary { get; init; }

    public string? PrerequisitesText { get; init; }

    public bool CountsAsCasterLevel { get; init; }

    public ClassMulticlassingDto? Multiclassing { get; init; }

    public IReadOnlyList<PanelRow> Panel { get; init; } = [];

    public IReadOnlyList<ClassResourceDto> Resources { get; init; } = [];
}

public sealed record ClassSpellcastingDto(string Progression, string Preparation, bool Ritual, string? Focus)
{
    public IReadOnlyDictionary<int, int>? MaxSpellLevel { get; init; }

    public IReadOnlyList<int>? HitPointCost { get; init; }

    public string? UsesResource { get; init; }

    public IReadOnlyList<string> TreatAsRitual { get; init; } = [];

    public static ClassSpellcastingDto From(ClassSpellcastingInfo info) => new(info.Progression, info.Preparation, info.Ritual, info.Focus)
    {
        MaxSpellLevel = info.MaxSpellLevels,
        HitPointCost = info.HitPointCost,
        UsesResource = info.UsesResource,
        TreatAsRitual = info.TreatAsRitual ?? [],
    };
}

public sealed record ClassMulticlassingDto(
    IReadOnlyDictionary<string, int> Prerequisites,
    IReadOnlyList<string> Armor,
    IReadOnlyList<string> Weapons,
    IReadOnlyList<string> Tools,
    int Skills)
{
    public IReadOnlyList<IReadOnlyDictionary<string, int>> AnyOf { get; init; } = [];

    public IReadOnlyDictionary<int, MulticlassLevelProficiencies> ProficienciesByLevel { get; init; } = new Dictionary<int, MulticlassLevelProficiencies>();

    public string? PrerequisitesText { get; init; }

    public static ClassMulticlassingDto From(ClassMulticlassing m) => new(m.Prerequisites, m.Armor, m.Weapons, m.Tools, m.Skills)
    {
        AnyOf = m.AnyOf,
        ProficienciesByLevel = m.ProficienciesByLevel,
        PrerequisitesText = MulticlassRules.Missing(m, _ => 0),
    };
}

public sealed record ClassResourceDto(string Key, string Name, string Max, IReadOnlyDictionary<int, int>? MaxByLevel, string Recharge)
{
    public string? RechargeText { get; init; }

    public static ClassResourceDto From(OptionResource r) => new(r.Key, r.Name, r.Max, r.MaxByLevel, r.Recharge.ToString()) { RechargeText = r.RechargeText };
}

public sealed record SkillChoicesDto(int Choose, IReadOnlyList<string> From);

public sealed record TraitDto(string Index, string Name, IReadOnlyList<string> Description)
{
    public CatalogProvenance? Provenance { get; init; }

    public static TraitDto From(TraitDefinition t) => new(t.Index, t.Name, t.Description)
    {
        Provenance = CatalogProvenance.Parse(t.ProvenanceJson),
    };
}
