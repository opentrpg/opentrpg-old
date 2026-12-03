using OpenTrpg.Core.Domain.Catalog;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application.Requirements;

namespace OpenTrpg.Core.Application.Systems;

public interface IItemSystem
{
    string FormatWeight(decimal weight);

    ItemCatalogInfo Describe();

    string FallbackCategory { get; }

    bool IsConsumable(EffectiveItem item);

    bool IsStackable(EffectiveItem item);

    string? EquippableProblem(EffectiveItem item);

    string? EquipSlot(EffectiveItem item);

    void ValidateTemplate(JsonObject? system, IValidationSink errors);

    ItemSystemData NormalizeTemplate(JsonObject? system);

    void ValidateOverrides(JsonObject? system, IValidationSink errors);

    string? NormalizeOverrides(JsonObject? system);

    JsonObject DescribeTemplate(ItemTemplate template, ContentTexts? texts = null);

    JsonObject DescribeSummary(ItemTemplate template, ContentTexts? texts = null);

    JsonObject DescribeEffective(ItemRef item);

    JsonObject? DescribeOverrides(string? systemJson);

    JsonObject DescribeEntry(CharacterItem entry, EffectiveItem item);

    JsonObject DescribeInventory(CharacterRef character, int carryingCapacity);

    string? EntryLockProblem(CharacterItem entry, string use) => null;

    ElementUsesDto? EntryUses(CharacterItem entry) => null;

    string? CatalogFilterTag(string filter, string value);

    Task OnInventoryChangedAsync(CharacterRef character, InventoryChange change, CancellationToken cancellationToken = default);

    Task<int> CarryingCapacityAsync(CharacterRef character, CancellationToken cancellationToken = default);

    void ValidateEntrySystem(JsonObject system, IValidationSink errors);

    Task ApplyEntrySystemAsync(
        CharacterRef character,
        CharacterItem entry,
        JsonObject system,
        IReadOnlyDictionary<Guid, ItemTemplate> templates,
        DateTimeOffset now,
        CancellationToken cancellationToken = default);

    Task<string?> EquipProblemAsync(CharacterRef character, CharacterItem item, IReadOnlyDictionary<Guid, ItemTemplate> templates, CancellationToken cancellationToken = default) =>
        Task.FromResult<string?>(null);
}

public sealed record ItemRef(EffectiveItem Item);

public sealed record ItemSystemData(string Json, string Tags);

public sealed record ItemCatalogInfo(IReadOnlyList<ItemCatalogOption> Categories, IReadOnlyList<ItemCatalogFilter> Filters);

public sealed record ItemCatalogOption(string Key, string Label);

public sealed record ItemCatalogFilter(string Key, string Label, IReadOnlyList<ItemCatalogOption> Values);

public static class ItemEntryUses
{
    public const string Sell = "sell";

    public const string Stash = "stash";

    public const string Remove = "remove";
}

public sealed record InventoryChange(string Kind, Guid? ItemId = null);

public static class InventoryChangeKinds
{
    public const string Added = "added";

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
