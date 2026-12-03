using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Systems;

public interface IProgressionSystem
{
    Task<JsonObject> PlanAsync(CharacterRef character, JsonElement? query, CancellationToken cancellationToken = default);

    Task ApplyAsync(CharacterRef character, JsonElement request, bool actorIsDm, CancellationToken cancellationToken = default);

    Task GrantAsync(IReadOnlyList<CharacterRef> characters, Guid grantedBy, DateTimeOffset now, CancellationToken cancellationToken = default);

    Task RevokeAsync(IReadOnlyList<CharacterRef> characters, DateTimeOffset now, CancellationToken cancellationToken = default);
}
