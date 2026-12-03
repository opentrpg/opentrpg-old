using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Systems;

public sealed class CampaignSystems(ICampaignRepository campaigns, IGameSystemRegistry registry)
{
    private readonly Dictionary<Guid, IGameSystem> _byCampaign = [];

    public async Task<IGameSystem> ForCampaignAsync(Guid campaignId, CancellationToken cancellationToken = default)
    {
        if (_byCampaign.TryGetValue(campaignId, out var cached))
        {
            return cached;
        }

        var systemId = await campaigns.GetSystemIdAsync(campaignId, cancellationToken)
            ?? throw AppException.NotFound(Strings.SystemCampaignNotFound);
        var system = registry.Find(systemId)
            ?? throw AppException.Conflict(string.Format(Strings.SystemNotAvailable, systemId));
        _byCampaign[campaignId] = system;
        return system;
    }

    public Task<IGameSystem> ForCharacterAsync(Character character, CancellationToken cancellationToken = default) =>
        ForCampaignAsync(character.CampaignId, cancellationToken);
}
