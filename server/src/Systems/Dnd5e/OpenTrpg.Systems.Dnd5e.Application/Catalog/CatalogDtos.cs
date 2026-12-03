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

    public string? Color { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static ClassSummaryDto From(ClassDefinition c, ContentTexts texts)
    {
        var t = texts.For(c.Source, c.LocalizedJson);
        return new(
            c.Index, t.Text("name", c.Name), c.HitDie, c.SavingThrows, c.SpellcastingAbility, c.IsSpellcaster, c.SpellcastingLevel, c.IsPactCaster,
            t.Text("subclassFlavor", c.SubclassFlavor), c.Source)
        {
            Auxiliary = c.IsAuxiliary,
            Color = c.Color,
            Provenance = CatalogProvenance.Parse(c.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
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

    public string? Sound { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static FeatureDto From(FeatureDefinition f, ContentTexts texts)
    {
        var t = texts.For(f.Source, f.LocalizedJson);
        return new(f.Index, t.Text("name", f.Name), f.ClassIndex, f.SubclassIndex, f.Level, t.Paragraphs("description", f.Description))
        {
            Trigger = ElementConditions.Trigger(t.NullableText("trigger", f.Trigger)),
            Sound = f.Sound,
            Provenance = CatalogProvenance.Parse(f.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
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

public sealed record SubclassLevelDto(int Level, IReadOnlyList<FeatureDto> Features)
{
    public OriginGrantsDto? Grants { get; init; }
}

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

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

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

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public IReadOnlyList<string> ToolProficiencies { get; init; } = [];

    public IReadOnlyList<string> Description { get; init; } = [];

    public int SubclassLevel { get; init; }

    public bool HasLevelOneChoices { get; init; }

    public ClassSpellcastingDto? Spellcasting { get; init; }

    public PreparedParts? PreparedAtLevelOne { get; init; }

    public int? SpellbookStartingSpells { get; init; }

    public bool Auxiliary { get; init; }

    public string? PrerequisitesText { get; init; }

    public bool CountsAsCasterLevel { get; init; }

    public ClassMulticlassingDto? Multiclassing { get; init; }

    public IReadOnlyList<PanelRow> Panel { get; init; } = [];

    public string? Color { get; init; }

    public IReadOnlyList<ClassResourceDto> Resources { get; init; } = [];
}

public sealed record SkillChoicesDto(int Choose, IReadOnlyList<string> From);

public sealed record TraitDto(string Index, string Name, IReadOnlyList<string> Description)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static TraitDto From(TraitDefinition trait, ContentTexts texts)
    {
        var t = texts.For(trait.Source, trait.LocalizedJson);
        return new(trait.Index, t.Text("name", trait.Name), t.Paragraphs("description", trait.Description))
        {
            Provenance = CatalogProvenance.Parse(trait.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
}
