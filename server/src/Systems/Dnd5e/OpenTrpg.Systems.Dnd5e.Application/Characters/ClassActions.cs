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

public sealed class ClassActionHandler(CharacterTracker tracker, IDateTimeProvider clock, ILogger<ClassActionHandler> logger)
{
    public const string HitPointCast = "hit-point-cast";

    public static AppException UnknownAction(string action) => AppException.NotFound(string.Format(Strings.CharActionUnknown, action));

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

}
