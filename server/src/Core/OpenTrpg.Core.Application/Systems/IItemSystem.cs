using OpenTrpg.Core.Domain.Catalog;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Systems;

public interface IItemSystem
{
    void ValidateTemplate(JsonElement systemFields, IValidationSink errors);

    JsonObject DescribeEffective(ItemRef item);

    Task OnInventoryChangedAsync(CharacterRef character, InventoryChange change, CancellationToken cancellationToken = default);

    Task<int> CarryingCapacityAsync(CharacterRef character, CancellationToken cancellationToken = default);

    Task<string?> AttunementProblemAsync(CharacterRef character, ItemTemplate template, CancellationToken cancellationToken = default) =>
        Task.FromResult<string?>(null);

    Task<string?> EquipProblemAsync(CharacterRef character, CharacterItem item, IReadOnlyDictionary<Guid, ItemTemplate> templates, CancellationToken cancellationToken = default) =>
        Task.FromResult<string?>(null);
}

public sealed record ItemRef(EffectiveItem Item);

public sealed record InventoryChange(string Kind, Guid? ItemId = null);

public static class InventoryChangeKinds
{
    public const string Updated = "updated";

    public const string Removed = "removed";

    public const string Sold = "sold";

    public const string Returned = "returned";

    public const string Approved = "approved";
}

public interface IValidationSink
{
    void Add(string field, string message);
}
