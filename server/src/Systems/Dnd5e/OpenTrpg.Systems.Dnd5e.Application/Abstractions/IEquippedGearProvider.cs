using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Abstractions;

public interface IEquippedGearProvider
{
    Task<IReadOnlyDictionary<Guid, EquippedGear>> GetAsync(
        IReadOnlyCollection<Guid> characterIds,
        CancellationToken cancellationToken = default,
        IReadOnlyDictionary<Guid, Func<OpenTrpg.Core.Domain.Items.CharacterItem, IReadOnlyList<AppliedEnhancement>>>? enhancements = null);
}
