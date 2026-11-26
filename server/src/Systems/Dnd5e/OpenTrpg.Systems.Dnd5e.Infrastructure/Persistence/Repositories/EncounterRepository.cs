using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Repositories;

internal sealed class EncounterRepository(AppDbContext db) : IEncounterRepository
{
    public Task<Dnd5eEncounter?> GetAsync(Guid campaignId, CancellationToken cancellationToken = default) =>
        db.Set<Dnd5eEncounter>().Include(x => x.Combatants).FirstOrDefaultAsync(x => x.CampaignId == campaignId, cancellationToken);

    public void Add(Dnd5eEncounter encounter) => db.Set<Dnd5eEncounter>().Add(encounter);
}
