using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Characters;

public sealed class ListCharactersHandler(ICampaignAccess access, ICharacterRepository characters, CharacterViews views)
{
    public async Task<IReadOnlyList<CharacterSummaryDto>> HandleAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var list = await characters.ListByCampaignAsync(campaignId, cancellationToken);
        return await views.BuildSummariesAsync(campaignId, list, currentUserId, role.IsAtLeast(CampaignRole.DM), cancellationToken);
    }
}

public sealed class GetCharacterSummaryHandler(ICampaignAccess access, ICharacterRepository characters, CharacterViews views)
{
    public async Task<CharacterSummaryDto> HandleAsync(Guid currentUserId, Guid campaignId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var character = await characters.GetWithDetailsAsync(characterId, cancellationToken);
        if (character is null || character.CampaignId != campaignId)
        {
            throw CharacterErrors.CharacterNotFound();
        }

        var summaries = await views.BuildSummariesAsync(campaignId, [character], currentUserId, role.IsAtLeast(CampaignRole.DM), cancellationToken);
        return summaries.Single();
    }
}
