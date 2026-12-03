using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

public sealed record LevelGrantView(LevelGrant Grant, string CharacterName);

public interface ILevelGrantRepository
{
    Task<IReadOnlyList<LevelGrant>> ListOpenAsync(IReadOnlyCollection<Guid> characterIds, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<LevelGrantView>> ListByCampaignAsync(Guid campaignId, int limit, CancellationToken cancellationToken = default);

    void Add(LevelGrant grant);

    void Remove(LevelGrant grant);
}
