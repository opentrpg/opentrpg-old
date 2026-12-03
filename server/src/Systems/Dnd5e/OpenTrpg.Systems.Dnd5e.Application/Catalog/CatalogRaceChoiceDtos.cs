using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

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

public sealed record BreathWeaponDto(string Name, string Area, string SaveAbility, IReadOnlyDictionary<int, string> DamageByLevel, string? Scale)
{
    public string? OriginalName { get; init; }
}

public sealed record TraitOptionDto(string Index, string Name, IReadOnlyList<string> Description, string? DamageType, BreathWeaponDto? BreathWeapon)
{
    public string? OriginalName { get; init; }
}

public sealed record TraitOptionChoiceDto(string Key, string Name, int Choose, IReadOnlyList<TraitOptionDto> Options)
{
    public string? OriginalName { get; init; }
}

public sealed record RaceChoicesDto(
    AbilityBonusChoiceDto? AbilityBonuses,
    IReadOnlyList<GrantGroupDto> Skills,
    IReadOnlyList<GrantGroupDto> Languages,
    IReadOnlyList<GrantGroupDto> Tools,
    CantripChoiceDto? Cantrip,
    FeatChoiceDto? Feats,
    IReadOnlyList<TraitOptionChoiceDto> TraitOptions)
{
    public static RaceChoicesDto? From(RaceChoices choices, ContentTexts texts, string? source, Func<string, OriginOption, string>? names = null)
    {
        ArgumentNullException.ThrowIfNull(choices);
        ArgumentNullException.ThrowIfNull(texts);
        if (choices.IsEmpty)
        {
            return null;
        }

        IReadOnlyList<OriginOptionDto> Options(IReadOnlyList<OriginOption> options, string? kind = null) =>
            options.Select(o => new OriginOptionDto(o.Index, kind is null || names is null ? o.Name : names(kind, o))).ToList();
        IReadOnlyList<GrantGroupDto> Groups(IReadOnlyList<GrantGroup> groups, string? kind = null) =>
            groups.Select(g => new GrantGroupDto(
                    g.Key,
                    g.Label is null ? null : texts.For(source, g.Localized).Text("label", g.Label),
                    Options(g.Fixed, kind),
                    g.Choose,
                    Options(g.From, kind),
                    g.FromCategory is { } c ? new ItemCategoryFilterDto(c.Category, c.Subcategory) : null))
                .ToList();

        return new RaceChoicesDto(
            choices.AbilityBonuses is { } a ? new AbilityBonusChoiceDto(a.Choose, a.Amount, Options(a.From)) : null,
            Groups(choices.Skills, OriginOptionNames.Skill),
            Groups(choices.Languages),
            Groups(choices.Tools, OriginOptionNames.Tool),
            choices.Cantrip is { } c ? new CantripChoiceDto(c.Choose, c.SpellList, Options(c.From, OriginOptionNames.Spell)) : null,
            choices.Feats is { } f ? new FeatChoiceDto(f.Choose, f.SetId) : null,
            [.. choices.TraitOptions.Select(t => TraitOptionChoices(t, texts, source))]);
    }

    private static TraitOptionChoiceDto TraitOptionChoices(TraitOptionChoice choice, ContentTexts texts, string? source)
    {
        var name = texts.Name(source, choice.Localized, choice.Name);
        return new TraitOptionChoiceDto(choice.Key, name.Name, choice.Choose, [.. choice.Options.Select(o =>
        {
            var t = texts.For(source, o.Localized);
            var breath = o.BreathWeapon is { } b ? texts.Name(source, b.Localized, b.Name) : null;
            return new TraitOptionDto(
                o.Index,
                t.Text("name", o.Name),
                t.Paragraphs("description", o.Description),
                o.DamageType,
                o.BreathWeapon is { } w ? new BreathWeaponDto(breath!.Name, w.Area, w.SaveAbility, w.DamageByLevel, w.Scale) { OriginalName = breath.OriginalName } : null)
            {
                OriginalName = t.Named("name", o.Name).OriginalName,
            };
        })])
        {
            OriginalName = name.OriginalName,
        };
    }
}
