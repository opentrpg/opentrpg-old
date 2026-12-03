using System.Text.Json.Serialization;
using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Application.Encounters;

public sealed record CombatantDto(
    Guid Id,
    string Kind,
    Guid? CharacterId,
    string? CreatureIndex,
    string Name,
    int? Initiative,
    int InitiativeBonus,
    string Attitude,
    Guid? PortraitFileId,
    string? PortraitUrl,
    int ArmorClass,
    int HitPointsMax,
    int HitPointsCurrent,
    int TemporaryHitPoints,
    bool IsDown,
    PartyMemberDto? Character)
{
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Characters.Entities.CombatantEntityDto? Entity { get; init; }
}

public sealed record EncounterDto(int Round, Guid? ActiveCombatantId, IReadOnlyList<CombatantDto> Combatants, DateTimeOffset? UpdatedAt)
{
    public IReadOnlyList<DamageOutcomeDto> Damage { get; init; } = [];

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<Characters.Entities.EntityDamageOutcomeDto>? EntityDamage { get; init; }
}

public sealed record AddCombatantRequest(Guid? CharacterId, string? CreatureIndex, string? Name = null, int? Initiative = null, string? Attitude = null, int? Count = null, bool? Party = null)
{
    public IReadOnlyList<Guid>? CharacterIds { get; init; }

    internal bool IsGroup => Party == true || CharacterIds is not null;
}

public sealed class AddCombatantRequestValidator : AbstractValidator<AddCombatantRequest>
{
    public const int MaxCount = 20;

    public AddCombatantRequestValidator()
    {
        RuleFor(x => x)
            .Must(x => (x.CharacterId is not null ? 1 : 0) + (x.CreatureIndex is not null ? 1 : 0) + (x.Party == true ? 1 : 0) + (x.CharacterIds is not null ? 1 : 0) == 1)
            .WithMessage(_ => Strings.EncounterAddTarget)
            .OverridePropertyName("characterId");
        RuleFor(x => x.CharacterId).NotEqual(Guid.Empty).WithMessage(_ => Strings.EncounterCharacterInvalid);
        RuleFor(x => x.CreatureIndex!)
            .Must(i => !string.IsNullOrWhiteSpace(i) && i.Length <= EncounterCombatant.CreatureIndexMaxLength)
            .WithMessage(_ => Strings.EncounterCreatureInvalid)
            .When(x => x.CreatureIndex is not null);
        RuleFor(x => x.Name!).Must(EncounterRules.IsValidName).When(x => x.Name is not null).WithMessage(_ => EncounterRules.NameMessage);
        RuleFor(x => x.Initiative).InclusiveBetween(EncounterCombatant.MinInitiative, EncounterCombatant.MaxInitiative).WithMessage(_ => EncounterRules.InitiativeMessage);
        RuleFor(x => x.Attitude).Must(EnumNames.IsValid<CombatantAttitude>).When(x => x.Attitude is not null).WithMessage(_ => EncounterRules.AttitudeMessage);
        RuleFor(x => x.Count).InclusiveBetween(1, MaxCount).WithMessage(_ => string.Format(Strings.EncounterCountRange, MaxCount));
        RuleFor(x => x.Count).Null().When(x => x.CharacterId is not null || x.IsGroup).WithMessage(_ => Strings.EncounterCharacterOnce);
        RuleFor(x => x).Must(x => x.Name is null && x.Initiative is null && x.Attitude is null).When(x => x.IsGroup)
            .WithMessage(_ => Strings.EncounterPartyDefaults).OverridePropertyName("party");
        RuleFor(x => x.CharacterIds!)
            .Must(ids => ids.Count is > 0 and <= Dnd5eEncounter.MaxCombatants && ids.All(id => id != Guid.Empty) && ids.Distinct().Count() == ids.Count)
            .When(x => x.CharacterIds is not null)
            .WithMessage(_ => string.Format(Strings.EncounterCharacterIdsInvalid, Dnd5eEncounter.MaxCombatants));
    }
}

