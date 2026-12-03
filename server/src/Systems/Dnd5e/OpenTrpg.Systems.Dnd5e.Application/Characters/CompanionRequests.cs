using System.Text.Json;
using FluentValidation;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record SetCompanionRequest(string BeastIndex, string Name, string? Ability = null, string? Archetype = null, int? HitDiceRolled = null)
{
    public CompanionSelection ToSelection() => new(BeastIndex, Name, Ability, Archetype, HitDiceRolled);
}

public sealed class SetCompanionRequestValidator : AbstractValidator<SetCompanionRequest>
{
    public SetCompanionRequestValidator()
    {
        RuleFor(x => x.BeastIndex)
            .Must(b => !string.IsNullOrWhiteSpace(b)).WithMessage(_ => Strings.CharCompanionBeastRequired)
            .MaximumLength(CharacterCompanion.BeastIndexMaxLength).WithMessage(_ => Strings.CharCompanionBeastInvalid);
        RuleFor(x => x.Name)
            .Must(n => !string.IsNullOrWhiteSpace(n)).WithMessage(_ => Strings.CharCompanionNameRequired)
            .Must(n => n is null || n.Trim().Length <= CharacterCompanion.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.CharCompanionNameTooLong, CharacterCompanion.NameMaxLength));
        RuleFor(x => x.HitDiceRolled).InclusiveBetween(1, CharacterCompanion.MaxHitPoints)
            .WithMessage(_ => string.Format(Strings.CharCompanionHitDiceRange, 1, CharacterCompanion.MaxHitPoints));
    }
}

public sealed record CompanionHpRequest(int? Delta, int? Current);

public sealed class CompanionHpRequestValidator : AbstractValidator<CompanionHpRequest>
{
    public CompanionHpRequestValidator()
    {
        RuleFor(x => x).Must(x => (x.Delta is null) != (x.Current is null))
            .WithMessage(_ => Strings.CharCompanionHitPointsChangeRequired)
            .OverridePropertyName("delta");
        RuleFor(x => x.Delta).InclusiveBetween(-CharacterCompanion.MaxHitPoints, CharacterCompanion.MaxHitPoints)
            .WithMessage(_ => string.Format(Strings.CharCompanionDeltaRange, CharacterCompanion.MaxHitPoints));
        RuleFor(x => x.Current).InclusiveBetween(0, CharacterCompanion.MaxHitPoints)
            .WithMessage(_ => string.Format(Strings.CharCompanionHitPointsRange, CharacterCompanion.MaxHitPoints));
    }
}

public sealed record CompanionImprovementsRequest(IReadOnlyDictionary<string, int>? Bonuses);

public sealed record CompanionResult(CharacterDetailDto? Character, ChangeRequestDto? ChangeRequest);

public sealed record CompanionPayload(
    string BeastIndex,
    string BeastName,
    string Name,
    Guid? CompanionId = null,
    string? Ability = null,
    string? Archetype = null,
    int? HitDiceRolled = null)
{
    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingNull,
    };

    public CompanionSelection ToSelection() => new(BeastIndex, Name, Ability, Archetype, HitDiceRolled);

    public string ToJson() => JsonSerializer.Serialize(this, Options);

    public static CompanionPayload? Parse(string json)
    {
        try
        {
            var payload = JsonSerializer.Deserialize<CompanionPayload>(json, Options);
            return payload is { BeastIndex.Length: > 0, Name.Length: > 0 } ? payload : null;
        }
        catch (JsonException)
        {
            return null;
        }
    }
}
