using OpenTrpg.Core.Application.Requirements;
using System.Text.Json;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record LevelUpPlanDto(
    Guid CharacterId,
    int CurrentLevel,
    int TargetLevel,
    string ClassIndex,
    int ClassLevel,
    int HitDie,
    int ConModifier,
    IReadOnlyList<LevelUpClassDto> Classes,
    IReadOnlyList<LevelUpFeatureDto> AutomaticFeatures,
    IReadOnlyList<LevelUpChoiceDto> Choices,
    LevelUpSpellcastingDto? Spellcasting,
    IReadOnlyList<LevelUpNewFeatureDto> NewFeatures);

public sealed record LevelUpNewFeatureDto(string Name, IReadOnlyList<string> Description, string? SubclassIndex)
{
    public string? OriginalName { get; init; }
}

public sealed record LevelUpClassDto(
    string ClassIndex,
    string Name,
    bool Allowed,
    string? Reason,
    int HitDie,
    bool IsNew,
    int CurrentLevel,
    string? SubclassIndex)
{
    public bool Auxiliary { get; init; }

    public string? PrerequisitesText { get; init; }
}

public sealed record LevelUpFeatureDto(string ClassIndex, string? SubclassIndex, int Level, LevelUpFeatureInfoDto Feature);

public sealed record LevelUpFeatureInfoDto(string Index, string Name, IReadOnlyList<string> Description)
{
    public string? OriginalName { get; init; }

    [System.Text.Json.Serialization.JsonIgnore]
    public string? Source { get; init; }

    [System.Text.Json.Serialization.JsonIgnore]
    public string? LocalizedJson { get; init; }

    public LevelUpFeatureInfoDto In(OpenTrpg.Core.Domain.Catalog.ContentTexts texts)
    {
        var t = texts.For(Source, LocalizedJson);
        var name = t.Named("name", Name);
        return this with { Name = name.Name, OriginalName = name.OriginalName, Description = t.Paragraphs("description", Description) };
    }
}

public sealed record LevelUpChoiceDto(
    string Key,
    string Name,
    string Kind,
    int Choose,
    int Required,
    ChoiceReplaceDto? Replace,
    bool Cumulative,
    string Note,
    string? SubclassIndex,
    string? SetId,
    bool FreeText,
    IReadOnlyList<LevelUpOptionDto> Options,
    IReadOnlyList<ChoiceItemDto> Known,
    string? Warning = null)
{
    public IReadOnlyList<string> AlsoFrom { get; init; } = [];

    public OptionRequirementDto? Requires { get; init; }

    public IReadOnlyList<ChoiceItemDto> Fixed { get; init; } = [];

    public string? Label { get; init; }

    public LinkedChoiceDto? LinkedTo { get; init; }
}

public sealed record LinkedChoiceDto(string ChoiceKey, string Rule);

public sealed record ChoiceReplaceDto(string Policy, IReadOnlyList<int>? Levels, string? Rest, int Count);

public sealed record RemoveSavingThrowsDto(int Choose, IReadOnlyList<string> From);

public sealed record LevelUpOptionDto(
    string Index,
    string Name,
    IReadOnlyList<string> Description,
    string? PrerequisitesText,
    bool Eligible,
    string? Reason,
    int? SpellLevel,
    IReadOnlyList<EffectPreviewDto> EffectsPreview,
    AbilityIncreaseDto? AbilityIncrease,
    string? SpellCategory = null) : IConditionedElement
{
    public IReadOnlyList<RequirementDto> Requirements { get; init; } = [];

    public string? Trigger { get; init; }

    public ElementUsesDto? Uses => null;

    public string? DamageType { get; init; }

    public string? SetId { get; init; }

    public OptionCostDto? Cost { get; init; }

    public OptionRequirementDto? Requires { get; init; }

    public RemoveSavingThrowsDto? RemoveSavingThrows { get; init; }

    public string? ItemId { get; init; }

    public int SkillChoicesDelta { get; init; }

    public string? Parent { get; init; }

    public string? OriginalName { get; init; }
}

public sealed record EffectPreviewDto(string Source, string Label, int Value, string? Field, int? Before, int? After, string? Condition);

public sealed record AbilityIncreaseDto(int Amount, IReadOnlyList<string> From);

public sealed record LevelUpSpellcastingDto(
    string ClassIndex,
    string? Ability,
    bool IsPactCaster,
    int? CantripsKnown,
    int? SpellsKnown,
    int MaxSpellLevel,
    int CurrentCantrips,
    int CurrentSpells,
    IReadOnlyList<int> SpellSlots,
    bool PreparesSpells = false);

public sealed record LevelUpRequest(string? ClassIndex, int HitPointsRolled, IReadOnlyList<LevelUpChoiceAnswer>? Choices);

public sealed record LevelUpChoiceAnswer(string? Key, JsonElement Selected, IReadOnlyList<string>? Replaced);

public sealed class LevelUpRequestValidator : AbstractValidator<LevelUpRequest>
{
    public const int MaxChoices = 50;

    public LevelUpRequestValidator()
    {
        RuleFor(x => x.HitPointsRolled).GreaterThanOrEqualTo(1).WithMessage(_ => Strings.CharLevelUpHitPointsMin);
        RuleFor(x => x.ClassIndex).MaximumLength(100).WithMessage(_ => Strings.CharLevelUpClassIndexTooLong);
        RuleFor(x => x.Choices!.Count).LessThanOrEqualTo(MaxChoices)
            .WithMessage(_ => string.Format(Strings.CharChoicesTooMany, MaxChoices))
            .When(x => x.Choices is not null)
            .OverridePropertyName("choices");
        RuleForEach(x => x.Choices).Must(c => c is not null && !string.IsNullOrWhiteSpace(c.Key))
            .WithMessage(_ => Strings.CharChoiceKeyRequired)
            .When(x => x.Choices is not null);
    }
}
