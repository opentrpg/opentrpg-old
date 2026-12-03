using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

public interface ICatalogSoundRepository
{
    Task<IReadOnlyList<SoundDefinition>> ListSoundsAsync(CancellationToken cancellationToken = default);

    Task<SoundDefinition?> GetSoundAsync(string index, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<EventSoundDefinition>> ListEventSoundsAsync(CancellationToken cancellationToken = default);
}
