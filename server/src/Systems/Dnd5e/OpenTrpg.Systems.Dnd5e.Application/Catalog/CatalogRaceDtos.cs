using System.Text.Json;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;


namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record RaceSummaryDto(
    string Index,
    string Name,
    int Speed,
    string Size,
    IReadOnlyList<AbilityBonusDto> AbilityBonuses,
    IReadOnlyList<string> SubraceIndexes,
    string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }
}

public sealed record SubraceDto(
    string Index,
    string Name,
    string Description,
    IReadOnlyList<AbilityBonusDto> AbilityBonuses,
    IReadOnlyList<TraitDto> Traits)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public RaceChoicesDto? Choices { get; init; }

    public IReadOnlyList<string> Resistances { get; init; } = [];

    public int? Speed { get; init; }

    public OriginGrantsDto? Grants { get; init; }

    public HeightWeightDto? HeightWeight { get; init; }

    public string Source { get; init; } = "srd";
}

public sealed record HeightWeightDto(int BaseHeightInches, string HeightModifier, int BaseWeightPounds, string WeightModifier)
{
    public static HeightWeightDto? From(HeightWeightTable? table) =>
        table is null ? null : new HeightWeightDto(table.BaseHeightInches, table.HeightModifier, table.BaseWeightPounds, table.WeightModifier);
}

public sealed record GrantedSpellDto(string Index, int? MinLevel, GrantUsesDto? Uses);

public sealed record GrantUsesDto(int Max, string Recharge, string? RechargeText)
{
    public static GrantUsesDto? From(GrantUses? uses, ContentTexts texts, string? source) =>
        uses is null ? null : new(uses.Max, uses.Recharge.ToString(), uses.RechargeText is { } text ? texts.For(source, uses.Localized).Text("rechargeText", text) : null);
}

public sealed record OriginGrantsDto(
    IReadOnlyList<string> Skills,
    IReadOnlyList<string> Armor,
    IReadOnlyList<string> Weapons,
    IReadOnlyList<string> Tools,
    IReadOnlyList<string> Languages,
    IReadOnlyList<string> SavingThrows,
    IReadOnlyList<string> Cantrips,
    IReadOnlyList<GrantedSpellDto> Spells,
    string? SpellcastingAbility)
{
    public static OriginGrantsDto? From(OptionGrants grants, ContentTexts texts, string? source) =>
        grants.IsEmpty
            ? null
            : new OriginGrantsDto(
                grants.Skills,
                grants.Armor,
                grants.Weapons,
                grants.Tools,
                grants.Languages,
                grants.SavingThrows,
                grants.Cantrips,
                grants.Spells.Select(s => new GrantedSpellDto(s.Index, s.MinLevel, GrantUsesDto.From(s.Uses, texts, source))).ToList(),
                grants.SpellcastingAbility);
}

public sealed record RaceDetailDto(
    string Index,
    string Name,
    int Speed,
    string Size,
    string SizeDescription,
    IReadOnlyList<AbilityBonusDto> AbilityBonuses,
    IReadOnlyList<string> Languages,
    string Age,
    string Alignment,
    IReadOnlyList<TraitDto> Traits,
    IReadOnlyList<SubraceDto> Subraces,
    string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public RaceChoicesDto? Choices { get; init; }

    public IReadOnlyList<string> Resistances { get; init; } = [];

    public OriginGrantsDto? Grants { get; init; }

    public HeightWeightDto? HeightWeight { get; init; }
}
