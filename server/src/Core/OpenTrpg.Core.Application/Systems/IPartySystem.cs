using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Systems;

public interface IPartySystem
{
    Task<JsonObject> BuildPartyAsync(IReadOnlyList<CharacterRef> characters, CancellationToken cancellationToken = default);

    Task<JsonObject> RestAsync(IReadOnlyList<CharacterRef> characters, string kind, DateTimeOffset now, CancellationToken cancellationToken = default);

    Task RechargeAsync(IReadOnlyList<CharacterRef> characters, string kind, DateTimeOffset now, CancellationToken cancellationToken = default);

    Task<JsonObject> AdjustAsync(IReadOnlyList<CharacterRef> characters, JsonElement adjustments, DateTimeOffset now, CancellationToken cancellationToken = default);
}
