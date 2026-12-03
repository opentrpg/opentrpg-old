using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Systems;

public interface IChoiceSystem
{
    Task<IReadOnlyList<JsonObject>> FindInvalidAsync(CharacterRef character, CancellationToken cancellationToken = default);

    Task ReplaceInvalidAsync(CharacterRef character, JsonElement replacements, DateTimeOffset now, CancellationToken cancellationToken = default);
}
