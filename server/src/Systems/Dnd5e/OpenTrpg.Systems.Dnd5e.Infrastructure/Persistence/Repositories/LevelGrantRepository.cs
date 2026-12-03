using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Repositories;

internal sealed class LevelGrantRepository(AppDbContext db) : ILevelGrantRepository
{
    public async Task<IReadOnlyList<LevelGrant>> ListOpenAsync(IReadOnlyCollection<Guid> characterIds, CancellationToken cancellationToken = default)
    {
        if (characterIds.Count == 0)
        {
            return [];
        }

        var ids = characterIds.ToList();
        return await db.Set<LevelGrant>().Where(x => ids.Contains(x.CharacterId) && x.CompletedAt == null).ToListAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<LevelGrantView>> ListByCampaignAsync(Guid campaignId, int limit, CancellationToken cancellationToken = default)
    {
        var rows = await (
                from grant in db.Set<LevelGrant>().AsNoTracking().Where(x => x.CampaignId == campaignId)
                join character in db.Characters on grant.CharacterId equals character.Id
                select new { Grant = grant, CharacterName = character.Name })
            .ToListAsync(cancellationToken);

        return rows
            .OrderByDescending(r => r.Grant.GrantedAt)
            .ThenBy(r => r.Grant.Id)
            .Take(limit)
            .Select(r => new LevelGrantView(r.Grant, r.CharacterName))
            .ToList();
    }

    public void Add(LevelGrant grant) => db.Set<LevelGrant>().Add(grant);

    public void Remove(LevelGrant grant) => db.Set<LevelGrant>().Remove(grant);
}
