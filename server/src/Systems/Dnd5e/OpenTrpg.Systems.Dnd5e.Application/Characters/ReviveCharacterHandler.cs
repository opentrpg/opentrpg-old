using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class ReviveCharacterHandler(CharacterTracker tracker, IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> HandleAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var loaded = await tracker.LoadWithRoleAsync(currentUserId, characterId, cancellationToken);
        if (!loaded.IsDm)
        {
            throw AppException.Forbidden(Strings.CharReviveDmOnly);
        }

        var character = loaded.Character;
        var sheet = await tracker.SheetAsync(character, cancellationToken);
        character.Revive(sheet.HitPointsMax, clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }
}
