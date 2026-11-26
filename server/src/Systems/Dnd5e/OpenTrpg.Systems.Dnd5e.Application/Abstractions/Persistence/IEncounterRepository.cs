using OpenTrpg.Systems.Dnd5e.Domain.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

public interface IEncounterRepository
{
    /// <summary>The tracked fight of the campaign with its combatants, or null.</summary>
    Task<Dnd5eEncounter?> GetAsync(Guid campaignId, CancellationToken cancellationToken = default);

    void Add(Dnd5eEncounter encounter);
}
