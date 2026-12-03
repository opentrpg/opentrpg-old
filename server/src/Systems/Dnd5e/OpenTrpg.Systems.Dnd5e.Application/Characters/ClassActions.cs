using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Common;
using FluentValidation;
using Microsoft.Extensions.Logging;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record LayOnHandsRequest(int Amount, bool TargetSelf = true, string? Note = null);

public sealed class LayOnHandsRequestValidator : AbstractValidator<LayOnHandsRequest>
{
    public const int NoteMaxLength = 200;

    public LayOnHandsRequestValidator()
    {
        RuleFor(x => x.Amount).InclusiveBetween(1, AmountRequestValidator.MaxAmount)
            .WithMessage(_ => string.Format(Strings.CharActionAmountRange, AmountRequestValidator.MaxAmount));
        RuleFor(x => x.Note).MaximumLength(NoteMaxLength)
            .WithMessage(_ => string.Format(Strings.CharActionNoteTooLong, NoteMaxLength));
    }
}

public sealed record DivineSmiteRequest(int SlotLevel);

public sealed class DivineSmiteRequestValidator : AbstractValidator<DivineSmiteRequest>
{
    public DivineSmiteRequestValidator()
    {
        RuleFor(x => x.SlotLevel).InclusiveBetween(1, 9).WithMessage(_ => Strings.CharActionSlotLevelRange);
    }
}

public sealed record HitPointCastRequest(string ClassIndex, int SpellLevel);

public sealed class HitPointCastRequestValidator : AbstractValidator<HitPointCastRequest>
{
    public HitPointCastRequestValidator()
    {
        RuleFor(x => x.ClassIndex).NotEmpty().WithMessage(_ => Strings.CharActionCastingClassRequired);
        RuleFor(x => x.SpellLevel).InclusiveBetween(1, 9).WithMessage(_ => Strings.CharActionSpellLevelRange);
    }
}

public sealed record HitPointCastResultDto(CharacterDetailDto Character, int HitPointsLost);

public sealed record ArcaneRecoveryRequest(IReadOnlyList<int>? SlotLevels);

public sealed class ArcaneRecoveryRequestValidator : AbstractValidator<ArcaneRecoveryRequest>
{
    public const int MaxSlots = 10;

    public ArcaneRecoveryRequestValidator()
    {
        RuleFor(x => x.SlotLevels)
            .NotEmpty().WithMessage(_ => Strings.CharActionSlotsRequired)
            .Must(l => l is null || l.Count <= MaxSlots).WithMessage(_ => string.Format(Strings.CharActionSlotsTooMany, MaxSlots));
    }
}

public sealed class ClassActionHandler(CharacterTracker tracker, IDateTimeProvider clock, ILogger<ClassActionHandler> logger)
{
    public const string Rage = "rage";
    public const string LayOnHands = "lay-on-hands";
    public const string DivineSmite = "divine-smite";
    public const string ArcaneRecovery = "arcane-recovery";
    public const string NaturalRecovery = "natural-recovery";
    public const string HitPointCast = "hit-point-cast";

    public static AppException UnknownAction(string action) => AppException.NotFound(string.Format(Strings.CharActionUnknown, action));

    public async Task<CharacterDetailDto> RageAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        character.Rage(clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }

    public async Task<CharacterDetailDto> LayOnHandsAsync(Guid currentUserId, Guid characterId, LayOnHandsRequest request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var sheet = await tracker.SheetAsync(character, cancellationToken);
        character.LayOnHands(request.Amount, request.TargetSelf, sheet.HitPointsMax, clock.UtcNow);
        var detail = await tracker.SaveAsync(character, cancellationToken);
        logger.LogInformation(
            "Lay on Hands of {CharacterId}: {Amount} points, self {TargetSelf}, note {Note}.",
            character.Id,
            request.Amount,
            request.TargetSelf,
            string.IsNullOrWhiteSpace(request.Note) ? null : request.Note.Trim());
        return detail;
    }

    public async Task<DivineSmiteResultDto> DivineSmiteAsync(Guid currentUserId, Guid characterId, DivineSmiteRequest request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var sheet = await tracker.SheetAsync(character, cancellationToken);
        var damageDice = character.DivineSmite(request.SlotLevel, sheet.SpellSlotMax(request.SlotLevel), clock.UtcNow);
        return new DivineSmiteResultDto(await tracker.SaveAsync(character, cancellationToken), damageDice);
    }

    public async Task<CharacterDetailDto> ArcaneRecoveryAsync(Guid currentUserId, Guid characterId, ArcaneRecoveryRequest request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        character.ArcaneRecovery(request.SlotLevels ?? [], clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }

    public async Task<HitPointCastResultDto> HitPointCastAsync(Guid currentUserId, Guid characterId, HitPointCastRequest request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var sheet = await tracker.SheetAsync(character, cancellationToken);
        var casting = sheet.Spellcasting.FirstOrDefault(s => s.ClassIndex == request.ClassIndex && s.Progression == ClassSpellcastingInfo.HitPoints)
            ?? throw AppException.Validation("classIndex", Strings.CharActionNoHitPointCasting);
        if (request.SpellLevel > casting.MaxSpellLevel || request.SpellLevel > casting.HitPointCost.Count)
        {
            throw AppException.Validation("spellLevel", string.Format(Strings.CharMaxSpellLevel, casting.MaxSpellLevel));
        }

        var resource = character.Resources.FirstOrDefault(r => r.IsAuto && r.Key == casting.UsesResource);
        var lost = character.CastWithHitPoints(casting.UsesResource!, resource?.Name ?? casting.UsesResource!, casting.HitPointCost[request.SpellLevel - 1], clock.UtcNow);
        return new HitPointCastResultDto(await tracker.SaveAsync(character, cancellationToken), lost);
    }

    public async Task<CharacterDetailDto> NaturalRecoveryAsync(Guid currentUserId, Guid characterId, ArcaneRecoveryRequest request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        character.NaturalRecovery(request.SlotLevels ?? [], clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }
}
