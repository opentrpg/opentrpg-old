using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Characters;

public static class CharacterErrors
{
    public static AppException CharacterNotFound() => AppException.NotFound(Strings.CharacterNotFound);

    public static AppException ChangeRequestNotFound() => AppException.NotFound(Strings.CharacterChangeRequestNotFound);
}

public sealed record LoadedCharacter(Character Character, CampaignRole Role)
{
    public bool IsDm => Role.IsAtLeast(CampaignRole.DM);
}

public sealed class CharacterLoader(ICharacterRepository characters, ICampaignAccess access)
{
    public async Task<LoadedCharacter> LoadAsync(Guid characterId, Guid actorUserId, CancellationToken cancellationToken = default)
    {
        var character = await characters.GetWithDetailsAsync(characterId, cancellationToken) ?? throw CharacterErrors.CharacterNotFound();
        var role = await access.GetRoleAsync(character.CampaignId, actorUserId, cancellationToken) ?? throw CharacterErrors.CharacterNotFound();
        return new LoadedCharacter(character, role);
    }
}
