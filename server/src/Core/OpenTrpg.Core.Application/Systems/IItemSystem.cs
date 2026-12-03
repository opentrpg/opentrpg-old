using OpenTrpg.Core.Domain.Catalog;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Systems;

public interface IItemSystem
{
    void ValidateTemplate(JsonObject? system, IValidationSink errors);

    ItemSystemData NormalizeTemplate(JsonObject? system);

    void ValidateOverrides(JsonObject? system, IValidationSink errors);

    string? NormalizeOverrides(JsonObject? system);

    JsonObject DescribeTemplate(ItemTemplate template);

    JsonObject DescribeSummary(ItemTemplate template);

    JsonObject DescribeEffective(ItemRef item);

    JsonObject? DescribeOverrides(string? systemJson);

    bool IsEquippable(EffectiveItem item);

    bool RequiresAttunement(EffectiveItem item);

    string? CatalogFilterProblem(string filter, string value);

    string? CatalogFilterTag(string filter, string? value);

    Task OnInventoryChangedAsync(CharacterRef character, InventoryChange change, CancellationToken cancellationToken = default);

    Task<int> CarryingCapacityAsync(CharacterRef character, CancellationToken cancellationToken = default);

    Task<string?> AttunementProblemAsync(CharacterRef character, ItemTemplate template, CancellationToken cancellationToken = default) =>
        Task.FromResult<string?>(null);

    Task<string?> EquipProblemAsync(CharacterRef character, CharacterItem item, IReadOnlyDictionary<Guid, ItemTemplate> templates, CancellationToken cancellationToken = default) =>
        Task.FromResult<string?>(null);
}

public sealed record ItemRef(EffectiveItem Item);

public sealed record ItemSystemData(string Json, string Tags);

public static class ItemCatalogFilters
{
    public const string Rarity = "rarity";

    public const string Magic = "magic";
}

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
