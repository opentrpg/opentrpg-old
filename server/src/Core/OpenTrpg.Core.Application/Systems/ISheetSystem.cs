using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Systems;

public interface ISheetSystem
{
    SheetSchema Schema { get; }

    string EditRequestType { get; }

    Task<SystemSheet> CalculateAsync(CharacterRef character, CancellationToken cancellationToken = default);

    Task<IReadOnlyDictionary<Guid, SystemSheet>> CalculateManyAsync(IReadOnlyList<CharacterRef> characters, CancellationToken cancellationToken = default);

    Task<SystemSheet> RecalculateAsync(CharacterRef character, CancellationToken cancellationToken = default);

    Task<JsonObject> ValidateEditAsync(CharacterRef character, JsonElement patch, CancellationToken cancellationToken = default);

    Task ApplyEditAsync(CharacterRef character, JsonElement patch, DateTimeOffset now, CancellationToken cancellationToken = default);

    Task<bool> ApplyWithoutApprovalAsync(CharacterRef character, JsonObject patch, DateTimeOffset now, CancellationToken cancellationToken = default);

    Task<JsonObject> SnapshotAsync(CharacterRef character, JsonElement patch, CancellationToken cancellationToken = default);

    Task<JsonObject> BuildDetailAsync(CharacterRef character, CancellationToken cancellationToken = default);

    RosterLine BuildRosterLine(CharacterRef character, SystemSheet sheet, bool canViewSheet);
}
