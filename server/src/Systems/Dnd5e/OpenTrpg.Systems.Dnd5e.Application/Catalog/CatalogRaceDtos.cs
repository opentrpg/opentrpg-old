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
    public static GrantUsesDto? From(GrantUses? uses) => uses is null ? null : new(uses.Max, uses.Recharge.ToString(), uses.RechargeText);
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
    public static OriginGrantsDto? From(OptionGrants grants) =>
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
                grants.Spells.Select(s => new GrantedSpellDto(s.Index, s.MinLevel, GrantUsesDto.From(s.Uses))).ToList(),
                grants.SpellcastingAbility);
}

public sealed record OriginOptionDto(string Index, string Name);

public sealed record AbilityBonusChoiceDto(int Choose, int Amount, IReadOnlyList<OriginOptionDto> From);

public sealed record ItemCategoryFilterDto(string Category, string? Subcategory);

public sealed record GrantGroupDto(
    string Key,
    string? Label,
    IReadOnlyList<OriginOptionDto> Fixed,
    int Choose,
    IReadOnlyList<OriginOptionDto> From,
    ItemCategoryFilterDto? FromCategory);

public sealed record CantripChoiceDto(int Choose, string SpellList, IReadOnlyList<OriginOptionDto> From);

public sealed record FeatChoiceDto(int Choose, string? SetId = null);

public sealed record BreathWeaponDto(string Name, string Area, string SaveAbility, IReadOnlyDictionary<int, string> DamageByLevel, string? Scale);

public sealed record TraitOptionDto(string Index, string Name, IReadOnlyList<string> Description, string? DamageType, BreathWeaponDto? BreathWeapon);

public sealed record TraitOptionChoiceDto(string Key, string Name, int Choose, IReadOnlyList<TraitOptionDto> Options);

public sealed record RaceChoicesDto(
    AbilityBonusChoiceDto? AbilityBonuses,
    IReadOnlyList<GrantGroupDto> Skills,
    IReadOnlyList<GrantGroupDto> Languages,
    IReadOnlyList<GrantGroupDto> Tools,
    CantripChoiceDto? Cantrip,
    FeatChoiceDto? Feats,
    IReadOnlyList<TraitOptionChoiceDto> TraitOptions)
{
    public static RaceChoicesDto? From(RaceChoices choices)
    {
        ArgumentNullException.ThrowIfNull(choices);
        if (choices.IsEmpty)
        {
            return null;
        }

        static IReadOnlyList<OriginOptionDto> Options(IReadOnlyList<OriginOption> options) => options.Select(o => new OriginOptionDto(o.Index, o.Name)).ToList();
        static IReadOnlyList<GrantGroupDto> Groups(IReadOnlyList<GrantGroup> groups) =>
            groups.Select(g => new GrantGroupDto(
                    g.Key,
                    g.Label,
                    Options(g.Fixed),
                    g.Choose,
                    Options(g.From),
                    g.FromCategory is { } c ? new ItemCategoryFilterDto(c.Category, c.Subcategory) : null))
                .ToList();

        return new RaceChoicesDto(
            choices.AbilityBonuses is { } a ? new AbilityBonusChoiceDto(a.Choose, a.Amount, Options(a.From)) : null,
            Groups(choices.Skills),
            Groups(choices.Languages),
            Groups(choices.Tools),
            choices.Cantrip is { } c ? new CantripChoiceDto(c.Choose, c.SpellList, Options(c.From)) : null,
            choices.Feats is { } f ? new FeatChoiceDto(f.Choose, f.SetId) : null,
            choices.TraitOptions
                .Select(t => new TraitOptionChoiceDto(
                    t.Key,
                    t.Name,
                    t.Choose,
                    t.Options
                        .Select(o => new TraitOptionDto(
                            o.Index,
                            o.Name,
                            o.Description,
                            o.DamageType,
                            o.BreathWeapon is { } b ? new BreathWeaponDto(b.Name, b.Area, b.SaveAbility, b.DamageByLevel, b.Scale) : null))
                        .ToList()))
                .ToList());
    }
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
