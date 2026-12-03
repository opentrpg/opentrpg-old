using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Domain.Items;

public static class ItemLimits
{
    public const int NameMaxLength = ItemTemplate.NameMaxLength;
    public const int SubcategoryMaxLength = 100;
    public const int MaxListEntries = 50;
    public const int DescriptionEntryMaxLength = 5000;
    public const decimal MaxWeightLb = 100_000m;
    public const int MaxCostCp = 1_000_000_000;

    public const int MaxQuantity = 100_000;

    public const int MaxCharges = 999;
    public const int MaxStock = 100_000;
    public const int NotesMaxLength = 2000;

    public const int MaxAttunedItems = 3;

    public const string AttunementLimitCode = "attunement-limit";
}
