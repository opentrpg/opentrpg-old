using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Systems;

public interface ICreationSystem
{
    Task InitializeAsync(CharacterRef character, JsonElement? creation, CancellationToken cancellationToken = default);

    Task<JsonObject> GetOriginChoicesAsync(CharacterRef character, CancellationToken cancellationToken = default);

    Task SaveOriginChoicesAsync(CharacterRef character, JsonElement answers, CancellationToken cancellationToken = default);

    Task EnsureReadyForSubmitAsync(CharacterRef character, CancellationToken cancellationToken = default);

    Task EnsureReadyForActivationAsync(CharacterRef character, CancellationToken cancellationToken = default);

    Task PrepareActivationAsync(CharacterRef character, DateTimeOffset now, CancellationToken cancellationToken = default);
}
