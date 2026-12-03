using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Abstractions;

public sealed record CharacterDelta(JsonObject Full, JsonObject Shared, IReadOnlyCollection<Guid> FullViewers)
{
    public JsonObject For(Guid userId) => FullViewers.Contains(userId) ? Full : Shared;
}

public interface ICharacterDeltaSource
{
    Task<CharacterDelta?> TakeAsync(Guid characterId, CancellationToken cancellationToken = default);
}
