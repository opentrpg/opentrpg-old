using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Domain.Catalog;

public static class ItemCategoryKey
{
    public static bool IsValid(string? key) =>
        !string.IsNullOrWhiteSpace(key) && key.Length <= ItemLimits.CategoryMaxLength && key.Trim().Length == key.Length;
}
