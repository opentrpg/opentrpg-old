using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Files;

namespace OpenTrpg.Core.Application.Characters;

public sealed record SetPortraitRequest(Guid? FileId);

public sealed class SetPortraitHandler(
    CharacterLoader loader,
    IFileRepository files,
    CharacterViews views,
    FileCleanup cleanup,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> HandleAsync(Guid currentUserId, Guid characterId, SetPortraitRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        if (!loaded.IsDm && character.OwnerUserId != currentUserId)
        {
            throw AppException.Forbidden(Strings.CharacterPortraitOwnerOrDmOnly);
        }

        if (request.FileId is { } fileId)
        {
            var file = (await files.ListByIdsAsync([fileId], cancellationToken)).SingleOrDefault();
            if (file is null || file.Kind != FileKind.Portrait || file.CampaignId != character.CampaignId)
            {
                throw AppException.Validation("fileId", Strings.CharacterPortraitInvalidFile);
            }
        }

        var previous = character.PortraitFileId;
        character.SetPortrait(request.FileId, clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);

        if (previous != request.FileId)
        {
            await cleanup.ReleaseAsync([previous], cancellationToken);
        }

        return await views.BuildDetailAsync(character, cancellationToken);
    }
}
