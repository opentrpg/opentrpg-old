using System.Text.Json.Serialization;
using FluentValidation;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Characters;

public record CharacterProfilePatch
{
    public string? Name { get; init; }

    public string? Notes { get; init; }

    public string? Backstory { get; init; }

    public string? PersonalityTraits { get; init; }

    public string? Ideals { get; init; }

    public string? Bonds { get; init; }

    public string? Flaws { get; init; }

    public int? Money { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<int?> HeightInches { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<int?> WeightPounds { get; init; }

    public static IReadOnlyList<string> HeightAndWeightFields { get; } = ["heightInches", "weightPounds"];

    [JsonIgnore]
    public bool HasHeightOrWeight => HeightInches.IsSet || WeightPounds.IsSet;

    public CharacterProfileEdit ToProfileEdit() => new()
    {
        Name = Name,
        Notes = Notes,
        Backstory = Backstory,
        PersonalityTraits = PersonalityTraits,
        Ideals = Ideals,
        Bonds = Bonds,
        Flaws = Flaws,
        Money = Money,
        HeightInches = ClearableNumber(HeightInches),
        WeightPounds = ClearableNumber(WeightPounds),
    };

    protected static int? ClearableNumber(Optional<int?> value) => value.IsSet ? value.Value ?? 0 : null;
}

public sealed class CharacterProfilePatchValidator : AbstractValidator<CharacterProfilePatch>
{
    public CharacterProfilePatchValidator(IGameSystemRegistry systems)
    {
        ArgumentNullException.ThrowIfNull(systems);
        RuleFor(x => x.Name)
            .NotEmpty().WithMessage(_ => Strings.CharacterNameEmpty)
            .MaximumLength(Character.NameMaxLength).WithMessage(_ => string.Format(Strings.CharacterNameTooLong, Character.NameMaxLength))
            .When(x => x.Name is not null);
        RuleFor(x => x.Notes).MaximumLength(Character.TextMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterNotesTooLong, Character.TextMaxLength));
        RuleFor(x => x.Backstory).MaximumLength(Character.TextMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterBackstoryTooLong, Character.TextMaxLength));
        RuleFor(x => x.PersonalityTraits).MaximumLength(Character.PersonalityMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterTraitsTooLong, Character.PersonalityMaxLength));
        RuleFor(x => x.Ideals).MaximumLength(Character.PersonalityMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterIdealsTooLong, Character.PersonalityMaxLength));
        RuleFor(x => x.Bonds).MaximumLength(Character.PersonalityMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterBondsTooLong, Character.PersonalityMaxLength));
        RuleFor(x => x.Flaws).MaximumLength(Character.PersonalityMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterFlawsTooLong, Character.PersonalityMaxLength));
        RuleFor(x => x.Money).InclusiveBetween(0, Character.MaxMoney)
            .WithMessage(_ => MoneyLimits.MoneyRangeMessage(systems.Default.Currency))
            .When(x => x.Money is not null);
        RuleFor(x => x.HeightInches)
            .Must(v => !v.IsSet || v.Value is null || v.Value is >= Character.MinHeightInches and <= Character.MaxHeightInches)
            .WithMessage(_ => string.Format(Strings.CharacterHeightOutOfRange, Character.MinHeightInches, Character.MaxHeightInches))
            .OverridePropertyName("heightInches");
        RuleFor(x => x.WeightPounds)
            .Must(v => !v.IsSet || v.Value is null || v.Value is >= Character.MinWeightPounds and <= Character.MaxWeightPounds)
            .WithMessage(_ => string.Format(Strings.CharacterWeightOutOfRange, Character.MinWeightPounds, Character.MaxWeightPounds))
            .OverridePropertyName("weightPounds");
    }
}