public sealed record UpdateCombatantRequest
{
    public string? Name { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<int?> Initiative { get; init; }

    public string? Attitude { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<Guid?> PortraitFileId { get; init; }
}

public sealed class UpdateCombatantRequestValidator : AbstractValidator<UpdateCombatantRequest>
{
    public UpdateCombatantRequestValidator()
    {
        RuleFor(x => x.Name!).Must(EncounterRules.IsValidName).When(x => x.Name is not null).WithMessage(_ => EncounterRules.NameMessage);
        RuleFor(x => x.Initiative)
            .Must(i => !i.IsSet || i.Value is null or (>= EncounterCombatant.MinInitiative and <= EncounterCombatant.MaxInitiative))
            .WithMessage(_ => EncounterRules.InitiativeMessage);
        RuleFor(x => x.Attitude).Must(EnumNames.IsValid<CombatantAttitude>).When(x => x.Attitude is not null).WithMessage(_ => EncounterRules.AttitudeMessage);
        RuleFor(x => x.PortraitFileId).Must(p => !p.IsSet || p.Value != Guid.Empty).WithMessage(_ => Strings.EncounterImageInvalid);
    }
}

public sealed record CombatantHitPointsChange(
    Guid CombatantId,
    int? HitPointsDelta = null,
    int? GrantTemporaryHitPoints = null,
    int? SetHitPointsCurrent = null,
    int? SetTemporaryHitPoints = null,
    Guid? EntityId = null,
    Guid? SourceCharacterId = null);

public sealed class CombatantHitPointsChangesValidator : AbstractValidator<List<CombatantHitPointsChange>>
{
    public const int MaxDelta = 999;

    public CombatantHitPointsChangesValidator()
    {
        RuleFor(x => x)
            .Must(c => c.Count is > 0 and <= Dnd5eEncounter.MaxCombatants)
            .WithMessage(_ => string.Format(Strings.EncounterChangeCount, Dnd5eEncounter.MaxCombatants))
            .Must(c => c.Where(e => e is not null).Select(e => e.CombatantId).Distinct().Count() == c.Count(e => e is not null))
            .WithMessage(_ => Strings.EncounterChangeDuplicate)
            .OverridePropertyName("changes");
        RuleForEach(x => x)
            .NotNull().WithMessage(_ => Strings.EncounterChangeNull)
            .ChildRules(c =>
            {
                c.RuleFor(e => e.CombatantId).NotEmpty().WithMessage(_ => Strings.EncounterCombatantRequired);
                c.RuleFor(e => e.HitPointsDelta).InclusiveBetween(-MaxDelta, MaxDelta)
                    .WithMessage(_ => string.Format(Strings.EncounterDeltaRange, MaxDelta));
                c.RuleFor(e => e.GrantTemporaryHitPoints).InclusiveBetween(0, Dnd5eCharacter.MaxTemporaryHitPoints)
                    .WithMessage(_ => string.Format(Strings.EncounterTemporaryHitPointsRange, Dnd5eCharacter.MaxTemporaryHitPoints));
                c.RuleFor(e => e.GrantTemporaryHitPoints).Null().When(e => e.EntityId is not null)
                    .WithMessage(_ => Strings.EncounterEntityTemporaryHitPoints);
                c.RuleFor(e => e.SetTemporaryHitPoints).InclusiveBetween(0, Dnd5eCharacter.MaxTemporaryHitPoints)
                    .WithMessage(_ => string.Format(Strings.EncounterTemporaryHitPointsRange, Dnd5eCharacter.MaxTemporaryHitPoints));
                c.RuleFor(e => e.SetHitPointsCurrent).InclusiveBetween(0, EncounterCombatant.MaxHitPoints)
                    .WithMessage(_ => string.Format(Strings.EncounterHitPointsRange, EncounterCombatant.MaxHitPoints));
            })
            .OverridePropertyName("changes");
    }
}

public sealed record EncounterTurnRequest(string Direction);

public sealed class EncounterTurnRequestValidator : AbstractValidator<EncounterTurnRequest>
{
    public EncounterTurnRequestValidator() =>
        RuleFor(x => x.Direction).Must(d => d is "next" or "previous").WithMessage(_ => Strings.EncounterDirectionInvalid);
}

internal static class EncounterRules
{
    public static string NameMessage => string.Format(Strings.EncounterNameLength, EncounterCombatant.NameMaxLength);

    public static string InitiativeMessage =>
        string.Format(Strings.EncounterInitiativeRange, EncounterCombatant.MinInitiative, EncounterCombatant.MaxInitiative);

    public static string AttitudeMessage => string.Format(Strings.EncounterAttitudeInvalid, EnumNames.Describe<CombatantAttitude>());

    public static bool IsValidName(string name) => name.Trim().Length is >= 1 and <= EncounterCombatant.NameMaxLength;
}
