using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed class EntityNotifier(ICharacterEntityRepository entities, ICampaignNotifier notifier, IDateTimeProvider clock)
{
    public async Task NotifyAsync(CharacterEntity entity, IEnumerable<Guid> extra, Guid? alreadyNotified, CancellationToken cancellationToken)
    {
        var occupants = await entities.ListOccupantsAsync([entity.Id], cancellationToken);
        var targets = occupants.Select(o => o.CharacterId).Concat(extra).Prepend(entity.CharacterId)
            .Where(id => id != alreadyNotified)
            .Distinct()
            .ToList();
        var now = clock.UtcNow;
        foreach (var id in targets)
        {
            await notifier.CharacterUpdatedAsync(entity.CampaignId, id, now, cancellationToken);
        }
    }

    public async Task RemoveFormAsync(CharacterEntity form, CancellationToken cancellationToken)
    {
        foreach (var occupant in await entities.ListOccupantsAsync([form.Id], cancellationToken))
        {
            entities.Remove(occupant);
        }

        entities.Remove(form);
    }
}
