using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Systems;

public interface IRestSystem
{
    IReadOnlyList<string> Kinds { get; }

    Task<JsonObject> ValidateRequestAsync(CharacterRef character, string kind, JsonElement payload, CancellationToken cancellationToken = default);

    Task ApplyAsync(CharacterRef character, string kind, JsonElement payload, DateTimeOffset now, CancellationToken cancellationToken = default);
}
