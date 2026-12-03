using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record PlannedOption(
    string Index,
    string Name,
    IReadOnlyList<string> Description,
    string? PrerequisitesText,
    bool Eligible,
    string? Reason,
    int? SpellLevel,
    OptionDefinition? Definition,
    IReadOnlyList<EffectPreviewDto> Preview,
    string? SpellCategory = null)
{
    public string? DamageType { get; init; }

    public OptionCostDto? Cost { get; init; }

    public OptionRequirementDto? Requires { get; init; }

    public string? ItemId { get; init; }

    public IReadOnlyList<RequirementDto> Requirements { get; init; } = [];

    public string? Trigger { get; init; }
}

public sealed record PlannedChoice(LevelChoiceRule Rule, int Required, bool FreeText, IReadOnlyList<PlannedOption> Options, IReadOnlyList<ChoiceItem> Known)
{
    public string Note { get; init; } = GeneratedChoiceNotes.Resolve(Rule);

    public OptionRequirementDto? Requires { get; init; }

    public ChoiceReplace? Replace { get; init; }

    public IReadOnlyList<ChoiceItem> Fixed { get; init; } = [];

    public IReadOnlyList<ChoiceItem> FixedPending { get; init; } = [];

    public LinkedChoiceDto? LinkedTo { get; init; }

    public bool IsSame => Rule.LinkedTo is { IsSame: true };

    public PlannedOption? Option(string index) => Options.FirstOrDefault(o => o.Index == index);

    public string? Warning =>
        Rule.Choose <= 0 || Required >= Rule.Choose || IsSame ? null
        : Required == 0 ? Strings.CharPlanNoOptionEligible
        : string.Format(Strings.CharPlanSomeOptionsEligible, Required, Rule.Choose);

    public LevelUpChoiceDto ToDto() => new(
        Rule.Key,
        Rule.Name,
        Rule.Kind.ToString(),
        Rule.Choose,
        Required,
        Replace is { } replace ? new ChoiceReplaceDto(replace.Policy, replace.Levels, replace.Rest, replace.Count) : null,
        Rule.Cumulative,
        Note,
        Rule.SubclassIndex,
        Rule.SetId,
        FreeText,
        Options.Select(o => new LevelUpOptionDto(
                o.Index,
                o.Name,
                o.Description,
                o.PrerequisitesText,
                o.Eligible,
                o.Reason,
                o.SpellLevel,
                o.Preview,
                o.Definition?.AbilityIncrease is { } increase ? new AbilityIncreaseDto(increase.Amount, increase.From) : null,
                o.SpellCategory)
        {
            Cost = o.Cost,
            Requires = o.Requires,
            ItemId = o.ItemId,
            Requirements = o.Requirements,
            Trigger = o.Trigger,
            SetId = o.Definition?.SetId,
            Parent = o.Definition?.Parent,
            RemoveSavingThrows = o.Definition?.Grants.RemoveSavingThrows is { } remove
                    ? new RemoveSavingThrowsDto(remove.Choose, remove.From)
                    : null,
        })
            .ToList(),
        Known.Select(ChoiceItemDto.From).ToList(),
        Warning)
    {
        AlsoFrom = Rule.AlsoFrom,
        Requires = Requires,
        Fixed = Fixed.Select(ChoiceItemDto.From).ToList(),
        Label = Rule.Label,
        LinkedTo = LinkedTo,
    };
}

public sealed record InitialClassPlan(ClassDefinition Class, CharacterSheet Sheet, IReadOnlyList<PlannedChoice> Choices);

public sealed class LevelUpPlan
{
    public required Dnd5eCharacter Character { get; init; }

    public required CharacterSheet Sheet { get; init; }

    public required ClassDefinition Class { get; init; }

    public required CharacterClassLevel? Entry { get; init; }

    public required int NewClassLevel { get; init; }

    public required IReadOnlyList<LevelUpClassDto> Classes { get; init; }

    public required IReadOnlyList<LevelUpFeatureDto> AutomaticFeatures { get; init; }

    public required IReadOnlyList<PlannedChoice> Choices { get; init; }

    public required LevelUpSpellcastingDto? Spellcasting { get; init; }

    public IReadOnlyList<PlannedReplacement> Replacements { get; init; } = [];

    public bool IsNew => Entry is null;

    public LevelUpClassDto SelectedClass => Classes.First(c => c.ClassIndex == Class.Index);

    public int ConModifier => Sheet.Modifier(Abilities.Con);

    public LevelUpPlanDto ToDto() => new(
        Character.Id,
        Character.TotalLevel,
        Character.TotalLevel + 1,
        Class.Index,
        NewClassLevel,
        Class.HitDie,
        ConModifier,
        Classes,
        AutomaticFeatures,
        Choices.Select(c => c.ToDto()).ToList(),
        Spellcasting,
        AutomaticFeatures.Select(f => new LevelUpNewFeatureDto(f.Feature.Name, f.Feature.Description, f.SubclassIndex)).ToList());
}
