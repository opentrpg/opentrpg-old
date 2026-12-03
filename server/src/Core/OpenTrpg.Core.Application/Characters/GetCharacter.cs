using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Characters;

public sealed class GetCharacterHandler(CharacterLoader loader, CharacterViews views)
{
    public async Task<CharacterDetailDto> HandleAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        if (!loaded.Character.CanViewSheet(currentUserId, loaded.IsDm))
        {
            throw AppException.Forbidden(Strings.CharacterViewSheetOwnerOrDmOnly);
        }

        return await views.BuildDetailAsync(loaded.Character, cancellationToken);
    }
}
