using OpenTrpg.Systems.Dnd5e.Domain.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

public interface IEncounterRepository
{
    Task<Dnd5eEncounter?> GetAsync(Guid campaignId, CancellationToken cancellationToken = default);

    void Add(Dnd5eEncounter encounter);
}
