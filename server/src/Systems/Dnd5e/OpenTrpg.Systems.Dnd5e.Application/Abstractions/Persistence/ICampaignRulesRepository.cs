using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

public interface ICampaignRulesRepository
{
    Task<Dnd5eCampaignRules?> GetAsync(Guid campaignId, CancellationToken cancellationToken = default);

    void Add(Dnd5eCampaignRules rules);
}
