using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Systems;

public interface ICombatSystem
{
    Task<JsonObject> BuildSummaryAsync(CharacterRef character, SystemSheet sheet, CancellationToken cancellationToken = default);

    Task<JsonObject> ApplyDamageAsync(CharacterRef character, int amount, DateTimeOffset now, CancellationToken cancellationToken = default);

    Task HealAsync(CharacterRef character, int amount, DateTimeOffset now, CancellationToken cancellationToken = default);

    Task SetConditionsAsync(
        CharacterRef character,
        IReadOnlyList<string> add,
        IReadOnlyList<string> remove,
        DateTimeOffset now,
        CancellationToken cancellationToken = default);
}
