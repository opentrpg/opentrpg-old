using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Characters;

public sealed class ListCharactersHandler(ICampaignAccess access, ICharacterRepository characters, CharacterViews views)
{
    public async Task<IReadOnlyList<CharacterSummaryDto>> HandleAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var isDm = role.IsAtLeast(CampaignRole.DM);
        var list = (await characters.ListByCampaignAsync(campaignId, cancellationToken))
            .Where(c => c.IsListedFor(currentUserId, isDm))
            .ToList();
        return await views.BuildSummariesAsync(campaignId, list, currentUserId, isDm, cancellationToken);
    }
}

public sealed class GetCharacterSummaryHandler(ICampaignAccess access, ICharacterRepository characters, CharacterViews views)
{
    public async Task<CharacterSummaryDto> HandleAsync(Guid currentUserId, Guid campaignId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var character = await characters.GetWithDetailsAsync(characterId, cancellationToken);
        var isDm = role.IsAtLeast(CampaignRole.DM);
        if (character is null || character.CampaignId != campaignId || !character.IsListedFor(currentUserId, isDm))
        {
            throw CharacterErrors.CharacterNotFound();
        }

        var summaries = await views.BuildSummariesAsync(campaignId, [character], currentUserId, isDm, cancellationToken);
        return summaries.Single();
    }
}
