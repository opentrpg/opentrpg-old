using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record AcknowledgeContentNoticeRequest(string? Type, string? Index);

public sealed class AcknowledgeContentNoticeRequestValidator : AbstractValidator<AcknowledgeContentNoticeRequest>
{
    public AcknowledgeContentNoticeRequestValidator()
    {
        RuleFor(x => x.Type).NotEmpty().MaximumLength(Dnd5eCharacter.IndexMaxLength).WithMessage(_ => Strings.CharContentNoticeTypeRequired);
        RuleFor(x => x.Index).NotEmpty().MaximumLength(Dnd5eCharacter.IndexMaxLength).WithMessage(_ => Strings.CharContentNoticeIndexRequired);
    }
}

public sealed class ContentNoticesHandler(
    Dnd5eCharacterLoader loader,
    ICharacterSheetService sheets,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> AcknowledgeAsync(Guid currentUserId, Guid characterId, AcknowledgeContentNoticeRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        character.EnsureCanTrack(currentUserId, loaded.IsDm);
        if (!character.AcknowledgeContent(request.Type!.Trim(), request.Index!.Trim()))
        {
            throw AppException.NotFound(Strings.CharContentNoticeNotFound);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, clock.UtcNow, cancellationToken);
        return await sheets.BuildDetailAsync(character, cancellationToken);
    }
}
